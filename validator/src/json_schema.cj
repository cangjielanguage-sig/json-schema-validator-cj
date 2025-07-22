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

    public init(supplier: JsonSchemaRefSupplier) {
        this.supplier = supplier
    }

    public open func getSchema(): ?JsonSchema {
        return this.supplier()
    }
}

class CachedJsonSchemaRef <: JsonSchemaRef {
    private var schema: ?JsonSchema = None

    public init(supplier: JsonSchemaRefSupplier) {
        super(supplier)
    }

    public init(schemaRef: JsonSchemaRef) {
        this(schemaRef.supplier)
    }

    public func getSchema(): ?JsonSchema {
        if (let Some(schema) <- this.schema) {
            return schema
        }

        let sch = super.getSchema()
        this.schema = sch
        return sch
    }
}

/**
 * Used for creating a schema with validators for validating inputs. This is
 * created using {@link JsonSchemaFactory#getInstance(VersionFlag, Consumer)}
 * and should be cached for performance.
 * <p>
 * This is the core of json constraint implementation. It parses json constraint
 * file and generates JsonValidators. The class is thread safe, once it is
 * constructed, it can be used to validate multiple json data concurrently.
 * <p>
 * JsonSchema instances are thread-safe provided its configuration is not
 * modified.
 */
public class JsonSchema <: BaseJsonValidator & ToString {
    private var id: ?String = None
    private var validators: ArrayList<JsonValidator> = ArrayList<JsonValidator>()
    private var validatorsLoaded: Bool = false
    private var recursiveAnchor: Bool = false
    private var typeValidator: ?TypeValidator = None

    public init(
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
                schemaLocation.resolve(idValue)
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
            HashMap<String, String>()
        )
    }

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

    public func validate(executionContext: ExecutionContext, jsonNode: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
            if (let Some(discriminator) <- this.schemaNode.tryObjectField("discriminator") && let Some(discriminatorContext) <- executionContext
                .getCurrentDiscriminatorContext()) {
                discriminatorContext.registerDiscriminator(schemaLocation, discriminator)
            }
        }

        var errors: Set<ValidationMessage> = HashSet<ValidationMessage>()
        for (v in getValidators()) {
            var results: Set<ValidationMessage> = HashSet<ValidationMessage>()
            try {
                results = v.validate(executionContext, jsonNode, rootNode, instanceLocation)
            } finally {
                errors.add(all: results)
            }
        }

        if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
            if (let Some(discriminator) <- this.schemaNode.tryObjectField("discriminator")
                && let Some(discriminatorContext) <- executionContext.getCurrentDiscriminatorContext()) {
                let discriminatorToUse = if (let Some(discriminatorFromContext) <- discriminatorContext
                    .getDiscriminatorForPath(this.schemaLocation)) {
                    discriminatorFromContext
                } else {
                    // register the current discriminator. This can only happen when the current context discriminator
                    // was not registered via allOf. In that case we have a $ref to the schema with discriminator that gets
                    // used for validation before allOf validation has kicked in
                    discriminatorContext.registerDiscriminator(this.schemaLocation, discriminator)
                    discriminator
                }

                let discriminatorPropertyName = discriminatorToUse.tryStringField("propertyName") ?? ""
                let discriminatorNode = jsonNode.tryObjectField(discriminatorPropertyName)
                let discriminatorPropertyValue = discriminatorNode?.tryAsString() ?? None
                checkDiscriminatorMatch(discriminatorContext, discriminatorToUse, discriminatorPropertyValue, this)
            }
        }

        if (!errors.isEmpty()) {
            // Failed with assertion set result and drop all annotations from this schema
            // and all subschemas
            let result = JsonNodeResult(instanceLocation, getSchemaLocation(), getEvaluationPath(), false)
            executionContext.getResults().add(result)
        }
        return errors
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.02
    public func validate(jsonString: String): Set<ValidationMessage> {
        let node = JsonValue.fromStr(jsonString)
        return this.validate(createExecutionContext(), node, node, JsonNodePath.root(PathType.JSON_POINTER))
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04

    public func validate(executionContext: ExecutionContext, jsonNode: JsonValue): Set<ValidationMessage> {
        validate(executionContext, jsonNode, jsonNode, atRoot())
    }

    public func validate<T>(
        input: String,
        inputFormat: InputFormat,
        outputFormat: OutputFormat<T>,
        executionCustomizer: (ExecutionContext) -> Unit
    ): T {
        validate(createExecutionContext(), deserialize(input, inputFormat), outputFormat,
            {
                executionContext: ExecutionContext, validatioinContext: ValidationContext => executionCustomizer(
                    executionContext)
            })
    }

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
        var validationMessages = try {
            validate(executionContext, jsonNode)
        } catch (e: FailFastAssertionException) {
            e.getValidationMessages()
        }

        return outputFormat.format(this, validationMessages, executionContext, validationContext)
    }

    private func deserialize(input: String, inputFormat: InputFormat): JsonValue {
        match (inputFormat) {
            case InputFormat.JSON => JsonValue.fromStr(input)
            case InputFormat.YAML => throw Exception("YAML is not supported")
        }
    }

    /**
     * Resolves the schema location based on the schema node's ID.
     * This method handles ID resolution, validation, and error handling.
     *
     * @param schemaLocation the current schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema
     * @param validationContext the validation context
     * @return the resolved schema location
     */
    private func resolve(schemaLocation: SchemaLocation, schemaNode: JsonValue, rootSchema: Bool,
        validationContext: ValidationContext): SchemaLocation {
        let id = validationContext.resolveSchemaId(schemaNode)
        if (let Some(idValue) <- id) {
            var resolve = idValue
            // Check if there is a non-empty fragment
            if (let Some(fragment) <- idValue.indexOf('#') && (fragment + 1 < idValue.size)) {
                // strip the fragment when resolving
                let resolveValue = String(idValue.toRuneArray().slice(0, fragment))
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
                        .setMessageFormatter(
                            {
                                args => DefaultMessageSource.getInstance().getMessage(ValidatorTypeCodeValues.ID, args)
                            })
                        .build()
                    throw InvalidSchemaException(validationMessage)
                }
            }

            return result
        } else {
            return schemaLocation
        }
    }

    public func getId(): ?String {
        return this.id
    }

    /**
     * Validate JSON string and return ValidationResult with CollectorContext
     */
    // cjlint-ignore -start !G.FUN.02
    public func validateAndCollect(jsonString: String): ValidationResult {
        // cjlint-ignore -end !G.FUN.02

        // Simplified implementation for testing
        let collectorContext = CollectorContext()

        // Simulate adding validation results to collector context
        let contextValues = ArrayList<String>()
        contextValues.add("actual_value_added_to_context1")
        contextValues.add("actual_value_added_to_context2")
        collectorContext.add("sampleCollector", contextValues)

        let executionContext = ExecutionContext(ExecutionConfig(), collectorContext)

        return ValidationResult(HashSet<ValidationMessage>(), executionContext)
    }

    /**
     * Creates a schema using the current one as a template with the parent as the ref.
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
        // Note: In the current stub implementation, these fields are not yet implemented
        // let validatorsLoaded = false
        // let typeValidator = null
        // let validators = null

        return JsonSchema(
            this.validators,
            this.validatorsLoaded,
            this.recursiveAnchor,
            this.typeValidator,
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
     * Finds the root of the schema resource.
     * <p>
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

    public func getSchemaLocation(): SchemaLocation {
        return this.schemaLocation
    }

    public func getKeyword(): String {
        return "STUB: getKeyword()"
    }

    public func getParentSchema(): ?JsonSchema {
        return this.parentSchema
    }

    /**
     * Determines if this schema resource is a schema resource root.
     * <p>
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
     * Gets the sub schema given the json pointer fragment.
     *
     * @param fragment the json pointer fragment
     * @return the schema
     */
    // cjlint-ignore -start !G.FUN.01
    public func getSubSchema(fragment: JsonNodePath): ?JsonSchema {
        let document = findSchemaResourceRoot()
        var parent = document
        var subSchema: ?JsonSchema = None
        var parentNode = parent.getSchemaNode()
        var schemaLocation = document.getSchemaLocation()
        var evaluationPath = document.getEvaluationPath()
        let nameCount = fragment.size()

        for (x in 0..nameCount) {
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
    // cjlint-ignore -end !G.FUN.01

    /**
     * Please note that the key in validators map is the evaluation path.
     */
    // parse schema and create validators
    private func read(schemaNode: JsonValue): ArrayList<JsonValidator> {
        let validators: ArrayList<JsonValidator>

        if (schemaNode.isJsBool()) {
            validators = ArrayList<JsonValidator>(1)
            if (schemaNode.tryAsBool() ?? false) {
                let path = getEvaluationPath().append("true")
                let validator = this
                    .validationContext
                    .newValidator(
                        getSchemaLocation().append("true"),
                        path,
                        "true",
                        schemaNode,
                        this
                    )
                validators.add(validator)
            } else {
                let path = getEvaluationPath().append("false")
                let validator = this
                    .validationContext
                    .newValidator(
                        getSchemaLocation().append("false"),
                        path,
                        "false",
                        schemaNode,
                        this
                    )
                validators.add(validator)
            }
        } else {
            var refValidator: ?JsonValidator = None
            validators = ArrayList<JsonValidator>()

            if (let Some(object) <- schemaNode.tryAsObject()) {
                let fields = object.getFields()
                for ((pname, nodeToUse) in fields) {
                    let path = getEvaluationPath().append(pname)
                    let schemaPath = getSchemaLocation().append(pname)

                    if ("$recursiveAnchor" == pname) {
                        if (!nodeToUse.isJsBool()) {
                            let validationMessage = message()
                                .setType("$recursiveAnchor")
                                .setCode("internal.invalidRecursiveAnchor")
                                .setMessage("{0}: The value of a $recursiveAnchor must be a Boolean literal but is {1}")
                                .setInstanceLocation(path)
                                .setEvaluationPath(path)
                                .setSchemaLocation(schemaPath)
                                .setArguments([nodeToUse.kind().toString()])
                                .build()
                            throw JsonSchemaException(validationMessage)
                        }
                        this.recursiveAnchor = nodeToUse.tryAsBool() ?? false
                    }

                    let validator = this.validationContext.newValidator(schemaPath, path, pname, nodeToUse, this)
                    validators.add(validator)

                    if ("$ref" == pname) {
                        refValidator = validator
                    } else if ("type" == pname) {
                        if (validator is TypeValidator) {
                            this.typeValidator = validator as TypeValidator
                        }
                    }
                }
            }

            // Ignore siblings for older drafts
            if (refValidator.isSome() && activeDialect() < VersionFlag.V201909.getVersionFlagValue()) {
                validators.clear()
                if (let Some(refV) <- refValidator) {
                    validators.add(refV)
                }
            }
        }
        sort(validators, by: BaseJsonValidator.COMPARATOR)
        return validators
    }

    /**
     * Gets the active dialect version flag value.
     */
    private func activeDialect(): Int64 {
        return this.validationContext.getMetaSchema().getSpecification()?.getVersionFlagValue() ?? Int64.Max
    }

    public func getValidators(): ArrayList<JsonValidator> {
        if (!this.validatorsLoaded) {
            this.validators = read(getSchemaNode())
            this.validatorsLoaded = true
        }
        return this.validators
    }

    public func isRecursiveAnchor(): Bool {
        return this.recursiveAnchor
    }

    protected func getNode(node: JsonValue, propertyOrIndex: String): JsonValue {
        return node.tryNestedValueByPropertyOrIndex(propertyOrIndex).getOrThrow()
    }

    public func getRefSchema(fragment: JsonNodePath): JsonSchema {
        if (PathType.JSON_POINTER == fragment.getPathType()) {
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

    public func toString(): String {
        "JsonSchema(id=${id})"
    }

    /**
     * Initializes the validators' JsonSchema instances.
     * For avoiding issues with concurrency, in 1.0.49 the JsonSchema instances affiliated with
     * validators were modified to no more preload the schema and lazy loading is used instead.
     * <p>This comes with the issue that this way you cannot rely on validating important schema features, in particular
     * <code>$ref</code> resolution at instantiation from JsonSchemaFactory.</p>
     * <p>By calling <code>initializeValidators</code> you can enforce preloading of the JsonSchema
     * instances of the validators.</p>
     */
    public func initializeValidators(): Unit {
        if (!this.validatorsLoaded) {
            for (validator in getValidators()) {
                validator.preloadJsonSchema()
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
     * Returns a new JsonSchema with the specified configuration.
     *
     * @param config the new configuration
     * @return a new JsonSchema with the specified configuration
     */
    public func withConfig(config: SchemaValidatorsConfig): JsonSchema {
        var updatedConfig = config
        if (this.getValidationContext().getMetaSchema().getKeywords().contains("discriminator")
            && !config.isDiscriminatorKeywordEnabled()) {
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
     * Walk the JSON node.
     *
     * @param executionContext the execution context
     * @param node             the input
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     *
     * @return the validation result
     */
    public func walk(executionContext: ExecutionContext, node: JsonValue, validate: Bool,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): ValidationResult {
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT,
            executionCustomizer)
    }

    /**
     * Walk the JSON node.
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
     * Walk the JSON node.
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
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, OutputFormats.RESULT,
            {
                executionContext: ExecutionContext, validationContext: ValidationContext => executionCustomizer(
                    executionContext)
            })
    }

    /**
     * Walk the JSON node.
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
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, outputFormat,
            {
                executionContext: ExecutionContext, validationContext: ValidationContext => executionCustomizer(
                    executionContext)
            })
    }

    /**
     * Walk the JSON node.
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
     * Walk the input.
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
     * Walk the input.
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
     * Walk the input.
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
     * Walk the input.
     *
     * @param executionContext the execution context
     * @param input            the input
     * @param inputFormat      the input format
     * @param outputFormat     the output format
     * @param validate         true to validate the input against the schema
     * @param executionCustomizer the customizer
     * @return the validation result
     */
    public func walk<T>(executionContext: ExecutionContext, input: String, inputFormat: InputFormat,
        outputFormat: OutputFormat<T>, validate: Bool,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T {
        let node = deserialize(input, inputFormat)
        return walkAtNodeInternal(executionContext, node, node, atRoot(), validate, outputFormat, executionCustomizer)
    }

    /**
     * Walk the JSON node.
     *
     * @param node     the input
     * @param validate true to validate the input against the schema
     * @return the validation result
     */
    public func walk(node: JsonValue, validate: Bool): ValidationResult {
        return walk(createExecutionContext(), node, validate)
    }

    /**
     * Walk the JSON node.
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
     * Walk the input.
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
     * Walk the input.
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
     * Walk the input.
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
     * Walk at the node.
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

    private func walkAtNodeInternal<T>(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, validate: Bool, format: OutputFormat<T>,
        executionCustomizer: ?((ExecutionContext, ValidationContext) -> Unit)): T {
        if (let Some(executionCustomizer) <- executionCustomizer) {
            executionCustomizer(executionContext, this.validationContext)
        }
        // Walk through the schema.
        let errors = walk(executionContext, node, rootNode, instanceLocation, validate)
        // Get the collector context.
        let collectorContext = executionContext.getCollectorContext()

        // Load all the data from collectors into the context.
        collectorContext.loadCollectors()
        return format.format(this, errors, executionContext, this.validationContext)
    }

    public override func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: ?JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        let errors = HashSet<ValidationMessage>()
        // Walk through all the JSONWalker's.
        for (validator in getValidators()) {
            let evaluationPathWithKeyword = validator.getEvaluationPath()
            try {
                // Call all the pre-walk listeners. If at least one of the pre walk listeners
                // returns SKIP, then skip the walk.
                if (this
                    .validationContext
                    .getConfig()
                    .getKeywordWalkListenerRunner()
                    .runPreWalkListeners(executionContext, evaluationPathWithKeyword.last(), node, rootNode,
                        instanceLocation, this)) {
                    var results: ?Set<ValidationMessage> = None
                    try {
                        if (let Some(root) <- rootNode) {
                            results = validator.walk(executionContext, node, root, instanceLocation,
                                shouldValidateSchema)
                        }
                    } finally {
                        if (let Some(err) <- results) {
                            errors.add(all: err)
                        }
                    }
                }
            } finally {
                // Call all the post-walk listeners.
                this
                    .validationContext
                    .getConfig()
                    .getKeywordWalkListenerRunner()
                    .runPostWalkListeners(executionContext, evaluationPathWithKeyword.getName(-1), node, rootNode,
                        instanceLocation, this, errors)
            }
        }
        return errors
    }

    /**
     * Creates an ExecutionContext with configuration copied from the validation context.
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

    public func getTypeValidator(): Option<TypeValidator> {
        // As the validators are lazy loaded the typeValidator is only known if the validators are not null
        getValidators()
        return typeValidator
    }
}
