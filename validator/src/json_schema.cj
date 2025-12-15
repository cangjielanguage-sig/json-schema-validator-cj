package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import std.collection.ArrayList
import stdx.encoding.json.JsonValue
import std.convert.Parsable
import std.core.StringBuilder
import stdx.encoding.json.JsonObject
import std.sort.sort

type JsonSchemaRefSupplier = () -> ?JsonSchema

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
    public static var validateCounter: Int64 = 0
    private var id: ?String = None
    private var validators: ArrayList<JsonValidator> = ArrayList<JsonValidator>()
    private var validatorsLoaded: Bool = false
    private var recursiveAnchor: Bool = false
    private var typeValidator: ?TypeValidator = None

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
        validators: ArrayList<JsonValidator>,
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
        this.validators = validators
        this.validatorsLoaded = validatorsLoaded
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
        validateCounter = validateCounter + 1
        if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
            if (let Some(discriminator) <- this.schemaNode.tryObjectField("discriminator") && let Some(discriminatorContext) <- executionContext
                .getCurrentDiscriminatorContext()) {
                discriminatorContext.registerDiscriminator(schemaLocation, discriminator)
            }
        }

        let validators = getValidators()
        if (!validators.isEmpty()) {
            for (i in 0..validators.size) {
                let v = validators[i]
                v.validate(executionContext, jsonNode, rootNode, instanceLocation)
            }
        }

        if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
            if (let Some(discriminator) <- this.schemaNode.tryObjectField("discriminator") && let Some(discriminatorContext) <- executionContext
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

                let discriminatorPropertyName = discriminatorToUse.tryStringField("propertyName") ?? ""
                let discriminatorPropertyValue = jsonNode.tryStringField(discriminatorPropertyName)
                checkDiscriminatorMatch(discriminatorContext, discriminatorToUse, discriminatorPropertyValue, this)
            }
        }

        if (!executionContext.getValidationErrors().isEmpty()) {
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
        this.validate(executionContext, node, node, JsonNodePath.root(PathType.JsonPointer))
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
        validate(executionContext, node, node, JsonNodePath.root(PathType.JsonPointer))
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
        validate(executionContext, jsonValue, jsonValue, JsonNodePath.root(PathType.JsonPointer))
        let errors = executionContext.getValidationErrors()
        
        // Print and reset all validator counters (only non-zero)
        println("Validator counters:")
        if (JsonSchema.validateCounter != 0) {
            println("  JsonSchema: ${JsonSchema.validateCounter}")
        }
        if (AdditionalPropertiesValidator.validateCounter != 0) {
            println("  AdditionalPropertiesValidator: ${AdditionalPropertiesValidator.validateCounter}")
        }
        if (AllOfValidator.validateCounter != 0) {
            println("  AllOfValidator: ${AllOfValidator.validateCounter}")
        }
        if (AnyOfValidator.validateCounter != 0) {
            println("  AnyOfValidator: ${AnyOfValidator.validateCounter}")
        }
        if (ConstValidator.validateCounter != 0) {
            println("  ConstValidator: ${ConstValidator.validateCounter}")
        }
        if (ContainsValidator.validateCounter != 0) {
            println("  ContainsValidator: ${ContainsValidator.validateCounter}")
        }
        if (ContentEncodingValidator.validateCounter != 0) {
            println("  ContentEncodingValidator: ${ContentEncodingValidator.validateCounter}")
        }
        if (ContentMediaTypeValidator.validateCounter != 0) {
            println("  ContentMediaTypeValidator: ${ContentMediaTypeValidator.validateCounter}")
        }
        if (DependenciesValidator.validateCounter != 0) {
            println("  DependenciesValidator: ${DependenciesValidator.validateCounter}")
        }
        if (DynamicRefValidator.validateCounter != 0) {
            println("  DynamicRefValidator: ${DynamicRefValidator.validateCounter}")
        }
        if (EnumValidator.validateCounter != 0) {
            println("  EnumValidator: ${EnumValidator.validateCounter}")
        }
        if (FalseValidator.validateCounter != 0) {
            println("  FalseValidator: ${FalseValidator.validateCounter}")
        }
        if (FormatValidator.validateCounter != 0) {
            println("  FormatValidator: ${FormatValidator.validateCounter}")
        }
        if (IfValidator.validateCounter != 0) {
            println("  IfValidator: ${IfValidator.validateCounter}")
        }
        if (ItemsValidator.validateCounter != 0) {
            println("  ItemsValidator: ${ItemsValidator.validateCounter}")
        }
        if (MaxItemsValidator.validateCounter != 0) {
            println("  MaxItemsValidator: ${MaxItemsValidator.validateCounter}")
        }
        if (MaxLengthValidator.validateCounter != 0) {
            println("  MaxLengthValidator: ${MaxLengthValidator.validateCounter}")
        }
        if (MinLengthValidator.validateCounter != 0) {
            println("  MinLengthValidator: ${MinLengthValidator.validateCounter}")
        }
        if (MinMaxContainsValidator.validateCounter != 0) {
            println("  MinMaxContainsValidator: ${MinMaxContainsValidator.validateCounter}")
        }
        if (NotAllowedValidator.validateCounter != 0) {
            println("  NotAllowedValidator: ${NotAllowedValidator.validateCounter}")
        }
        if (NotValidator.validateCounter != 0) {
            println("  NotValidator: ${NotValidator.validateCounter}")
        }
        if (OneOfValidator.validateCounter != 0) {
            println("  OneOfValidator: ${OneOfValidator.validateCounter}")
        }
        if (PatternPropertiesValidator.validateCounter != 0) {
            println("  PatternPropertiesValidator: ${PatternPropertiesValidator.validateCounter}")
        }
        if (PrefixItemsValidator.validateCounter != 0) {
            println("  PrefixItemsValidator: ${PrefixItemsValidator.validateCounter}")
        }
        if (PropertiesValidator.validateCounter != 0) {
            println("  PropertiesValidator: ${PropertiesValidator.validateCounter}")
        }
        if (PropertyNamesValidator.validateCounter != 0) {
            println("  PropertyNamesValidator: ${PropertyNamesValidator.validateCounter}")
        }
        if (ReadOnlyValidator.validateCounter != 0) {
            println("  ReadOnlyValidator: ${ReadOnlyValidator.validateCounter}")
        }
        if (RecursiveRefValidator.validateCounter != 0) {
            println("  RecursiveRefValidator: ${RecursiveRefValidator.validateCounter}")
        }
        if (RefValidator.validateCounter != 0) {
            println("  RefValidator: ${RefValidator.validateCounter}")
        }
        if (RequiredValidator.validateCounter != 0) {
            println("  RequiredValidator: ${RequiredValidator.validateCounter}")
        }
        if (TypeValidator.validateCounter != 0) {
            println("  TypeValidator: ${TypeValidator.validateCounter}")
        }
        if (UnevaluatedItemsValidator.validateCounter != 0) {
            println("  UnevaluatedItemsValidator: ${UnevaluatedItemsValidator.validateCounter}")
        }
        if (UnevaluatedPropertiesValidator.validateCounter != 0) {
            println("  UnevaluatedPropertiesValidator: ${UnevaluatedPropertiesValidator.validateCounter}")
        }
        if (UnionTypeValidator.validateCounter != 0) {
            println("  UnionTypeValidator: ${UnionTypeValidator.validateCounter}")
        }
        if (UniqueItemsValidator.validateCounter != 0) {
            println("  UniqueItemsValidator: ${UniqueItemsValidator.validateCounter}")
        }
        if (WriteOnlyValidator.validateCounter != 0) {
            println("  WriteOnlyValidator: ${WriteOnlyValidator.validateCounter}")
        }
        
        // Calculate and print sum of all counters
        let totalSum = JsonSchema.validateCounter +
            AdditionalPropertiesValidator.validateCounter +
            AllOfValidator.validateCounter +
            AnyOfValidator.validateCounter +
            ConstValidator.validateCounter +
            ContainsValidator.validateCounter +
            ContentEncodingValidator.validateCounter +
            ContentMediaTypeValidator.validateCounter +
            DependenciesValidator.validateCounter +
            DynamicRefValidator.validateCounter +
            EnumValidator.validateCounter +
            FalseValidator.validateCounter +
            FormatValidator.validateCounter +
            IfValidator.validateCounter +
            ItemsValidator.validateCounter +
            MaxItemsValidator.validateCounter +
            MaxLengthValidator.validateCounter +
            MinLengthValidator.validateCounter +
            MinMaxContainsValidator.validateCounter +
            NotAllowedValidator.validateCounter +
            NotValidator.validateCounter +
            OneOfValidator.validateCounter +
            PatternPropertiesValidator.validateCounter +
            PrefixItemsValidator.validateCounter +
            PropertiesValidator.validateCounter +
            PropertyNamesValidator.validateCounter +
            ReadOnlyValidator.validateCounter +
            RecursiveRefValidator.validateCounter +
            RefValidator.validateCounter +
            RequiredValidator.validateCounter +
            TypeValidator.validateCounter +
            UnevaluatedItemsValidator.validateCounter +
            UnevaluatedPropertiesValidator.validateCounter +
            UnionTypeValidator.validateCounter +
            UniqueItemsValidator.validateCounter +
            WriteOnlyValidator.validateCounter
        println("  Total sum: ${totalSum}")
        
        // Reset all counters
        JsonSchema.validateCounter = 0
        AdditionalPropertiesValidator.validateCounter = 0
        AllOfValidator.validateCounter = 0
        AnyOfValidator.validateCounter = 0
        ConstValidator.validateCounter = 0
        ContainsValidator.validateCounter = 0
        ContentEncodingValidator.validateCounter = 0
        ContentMediaTypeValidator.validateCounter = 0
        DependenciesValidator.validateCounter = 0
        DynamicRefValidator.validateCounter = 0
        EnumValidator.validateCounter = 0
        FalseValidator.validateCounter = 0
        FormatValidator.validateCounter = 0
        IfValidator.validateCounter = 0
        ItemsValidator.validateCounter = 0
        MaxItemsValidator.validateCounter = 0
        MaxLengthValidator.validateCounter = 0
        MinLengthValidator.validateCounter = 0
        MinMaxContainsValidator.validateCounter = 0
        NotAllowedValidator.validateCounter = 0
        NotValidator.validateCounter = 0
        OneOfValidator.validateCounter = 0
        PatternPropertiesValidator.validateCounter = 0
        PrefixItemsValidator.validateCounter = 0
        PropertiesValidator.validateCounter = 0
        PropertyNamesValidator.validateCounter = 0
        ReadOnlyValidator.validateCounter = 0
        RecursiveRefValidator.validateCounter = 0
        RefValidator.validateCounter = 0
        RequiredValidator.validateCounter = 0
        TypeValidator.validateCounter = 0
        UnevaluatedItemsValidator.validateCounter = 0
        UnevaluatedPropertiesValidator.validateCounter = 0
        UnionTypeValidator.validateCounter = 0
        UniqueItemsValidator.validateCounter = 0
        WriteOnlyValidator.validateCounter = 0
        
        return errors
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
        try {
            this.validate(executionContext, jsonNode)
        } catch (e: FailFastAssertionException) {
            // Errors from exception are already in executionContext
        }

        return outputFormat.format(this, executionContext.getValidationErrors(), executionContext, validationContext)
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
                    let idSchemaLocation = schemaLocation.append(validationContext.getMetaSchema().getIdKeyword())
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
            ArrayList<JsonValidator>(),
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
     * @brief Gets the keyword associated with this schema.
     *
     * @return the keyword string
     */
    public func getKeyword(): String {
        return "STUB: getKeyword()"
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
                let validationMessage = message()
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
            let path = getEvaluationPath().append(boolValue.toString())
            let validator = validationContext.newValidator(
                getSchemaLocation().append(boolValue.toString()),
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

                        if (pname == "$recursiveAnchor") {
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
                            .newValidator(schemaPath, path, pname, nodeToUse, this)) {
                            validatorsList.add(validator)

                            if (pname == "$ref") {
                                refValidator = validator
                            } else if (pname == "type") {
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
    public func getValidators(): ArrayList<JsonValidator> {
        if (!this.validatorsLoaded) {
            this.validators = read(getSchemaNode())
            this.validatorsLoaded = true
        }
        validators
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
        node.tryNestedValueByPropertyOrIndex(propertyOrIndex).getOrThrow()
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
        "JsonSchema(id=${id})"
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
        if (!this.validatorsLoaded) {
            let validators = getValidators()
            if (!validators.isEmpty()) {
                for (validator in validators) {
                    validator.preloadJsonSchema()
                }
            }
            /*
             * This is only set to true after the preload as it may throw an exception for
             * instance if the remote host is unavailable and we may want to be able to try
             * again.
             */
            this.validatorsLoaded = true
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
            let validators: ArrayList<JsonValidator> = ArrayList<JsonValidator>()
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
        if (validators.isEmpty()) {
            return
        }
        for (validator in validators) {
            let evaluationPathWithKeyword = validator.getEvaluationPath()
            try {
                // Call all the pre-walk listeners. If at least one of the pre walk listeners
                // returns SKIP, then skip the walk.
                if (this
                    .validationContext
                    .getConfig()
                    .getKeywordWalkListenerRunner()
                    .runPreWalkListeners(executionContext, evaluationPathWithKeyword.last(), node, rootNode,
                        instanceLocation, this, validator)) {
                    validator.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
                }
            } finally {
                // Call all the post-walk listeners.
                this
                    .validationContext
                    .getConfig()
                    .getKeywordWalkListenerRunner()
                    .runPostWalkListeners(executionContext, evaluationPathWithKeyword.last(), node, rootNode,
                        instanceLocation, this, validator, executionContext.getValidationErrors())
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
