package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import std.collection.ArrayList
import stdxlocal.encoding.json.JsonValue
import std.convert.Parsable
import std.core.StringBuilder
import stdxlocal.encoding.json.JsonObject
import std.sort.sort
import std.sync.AtomicBool
import std.sync.AtomicReference
import std.sync.Mutex
import stdxlocal.StringCacheManager

type JsonSchemaRefSupplier = () -> ?JsonSchema

// Maximum instance nesting depth allowed during validation. Deeply nested
// instance documents drive unbounded recursion across container validators
// (items/properties/additionalProperties/...); the cap converts a stack
// overflow crash into a JsonSchemaException.
const MAX_INSTANCE_VALIDATION_DEPTH: Int64 = 1000 //cjlint-ignore !G.VAR.02 // package-level constant shared by JsonSchema.validate

public open class JsonSchemaRef {
    protected let supplier: JsonSchemaRefSupplier

    /**
     * @brief Creates a new JsonSchemaRef with the given supplier function.
     *
     * @param supplier the function that provides the JsonSchema when needed
     */
    public init(supplier: JsonSchemaRefSupplier) {
        this.supplier = supplier
    }

    /**
     * @brief Gets the schema from the supplier function.
     *
     * @return the JsonSchema if available, None otherwise
     */
    public open func getSchema(): ?JsonSchema {
        return this.supplier()
    }
}

class CachedJsonSchemaRef <: JsonSchemaRef {
    private var schema: ?JsonSchema = None
    private var schemaLoaded = false

    /**
     * @brief Creates a new CachedJsonSchemaRef with the given supplier function.
     *
     * @param supplier the function that provides the JsonSchema when needed
     */
    public init(supplier: JsonSchemaRefSupplier) {
        super(supplier)
    }

    /**
     * @brief Creates a new CachedJsonSchemaRef from an existing JsonSchemaRef.
     *
     * @param schemaRef the existing JsonSchemaRef to wrap with caching
     */
    public init(schemaRef: JsonSchemaRef) {
        this(schemaRef.supplier)
    }

    /**
     * @brief Gets the cached schema, loading it if not already cached.
     *
     * @return the JsonSchema if available, None otherwise
     */
    public func getSchema(): ?JsonSchema {
        if (this.schemaLoaded) {
            return this.schema
        }
        let sch = super.getSchema()
        this.schema = sch
        this.schemaLoaded = true
        return sch
    }
}

// Immutable snapshot of the lazily built validator arrays. Array is a struct,
// so this wrapper class provides the reference type AtomicReference requires;
// publishing both arrays as one object keeps them consistent for readers.
private class ValidatorsSnapshot {
    let validators: Array<JsonValidator>
    let entries: Array<ValidatorEntry>
    init(validators: Array<JsonValidator>, entries: Array<ValidatorEntry>) {
        this.validators = validators
        this.entries = entries
    }
}

// cjlint-ignore -start !G.ERR.01
// cjlint-ignore -start !G.VAR.02
/**
 * @brief Represents a JSON schema for validation.
 *
 * This is the core class for JSON constraint implementation. It parses JSON constraint
 * files and generates JsonValidators. The class is thread-safe once constructed and
 * can be used to validate multiple JSON data concurrently.
 *
 * JsonSchema instances should be cached for performance and are thread-safe provided
 * their configuration is not modified.
 *
 * @see JsonSchemaFactory
 * @see ValidationMessage
 * @see ExecutionContext
 */
public class JsonSchema <: BaseJsonValidator & ToString {
    private var id: ?String = None
    // Dispatch entries mirroring `validators` (same order): built-in validators
    // packed with their concrete type so the hot validate loop uses a static
    // jump table instead of interface dispatch (MTable). See validator_kind.cj.
    // Both arrays are published as one immutable snapshot through an
    // AtomicReference: the previous plain-field fast path read
    // `validatorEntries` without synchronization, so on weakly ordered memory
    // a reader could observe validatorsLoaded=true while the entries array was
    // not yet visible (empty array → every validator silently skipped,
    // fail-open). The snapshot store happens before the flag store, so any
    // reader that observes the flag observes the full arrays (SEC-M3 / #103).
    private let validatorsSnapshot = AtomicReference<ValidatorsSnapshot>(ValidatorsSnapshot(
        Array<JsonValidator>(), Array<ValidatorEntry>()))
    private let validatorsLoaded = AtomicBool(false)
    // Guards the lazy validators build (getValidators/initializeValidators):
    // factory-cached schemas are shared across threads and the first validate
    // call on each thread races on the bare check-then-set below (SEC-M3).
    private let validatorsLock = Mutex()
    private var recursiveAnchor: Bool = false
    private var typeValidator: ?TypeValidator = None
    private var isDiscriminatorEnabled: Bool = false

    /**
     * @brief Main constructor for creating a JsonSchema instance.
     *
     * Creates a new JsonSchema instance with the provided validation context and schema configuration.
     * This constructor handles schema ID resolution, resource registration, and anchor processing.
     *
     * @param validationContext the validation context containing meta-schema and configuration
     * @param schemaLocation the location of the schema (URI)
     * @param evaluationPath the path used for schema evaluation
     * @param schemaNode the JSON node containing the schema definition
     * @param parentSchema the parent schema (None for root schemas)
     * @param suppressSubSchemaRetrieval whether to suppress retrieval of sub-schemas
     */
    /**
     * @throws InvalidSchemaException when $id is invalid per the configured SchemaIdValidator
     */
    public init( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        validationContext: ValidationContext,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        suppressSubSchemaRetrieval: Bool
    ) {
        super(
            resolve(schemaLocation, schemaNode, parentSchema.isNone(), validationContext),
            evaluationPath,
            schemaNode,
            parentSchema,
            CustomErrorMessageType.of(String.empty),
            Option.None,
            validationContext,
            suppressSubSchemaRetrieval
        )
        this.isDiscriminatorEnabled = validationContext.getConfig().isDiscriminatorKeywordEnabled()
        let maybeId = validationContext.resolveSchemaId(schemaNode)
        let schemaResources = this.validationContext.getSchemaResources()

        if (let Some(idValue) <- maybeId) {
            // In earlier drafts $id may contain an anchor fragment see draft4/idRef.json
            // Note that json pointer fragments in $id are not allowed
            let result = if (idValue.indexOf('#').isSome()) {
                SchemaLocation.of(SchemaLocation.resolveStatic(schemaLocation, idValue))
            } else {
                this.schemaLocation
            }
            if (hasNoFragment(result)) {
                this.id = idValue
            } else {
                // This is an anchor fragment and is not a document
                // This will be added to schema resources later
                this.id = None
            }
            schemaResources.addIfAbsent(result.toString(), this)
        } else {
            if (hasNoFragment(schemaLocation)) {
                // No $id but there is no fragment and is thus a schema resource
                this.id = schemaLocation.getAbsoluteIri().toString()
                schemaResources.addIfAbsent(schemaLocation.toString(), this)
            } else {
                this.id = None
            }
        }

        let anchor = this.validationContext.getMetaSchema().readAnchor(this.schemaNode)
        let absoluteIri = this.schemaLocation.getAbsoluteIri().toString()
        if (let Some(anchorValue) <- anchor) {
            this.validationContext.getSchemaResources().addIfAbsent(absoluteIri + "#" + anchorValue, this)
        }

        let dynamicAnchor = this.validationContext.getMetaSchema().readDynamicAnchor(schemaNode)
        if (let Some(dynamicAnchorValue) <- dynamicAnchor) {
            this.validationContext.getDynamicAnchors().addIfAbsent(absoluteIri + "#" + dynamicAnchorValue, this)
        }
        getValidators()
    }

    /**
     * Checks if the schema location has no fragment.
     */
    private func hasNoFragment(schemaLocation: SchemaLocation): Bool {
        return schemaLocation.getJsonPointer().isRoot()
    }

    /**
     * @brief Alternative constructor for JsonSchema with keyword context.
     *
     * Creates a JsonSchema instance associated with a specific keyword and error message type.
     * This constructor is typically used for creating schema validators for specific keywords.
     *
     * @param schemaLocation the location of the schema
     * @param evaluationPath the evaluation path for the schema
     * @param schemaNode the JSON node containing the schema definition
     * @param parentSchema the parent schema (None for root schemas)
     * @param errorMessageType the type of error messages to generate
     * @param keyword the keyword associated with this schema
     * @param validationContext the validation context
     */
    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: Keyword,
        validationContext: ValidationContext
    ) {
        super(
            false,
            schemaNode,
            validationContext,
            errorMessageType,
            keyword.getValue(),
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath,
            this,
            Option.None,
        )
        this.isDiscriminatorEnabled = validationContext.getConfig().isDiscriminatorKeywordEnabled()
    }

    /**
     * @brief Detailed constructor for JsonSchema with full state specification.
     *
     * Creates a JsonSchema instance with explicit control over all internal state.
     * This constructor is typically used internally for creating schema copies or
     * when precise control over the schema state is required.
     *
     * @param validators the list of JSON validators for this schema
     * @param validatorsLoaded whether the validators have been loaded
     * @param recursiveAnchor whether this schema has a recursive anchor
     * @param typeValidator the type validator for this schema (if any)
     * @param id the schema ID (if any)
     * @param suppressSubSchemaRetrieval whether to suppress sub-schema retrieval
     * @param schemaNode the JSON node containing the schema definition
     * @param validationContext the validation context
     * @param errorMessageType the type of error messages to generate
     * @param errorMessageKeyword the keyword for error messages (if any)
     * @param keyword the associated keyword (if any)
     * @param parentSchema the parent schema (if any)
     * @param schemaLocation the location of the schema
     * @param evaluationPath the evaluation path for the schema
     * @param evaluationParentSchema the parent schema for evaluation context
     * @param errorMessage custom error message map (if any)
     * @throws Exception when evaluationParentSchema is null
     */
    public init(
        validators: Array<JsonValidator>,
        validatorsLoaded: Bool,
        recursiveAnchor: Bool,
        typeValidator: ?TypeValidator,
        id: ?String,
        suppressSubSchemaRetrieval: Bool,
        schemaNode: JsonValue,
        validationContext: ValidationContext,
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: ?String,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        evaluationParentSchema: ?JsonSchema,
        errorMessage: ?Map<String, String>
    ) {
        super(
            suppressSubSchemaRetrieval,
            schemaNode,
            validationContext,
            errorMessageType,
            errorMessageKeyword,
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath,
            evaluationParentSchema ?? throw Exception("EvaluationParentSchema cannot be null"),
            errorMessage
        )
        this.isDiscriminatorEnabled = validationContext.getConfig().isDiscriminatorKeywordEnabled()
        // Keep the jump-table mirror in sync when validators are injected
        // directly through this constructor (see getValidators/validate).
        var injectedEntries = Array<ValidatorEntry>()
        let injectedSize = validators.size
        if (injectedSize > 0) {
            let entryList = ArrayList<ValidatorEntry>(injectedSize)
            for (i in 0..injectedSize) {
                entryList.add(toValidatorEntry(validators[i]))
            }
            injectedEntries = entryList.toArray()
        }
        this.validatorsSnapshot.store(ValidatorsSnapshot(validators, injectedEntries))
        this.validatorsLoaded.store(validatorsLoaded)
        this.recursiveAnchor = recursiveAnchor
        this.typeValidator = typeValidator
        this.id = id
    }

    /**
     * @brief Validates a JSON node against this schema with detailed execution context.
     *
     * @param executionContext the execution context for validation
     * @param jsonNode the JSON node to validate
     * @param rootNode the root JSON node
     * @param instanceLocation the location of the instance being validated
     * @return a set of validation messages (empty if validation passes)
     */
    public func validate(executionContext: ExecutionContext, jsonNode: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit {
        if (Int64(instanceLocation.getDepth()) > MAX_INSTANCE_VALIDATION_DEPTH) {
            throw JsonSchemaException(
                "The maximum instance nesting depth of ${MAX_INSTANCE_VALIDATION_DEPTH} has been exceeded during validation")
        }
        if (isDiscriminatorEnabled) {
            if (let Some(discriminator) <- this.schemaNode.tryObjectField(DISCRIMINATOR_WRAPPER) && let Some(discriminatorContext) <- executionContext
                .getCurrentDiscriminatorContext()) {
                discriminatorContext.registerDiscriminator(schemaLocation, discriminator)
            }
        }

        // Fast path: when the validators are already built, read the arrays
        // directly instead of paying the getValidators() call overhead on
        // every validate call. Same lazy-double-check semantics as
        // getValidators() (the flag is published after both arrays are set).
        if (!this.validatorsLoaded.load()) {
            getValidators()
        }
        // Snapshot load pairs with the store in getValidators(): a reader that
        // observed validatorsLoaded=true necessarily observes the full arrays.
        let entries = this.validatorsSnapshot.load().entries
        let validatorsSize = entries.size
        if (validatorsSize > 0) {
            // Static jump-table dispatch over the concrete validator types
            // (built-ins) with interface-dispatch fallback for custom
            // validators. Behavior identical to validators[i].validate(...).
            for (i in 0..validatorsSize) {
                match (entries[i]) {
                    case ValidatorEntry.kType(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kUnionType(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kProperties(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kPatternProperties(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kAdditionalProperties(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kUnevaluatedProperties(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kAllOf(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kAnyOf(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kOneOf(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kNot(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kIf(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kRef(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kDynamicRef(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kRecursiveRef(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kEnum(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kConst(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMinimum(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMaximum(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kExclusiveMinimum(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kExclusiveMaximum(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMultipleOf(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kItems(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kItems202012(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kPrefixItems(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kUnevaluatedItems(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kContains(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMinContains(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMinItems(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMaxItems(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kUniqueItems(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMinLength(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMaxLength(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kPattern(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kRequired(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kDependentRequired(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kDependentSchemas(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kDependencies(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kPropertyNames(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMinProperties(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kMaxProperties(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kFormat(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kReadOnly(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kWriteOnly(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kNotAllowed(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kDiscriminator(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kContentMediaType(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kContentEncoding(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kTrue(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kFalse(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kNonValidationKeyword(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kAnnotationKeyword(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                    case ValidatorEntry.kCustom(v) =>
                        v.validate(executionContext, jsonNode, rootNode, instanceLocation)
                }
            }
        }

        if (isDiscriminatorEnabled) {
            if (let Some(discriminator) <- this.schemaNode.tryObjectField(DISCRIMINATOR_WRAPPER) && let Some(discriminatorContext) <- executionContext
                .getCurrentDiscriminatorContext()) {
                let discriminatorToUse = if (let Some(discriminatorFromContext) <- discriminatorContext
                    .getDiscriminatorForSchemaLocation(this.schemaLocation)) {
                    discriminatorFromContext
                } else {
                    // register the current discriminator. This can only happen when the current context discriminator
                    // was not registered via allOf. In that case we have a $ref to the schema with discriminator that gets
                    // used for validation before allOf validation has kicked in
                    discriminatorContext.registerDiscriminator(this.schemaLocation, discriminator)
                    discriminator
                }

                let discriminatorPropertyName = discriminatorToUse.tryStringField(DISCRIMINATOR_PROPERTY_WRAPPER) ?? ""
                let discriminatorPropertyValue = jsonNode.tryStringField(
                    StringCacheManager.intern(discriminatorPropertyName))
                checkDiscriminatorMatch(discriminatorContext, discriminatorToUse, discriminatorPropertyValue, this)
            }
        }

        if (executionContext.hasErrors()) {
            // Failed with assertion set result and drop all annotations from this schema
            // and all subschemas
            let result = JsonNodeResult(instanceLocation, getSchemaLocation(), getEvaluationPath(), false)
            executionContext.getResults().add(result)
        }
    }

    /**
     * @brief Validates a JSON string against this schema.
     *
     * @param jsonString the JSON string to validate
     * @return a set of validation messages (empty if validation passes)
     */
    public func validate(jsonString: String): Set<ValidationMessage> {
        let node = JsonValue.fromStr(jsonString)
        let executionContext = createExecutionContext()
        try {
            this.validate(executionContext, node, node, atRoot())
        } catch (e: FailFastAssertionException) {
            // 对齐上游：返回异常携带的单条消息（failFast 中止后的最终结果）
            return e.getValidationMessages()
        }
        return executionContext.getValidationErrors()
    }

    /**
     * @brief Validates a JSON node with custom output format and execution customizer.
     *
     * @param rootNode the JSON node to validate
     * @param format the output format to use
     * @param executionContextCustomizer function to customize execution context
     * @return validation result in the specified format
     */
    public func validate<T>(
        rootNode: JsonValue,
        format: OutputFormat<T>,
        executionContextCustomizer: (ExecutionContext, ValidationContext) -> Unit
    ): T {
        validate(createExecutionContext(), rootNode, format, executionContextCustomizer)
    }

    /**
     * @brief Validates input string with specified formats and execution customizer.
     *
     * @param input the input data as string
     * @param inputFormat the format of the input data
     * @param outputFormat the format for validation results
     * @param executionCustomizer function to customize execution context
     * @return validation result in the specified output format
     */
    public func validate<T>(
        input: String,
        inputFormat: InputFormat,
        outputFormat: OutputFormat<T>,
        executionCustomizer: (ExecutionContext) -> Unit
    ): T {
        validate(createExecutionContext(), deserialize(input, inputFormat), outputFormat, {
            executionContext: ExecutionContext, _: ValidationContext => executionCustomizer(executionContext)
        })
    }

    /**
     * @brief Validates input string with specified input and output formats.
     *
     * @param input the input data as string
     * @param inputFormat the format of the input data
     * @param outputFormat the format for validation results
     * @return validation result in the specified output format
     */
    public func validate<T>(
        input: String,
        inputFormat: InputFormat,
        outputFormat: OutputFormat<T>
    ): T {
        validate(createExecutionContext(), deserialize(input, inputFormat), outputFormat, Option.None)
    }

    /**
     * @brief Validates input data with custom execution context configuration.
     *
     * @param input the input data as string
     * @param inputFormat the format of the input data
     * @param executionCustomizer function to customize the execution context
     * @return a set of validation messages (empty if validation passes)
     */
    public func validate(
        input: String,
        inputFormat: InputFormat,
        executionCustomizer: (ExecutionContext) -> Unit
    ): Set<ValidationMessage> {
        let executionContext = createExecutionContext()
        executionCustomizer(executionContext)
        let node = deserialize(input, inputFormat)
        try {
            validate(executionContext, node, node, atRoot())
        } catch (e: FailFastAssertionException) {
            // 对齐上游：返回异常携带的单条消息（failFast 中止后的最终结果）
            return e.getValidationMessages()
        }
        return executionContext.getValidationErrors()
    }

    /**
     * @brief Validates input string with specified format.
     *
     * @param input the input data as string
     * @param inputFormat the format of the input data
     * @return a set of validation messages (empty if validation passes)
     */
    public func validate(
        input: String,
        inputFormat: InputFormat
    ): Set<ValidationMessage> {
        let node = deserialize(input, inputFormat)
        validate(node, OutputFormats.DEFAULT)
    }

    /**
     * @brief Validates a JsonValue against this schema.
     *
     * @param jsonValue the JSON value to validate
     * @return a set of validation messages (empty if validation passes)
     */
    public func validate(jsonValue: JsonValue): Set<ValidationMessage> {
        let executionContext = createExecutionContext()
        try {
            validate(executionContext, jsonValue, jsonValue, atRoot())
        } catch (e: FailFastAssertionException) {
            // 对齐上游：返回异常携带的单条消息（failFast 中止后的最终结果）
            return e.getValidationMessages()
        }
        return executionContext.getValidationErrors()
    }

    /**
     * @brief Validates a JsonValue with specified output format.
     *
     * @param jsonValue the JSON value to validate
     * @param outputFormat the format for validation results
     * @return validation result in the specified output format
     */
    public func validate<T>(
        jsonValue: JsonValue,
        outputFormat: OutputFormat<T>
    ): T {
        validate(jsonValue, outputFormat, Option<(ExecutionContext, ValidationContext) -> Unit>.None)
    }

    /**
     * @brief Validates a JsonValue with output format and optional execution customizer.
     *
     * @param jsonValue the JSON value to validate
     * @param outputFormat the format for validation results
     * @param executionContextCustomizer optional function to customize execution context
     * @return validation result in the specified output format
     */
    public func validate<T>(
        jsonValue: JsonValue,
        outputFormat: OutputFormat<T>,
        executionContextCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
    ): T {
        validate(createExecutionContext(), jsonValue, outputFormat, executionContextCustomizer)
    }

    /**
     * @brief Validates a JSON node with execution context, output format and customizer.
     *
     * @param executionContext the execution context to use
     * @param jsonNode the JSON node to validate
     * @param outputFormat the format for validation results
     * @param executionContextCustomizer optional function to customize execution context
     * @return validation result in the specified output format
     */
    public func validate<T>(
        executionContext: ExecutionContext,
        jsonNode: JsonValue,
        outputFormat: OutputFormat<T>,
        executionContextCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
    ): T {
        outputFormat.customize(executionContext, validationContext)
        if (let Some(executionContextCustomizer) <- executionContextCustomizer) {
            executionContextCustomizer(executionContext, validationContext)
        }
        var messages = executionContext.getValidationErrors()
        try {
            this.validate(executionContext, jsonNode)
        } catch (e: FailFastAssertionException) {
            // 对齐上游：failFast 中止后的最终结果取异常携带的单条消息
            messages = e.getValidationMessages()
        }

        return outputFormat.format(this, messages, executionContext, validationContext)
    }

    /**
     * @throws Exception when input format is unsupported
     */
    private func deserialize(input: String, inputFormat: InputFormat): JsonValue {
        match (inputFormat) {
            case InputFormat.JSON => JsonValue.fromStr(input)
            case InputFormat.YAML => throw Exception("YAML is not supported")
        }
    }

    /**
     * @brief Resolves the schema location based on the schema node's ID.
     * This method handles ID resolution, validation, and error handling.
     *
     * @param schemaLocation the current schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema
     * @param validationContext the validation context
     * @return the resolved schema location
     * @throws InvalidSchemaException when $id validation fails
     */
    private func resolve(schemaLocation: SchemaLocation, schemaNode: JsonValue, rootSchema: Bool,
        validationContext: ValidationContext): SchemaLocation {
        if (let Some(idValue) <- validationContext.resolveSchemaId(schemaNode)) {
            var resolve = idValue
            // Check if there is a non-empty fragment
            if (let Some(fragment) <- idValue.indexOf('#') && (fragment + 1 < idValue.size)) {
                // strip the fragment when resolving
                let resolveValue = idValue[0..fragment]
                if (!resolveValue.isEmpty()) {
                    resolve = resolveValue
                }
            }
            let result = if (!resolve.isEmpty()) {
                schemaLocation.resolve(resolve)
            } else {
                schemaLocation
            }

            let validator = validationContext.getConfig().getSchemaIdValidator()
            if (let Some(schemaIdValidator) <- validator) {
                if (!schemaIdValidator.validate(idValue, rootSchema, schemaLocation, result, validationContext)) {
                    let idSchemaLocation = schemaLocation.append(
                        validationContext.getMetaSchema().getIdKeywordWrapper())
                    let validationMessage = message()
                        .setCode(ValidatorTypeCodeValues.ID)
                        .setType(ValidatorTypeCodeValues.ID)
                        .setInstanceLocation(idSchemaLocation.getJsonPointer())
                        .setArguments([idValue, validationContext.getMetaSchema().getIdKeyword(), idSchemaLocation])
                        .setSchemaLocation(idSchemaLocation)
                        .setSchemaNode(schemaNode)
                        .build()
                    throw InvalidSchemaException(validationMessage)
                }
            }
            return result
        } else {
            return schemaLocation
        }
    }

    /**
     * @brief Gets the schema ID.
     *
     * @return the schema ID if present, None otherwise
     */
    public func getId(): ?String {
        id
    }

    /**
     * @brief Creates a schema using the current one as a template with the parent as the ref.
     *
     * This is typically used if this schema is a schema resource that can be
     * pointed to by various references.
     *
     * @param refEvaluationParentSchema the parent ref
     * @param refEvaluationPath the ref evaluation path
     * @return the schema
     */
    public func fromRef(refEvaluationParentSchema: JsonSchema, refEvaluationPath: JsonNodePath): JsonSchema {
        // Create a new ValidationContext with the parent schema's context
        let validationContext = ValidationContext(
            this.getValidationContext().getMetaSchema(),
            this.getValidationContext().getJsonSchemaFactory(),
            refEvaluationParentSchema.getValidationContext().getConfig(),
            refEvaluationParentSchema.getValidationContext().getSchemaReferences(),
            refEvaluationParentSchema.getValidationContext().getSchemaResources(),
            refEvaluationParentSchema.getValidationContext().getDynamicAnchors()
        )

        let evaluationPath = refEvaluationPath
        let evaluationParentSchema = refEvaluationParentSchema

        // Validator state is reset due to the changes in evaluation path

        return JsonSchema(
            Array<JsonValidator>(),
            false,
            this.recursiveAnchor,
            Option.None,
            this.id,
            this.suppressSubSchemaRetrieval,
            this.schemaNode,
            validationContext,
            this.errorMessageType,
            this.errorMessageKeyword,
            this.keyword,
            this.parentSchema,
            this.schemaLocation,
            evaluationPath,
            evaluationParentSchema,
            this.errorMessage
        )
    }

    /**
     * @brief Finds the root of the schema resource.
     *
     * This is either the schema document root or the subschema resource root.
     *
     * @return the root of the schema
     */
    public func findSchemaResourceRoot(): JsonSchema {
        var ancestor = this
        while (!ancestor.isSchemaResourceRoot()) {
            if (let Some(parent) <- ancestor.getParentSchema()) {
                ancestor = parent
            } else {
                break
            }
        }
        return ancestor
    }

    /**
     * @brief Gets the schema location.
     *
     * @return the schema location
     */
    public func getSchemaLocation(): SchemaLocation {
        return schemaLocation
    }

    /**
     * @brief Gets the parent schema.
     *
     * @return the parent schema if present, None otherwise
     */
    protected func getParentSchema(): ?JsonSchema {
        return this.parentSchema
    }

    /**
     * @brief Determines if this schema resource is a schema resource root.
     *
     * This is either the schema document root or the subschema resource root.
     *
     * @return if this schema is a schema resource root
     */
    public func isSchemaResourceRoot(): Bool {
        if (let Some(id) <- getId()) {
            return true
        }
        if (getParentSchema().isNone()) {
            return true
        }
        // The schema should not cross
        if (let Some(parentSchema) <- getParentSchema()) {
            return getSchemaLocation().getAbsoluteIri() != parentSchema.getSchemaLocation().getAbsoluteIri()
        }
        return true
    }

    /**
     * @brief Gets the sub schema given the json pointer fragment.
     *
     * @param fragment the json pointer fragment
     * @return the schema
     */
    /**
     * @throws InvalidSchemaRefException when the fragment cannot be resolved in the document
     */
    public func getSubSchema(fragment: JsonNodePath): ?JsonSchema {
        let document = findSchemaResourceRoot()
        var parent = document
        var subSchema: ?JsonSchema = None
        var parentNode = parent.getSchemaNode()
        var schemaLocation = document.getSchemaLocation()
        var evaluationPath = document.getEvaluationPath()
        let nameCount = fragment.size()

        for (x in 0..nameCount) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            /*
             * The sub schema is created by iterating through the parents in order to
             * maintain the lexical parent schema context.
             *
             * If this is created directly from the schema node pointed to by the json
             * pointer, the lexical context is lost and this will affect $ref resolution due
             * to $id changes in the lexical scope.
             */
            if (let Some(subSchemaNode) <- parentNode.tryNestedValueByIndex(fragment, x)) {
                let segment = fragment.getElement(x)
                schemaLocation = schemaLocation.append(segment)
                evaluationPath = evaluationPath.append(segment)
                /*
                 * The parent validation context is used to create as there can be changes in
                 * $schema is later drafts which means the validation context can change.
                 */
                let id = parent.getValidationContext().resolveSchemaId(subSchemaNode)
                if (id.isSome() || x == nameCount - 1) {
                    subSchema = parent
                        .getValidationContext()
                        .newSchema(schemaLocation, evaluationPath, subSchemaNode, parent)
                    if (let Some(schema) <- subSchema) {
                        parent = schema
                        schemaLocation = schema.getSchemaLocation()
                    }
                }
                parentNode = subSchemaNode
            } else {
                /*
                 * This means that the fragment was not found in the document.
                 *
                 * In Draft 4-7 the $id indicates a base uri change and not a schema resource so this might not be the right document.
                 *
                 * See test for draft4\extra\classpath\schema.json
                 */
                let found = document.findSchemaResourceRoot().fetchSubSchemaNode()
                if (let Some(foundSchema) <- found) {
                    if (let Some(subFoundSchema) <- foundSchema.getSubSchema(fragment)) {
                        return subFoundSchema
                    }
                }

                // Create validation message for unresolved reference
                // （对齐上游裸 ValidationMessage.builder()：message 模板经 {i} format 渲染，RC9；
                //  此前 message() 工厂默认 key 会使渲染走 bundle 模板、自定义 message 被忽略）
                let validationMessage = ValidationMessageBuilder()
                    .setType(ValidatorTypeCodeValues.REF)
                    .setCode("internal.unresolvedRef")
                    .setMessage("{0}: Reference {1} cannot be resolved")
                    .setInstanceLocation(schemaLocation.getJsonPointer())
                    .setSchemaLocation(schemaLocation)
                    .setEvaluationPath(evaluationPath)
                    .setArguments([fragment])
                    .build()
                throw InvalidSchemaRefException(validationMessage)
            }
        }

        return subSchema
    }

    /**
     * Please note that the key in validators map is the evaluation path.
     */
    // parse schema and create validators
    /**
     * @throws JsonSchemaException when schema contains invalid constructs (e.g. invalid $recursiveAnchor)
     */
    private func read(schemaNode: JsonValue): ArrayList<JsonValidator> { // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        let validatorsList: ArrayList<JsonValidator>

        if (schemaNode.isJsBool()) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            validatorsList = ArrayList<JsonValidator>(1)
            let boolValue = schemaNode.tryAsBool() ?? false
            let path = getEvaluationPath().append(StringCacheManager.intern(boolValue.toString()))
            let validator = validationContext.newValidator(
                getSchemaLocation().append(StringCacheManager.intern(boolValue.toString())),
                path,
                boolValue.toString(),
                schemaNode,
                this
            )
            if (let Some(validator) <- validator) {
                validatorsList.add(validator)
            }
        } else {
            var refValidator: ?JsonValidator = None
            validatorsList = ArrayList<JsonValidator>()

            if (let Some(object) <- schemaNode.tryAsObject()) {
                let fields = object.getFields()
                if (!fields.isEmpty()) {
                    for ((pname, nodeToUse) in fields) {
                        let path = getEvaluationPath().append(pname)
                        let schemaPath = getSchemaLocation().append(pname)

                        if (pname.value == "$recursiveAnchor") {
                            if (!nodeToUse.isJsBool()) {
                                let validationMessage = message()
                                    .setType("$recursiveAnchor")
                                    .setCode("internal.invalidRecursiveAnchor")
                                    .setMessage(
                                        "{0}: The value of a $recursiveAnchor must be a Boolean literal but is {1}")
                                    .setInstanceLocation(path)
                                    .setEvaluationPath(path)
                                    .setSchemaLocation(schemaPath)
                                    .setArguments([nodeToUse.kind().toString()])
                                    .build()
                                throw JsonSchemaException(validationMessage)
                            }
                            this.recursiveAnchor = nodeToUse.tryAsBool() ?? false
                        }

                        if (let Some(validator) <- this
                            .validationContext
                            .newValidator(schemaPath, path, pname.value, nodeToUse, this)) {
                            validatorsList.add(validator)

                            if (pname.value == "$ref") {
                                refValidator = validator
                            } else if (pname.value == "type") {
                                if (validator is TypeValidator) {
                                    this.typeValidator = validator as TypeValidator
                                }
                            }
                        }
                    }
                }
            }

            // Ignore siblings for older drafts
            if (refValidator.isSome() && activeDialect() < VersionFlag.V201909.getVersionFlagValue()) {
                validatorsList.clear()
                if (let Some(refV) <- refValidator) {
                    validatorsList.add(refV)
                }
            }
        }
        sort(validatorsList, by: BaseJsonValidator.COMPARATOR)
        validatorsList
    }

    /**
     * Gets the active dialect version flag value.
     */
    private func activeDialect(): Int64 {
        validationContext.getMetaSchema().getSpecification()?.getVersionFlagValue() ?? Int64.Max
    }

    /**
     * @brief Gets the validators for this schema.
     *
     * @return the list of validators
     */
    public func getValidators(): Array<JsonValidator> {
        if (!this.validatorsLoaded.load()) {
            synchronized(this.validatorsLock) {
                if (!this.validatorsLoaded.load()) {
                    let built = read(getSchemaNode()).toArray()
                    let size = built.size
                    var entries = Array<ValidatorEntry>()
                    if (size > 0) {
                        let entryList = ArrayList<ValidatorEntry>(size)
                        for (i in 0..size) {
                            entryList.add(toValidatorEntry(built[i]))
                        }
                        entries = entryList.toArray()
                    }
                    // Publish the snapshot before raising the flag so a reader
                    // that observes the flag also observes the full arrays.
                    this.validatorsSnapshot.store(ValidatorsSnapshot(built, entries))
                    this.validatorsLoaded.store(true)
                }
            }
        }
        return this.validatorsSnapshot.load().validators
    }

    /**
     * @brief Checks if this schema has a recursive anchor.
     *
     * @return true if this schema has a recursive anchor, false otherwise
     */
    public func isRecursiveAnchor(): Bool {
        recursiveAnchor
    }

    protected func getNode(node: JsonValue, propertyOrIndex: String): JsonValue {
        node.tryNestedValueByPropertyOrIndex(StringCacheManager.intern(propertyOrIndex)).getOrThrow()
    }

    /**
     * @brief Gets a referenced schema by fragment.
     *
     * @param fragment the JSON pointer or anchor fragment
     * @return the referenced schema
     */
    /**
     * @throws JsonSchemaException when referenced sub schema or anchor cannot be found
     */
    public func getRefSchema(fragment: JsonNodePath): JsonSchema {
        if (PathType.JsonPointer == fragment.getPathType()) {
            // Json Pointer
            if (let Some(schema) <- getSubSchema(fragment)) {
                return schema
            } else {
                throw JsonSchemaException("Unable to find sub schema for fragment: " + fragment.toString())
            }
        } else {
            // Anchor
            let base = this.getSchemaLocation().getAbsoluteIri().toString()
            let sb = StringBuilder(base)
            sb.append("#")
            sb.append(fragment.toString())
            let anchor = sb.toString()
            var result = this.validationContext.getSchemaResources().get(anchor)
            if (result.isNone()) {
                result = this.validationContext.getDynamicAnchors().get(anchor)
            }
            if (let Some(schema) <- result) {
                return schema
            } else {
                throw JsonSchemaException("Unable to find anchor " + anchor)
            }
        }
    }

    /**
     * @brief Returns a string representation of this schema.
     *
     * @return string representation
     */
    public func toString(): String {
        // 对齐上游：JsonSchema.toString = "\"{evaluationPath}\" : {schemaNode}"
        // （NotValidator 等以此作为消息参数渲染，RC14；此前调试式 "JsonSchema(id=...)" 会泄露进消息）
        return "\"" + this.evaluationPath.toString() + "\" : " + this.schemaNode.toString()
    }

    /**
     * @brief Initializes the validators' JsonSchema instances.
     *
     * For avoiding issues with concurrency, the JsonSchema instances affiliated with
     * validators were modified to no more preload the schema and lazy loading is used instead.
     * This comes with the issue that this way you cannot rely on validating important schema features, in particular
     * $ref resolution at instantiation from JsonSchemaFactory.
     * By calling initializeValidators you can enforce preloading of the JsonSchema
     * instances of the validators.
     *
     * @throws Exception if remote references cannot be resolved or validation fails
     */
    public func initializeValidators(): Unit {
        if (!this.validatorsLoaded.load()) {
            synchronized(this.validatorsLock) {
                if (!this.validatorsLoaded.load()) {
                    let validators = getValidators()
                    let validatorsSize = validators.size
                    if (validatorsSize > 0) {
                        for (i in 0..validatorsSize) {
                            validators[i].preloadJsonSchema()
                        }
                    }
                    /*
                     * This is only set to true after the preload as it may throw an exception for
                     * instance if the remote host is unavailable and we may want to be able to try
                     * again.
                     */
                    this.validatorsLoaded.store(true)
                }
            }
        }
    }

    /**
     * @brief Returns a new JsonSchema with the specified configuration.
     *
     * @param config the new configuration
     * @return a new JsonSchema with the specified configuration
     */
    public func withConfig(config: SchemaValidatorsConfig): JsonSchema {
        var updatedConfig = config
        if (this.getValidationContext().getMetaSchema().getKeywords().contains("discriminator") &&
            !config.isDiscriminatorKeywordEnabled()) {
            updatedConfig = SchemaValidatorsConfig
                .builder(config)
                .nullableKeywordEnabled(true)
                .discriminatorKeywordEnabled(true)
                .build()
        }
        if (this.getValidationContext().getConfig() != updatedConfig) {
            let validationContext = ValidationContext(
                this.getValidationContext().getMetaSchema(),
                this.getValidationContext().getJsonSchemaFactory(),
                updatedConfig,
                this.getValidationContext().getSchemaReferences(),
                this.getValidationContext().getSchemaResources(),
                this.getValidationContext().getDynamicAnchors()
            )
            let validatorsLoaded = false
            let typeValidator: ?TypeValidator = None
            let validators: Array<JsonValidator> = Array<JsonValidator>()
            return JsonSchema(
                validators,
                validatorsLoaded,
                this.recursiveAnchor,
                typeValidator,
                this.id,
                this.suppressSubSchemaRetrieval,
                this.schemaNode,
                validationContext,
                this.errorMessageType,
                this.errorMessageKeyword,
                this.keyword,
                this.parentSchema,
                this.schemaLocation,
                this.evaluationPath,
                this.evaluationParentSchema,
                this.errorMessage
            )
        }
        return this
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param executionContext the execution context
     * @param node             the input
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     *
     * @return the validation result
     */
    public func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        validate: Bool,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)
    ): ValidationResult {
        walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT, executionCustomizer)
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param executionContext the execution context
     * @param node             the input
     * @param outputFormat     the output format
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     *
     * @return the validation result
     */
    public func walk<T>(executionContext: ExecutionContext, node: JsonValue, outputFormat: OutputFormat<T>,
        validate: Bool, executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T {
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, outputFormat, executionCustomizer)
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param executionContext the execution context
     * @param node             the input
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     *
     * @return the validation result
     */
    public func walk(executionContext: ExecutionContext, node: JsonValue, validate: Bool,
        executionCustomizer: (ExecutionContext) -> Unit): ValidationResult {
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT, {
            executionContext: ExecutionContext, _: ValidationContext => executionCustomizer(executionContext)
        })
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param executionContext the execution context
     * @param node             the input
     * @param outputFormat     the output format
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     *
     * @return the validation result
     */
    public func walk<T>(executionContext: ExecutionContext, node: JsonValue, outputFormat: OutputFormat<T>,
        validate: Bool, executionCustomizer: (ExecutionContext) -> Unit): T {
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, outputFormat, {
            executionContext: ExecutionContext, _: ValidationContext => executionCustomizer(executionContext)
        })
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param executionContext the execution context
     * @param node             the input
     * @param validate         true to validate the input against the schema
     *
     * @return the validation result
     */
    public func walk(executionContext: ExecutionContext, node: JsonValue, validate: Bool): ValidationResult {
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT, Option.None)
    }

    /**
     * @brief Walk the input.
     *
     * @param executionContext the execution context
     * @param input            the input
     * @param inputFormat      the input format
     * @param validate         true to validate the input against the schema
     * @return the validation result
     */
    public func walk(executionContext: ExecutionContext, input: String, inputFormat: InputFormat, validate: Bool): ValidationResult {
        let node = deserialize(input, inputFormat)
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT, Option.None)
    }

    /**
     * @brief Walk the input.
     *
     * @param executionContext the execution context
     * @param input            the input
     * @param inputFormat      the input format
     * @param outputFormat     the output format
     * @param validate         true to validate the input against the schema
     * @return the validation result
     */
    public func walk<T>(executionContext: ExecutionContext, input: String, inputFormat: InputFormat,
        outputFormat: OutputFormat<T>, validate: Bool): T {
        let node = deserialize(input, inputFormat)
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, outputFormat, Option.None)
    }

    /**
     * @brief Walk the input.
     *
     * @param executionContext the execution context
     * @param input            the input
     * @param inputFormat      the input format
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     * @return the validation result
     */
    public func walk(executionContext: ExecutionContext, input: String, inputFormat: InputFormat, validate: Bool,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): ValidationResult {
        let node = deserialize(input, inputFormat)
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT,
            executionCustomizer)
    }

    /**
     * @brief Walk the input.
     *
     * @param executionContext the execution context
     * @param input            the input
     * @param inputFormat      the input format
     * @param outputFormat     the output format
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     * @return the validation result
     */
    public func walk<T>( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext, input: String, inputFormat: InputFormat,
        outputFormat: OutputFormat<T>, validate: Bool,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T {
        let node = deserialize(input, inputFormat)
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, outputFormat, executionCustomizer)
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param node     the input
     * @param validate true to validate the input against the schema
     * @return the validation result
     */
    public func walk(node: JsonValue, validate: Bool): ValidationResult {
        return walk(createExecutionContext(), node, validate)
    }

    /**
     * @brief Walk the JSON node.
     *
     * @param node     the input
     * @param validate true to validate the input against the schema
     * @param outputFormat the output format
     * @return the validation result
     */
    public func walk<T>(node: JsonValue, outputFormat: OutputFormat<T>, validate: Bool): T {
        return walk(createExecutionContext(), node, outputFormat, validate, Option.None)
    }

    /**
     * @brief Walk the input.
     *
     * @param input       the input
     * @param inputFormat the input format
     * @param validate    true to validate the input against the schema
     * @return the validation result
     */
    public func walk(input: String, inputFormat: InputFormat, validate: Bool): ValidationResult {
        return walk(createExecutionContext(), deserialize(input, inputFormat), validate)
    }

    /**
     * @brief Walk the input.
     *
     * @param input       the input
     * @param inputFormat the input format
     * @param validate    true to validate the input against the schema
     * @param executionCustomizer the customizer
     * @return the validation result
     */
    public func walk(input: String, inputFormat: InputFormat, validate: Bool,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): ValidationResult {
        return walk(createExecutionContext(), deserialize(input, inputFormat), validate, executionCustomizer)
    }

    /**
     * @brief Walk the input.
     *
     * @param input       the input
     * @param inputFormat the input format
     * @param validate    true to validate the input against the schema
     * @param executionCustomizer the customizer
     * @return the validation result
     */
    public func walk(input: String, inputFormat: InputFormat, validate: Bool,
        executionCustomizer: (ExecutionContext) -> Unit): ValidationResult {
        return walk(createExecutionContext(), deserialize(input, inputFormat), validate, executionCustomizer)
    }

    /**
     * @brief Walk at the node.
     *
     * @param executionContext the execution content
     * @param node             the current node
     * @param rootNode         the root node
     * @param instanceLocation the instance location
     * @param validate         true to validate the input against the schema
     * @return the validation result
     */
    public func walkAtNode(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, validate: Bool): ValidationResult {
        return walkAtNodeInternal(executionContext, node, rootNode, instanceLocation, validate, OutputFormats.RESULT,
            Option.None)
    }

    private func walkAtNodeInternal<T>( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, validate: Bool, format: OutputFormat<T>,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T {
        if (let Some(executionCustomizer) <- executionCustomizer) {
            executionCustomizer(executionContext, this.validationContext)
        }
        // Walk through the schema.
        walk(executionContext, node, rootNode, instanceLocation, validate)
        // Get the collector context.
        let collectorContext = executionContext.getCollectorContext()

        // Load all the data from collectors into the context.
        collectorContext.loadCollectors()
        return format.format(this, executionContext.getValidationErrors(), executionContext, this.validationContext)
    }

    /**
     * @brief Override method to walk through the schema and its validators.
     *
     * This method walks through all validators in the schema, calling their walk methods.
     * Validation errors are added to executionContext.getValidationErrors().
     * It also handles pre and post walk listeners.
     *
     * @param executionContext the execution context for validation
     * @param node the current JSON node being validated
     * @param rootNode the root JSON node
     * @param instanceLocation the location of the instance being validated
     * @param shouldValidateSchema whether to validate against the schema
     */
    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Unit {
        // Walk through all the JSONWalker's.
        let validators = getValidators()
        let validatorsSize = validators.size
        if (validatorsSize == 0) {
            return
        }

        let keywordWalkListenerRunner = validationContext.getConfig().getKeywordWalkListenerRunner()

        for (i in 0..validatorsSize) {
            let validator = validators[i]
            let evaluationPathKeyword = validator.getEvaluationPath().last()
            try {
                // Call all the pre-walk listeners. If at least one of the pre walk listeners
                // returns SKIP, then skip the walk.
                if (keywordWalkListenerRunner.runPreWalkListeners(executionContext, evaluationPathKeyword.value, node,
                    rootNode, instanceLocation, this, validator)) {
                    validator.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
                }
            } finally {
                // Call all the post-walk listeners.
                keywordWalkListenerRunner.runPostWalkListeners(executionContext, evaluationPathKeyword.value, node,
                    rootNode, instanceLocation, this, validator, executionContext.getValidationErrors())
            }
        }
    }

    /**
     * @brief Creates an ExecutionContext with configuration copied from the validation context.
     *
     * This method copies execution config defaults from the validation config.
     *
     * @return the created ExecutionContext
     */
    public func createExecutionContext(): ExecutionContext {
        let config = this.validationContext.getConfig()
        // Copy execution config defaults from validation config
        let executionConfig = ExecutionConfig()
        executionConfig.setFormatAssertionsEnabled(config.getFormatAssertionsEnabled())
        executionConfig.setFailFast(config.isFailFast())

        let executionContext = ExecutionContext(executionConfig)
        return executionContext
    }

    /**
     * @brief Gets the type validator for this schema.
     *
     * @return the type validator if present, None otherwise
     */
    public func getTypeValidator(): Option<TypeValidator> {
        // As the validators are lazy loaded the typeValidator is only known if the validators are not null
        getValidators()
        return typeValidator
    }
}
// cjlint-ignore -end !G.VAR.02
// cjlint-ignore -end !G.ERR.01
