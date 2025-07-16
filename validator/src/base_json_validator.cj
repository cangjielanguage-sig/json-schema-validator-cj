package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonString
import stdx.log.Logger
import stdx.log.getGlobalLogger

abstract class BaseJsonValidator <: ValidationMessageHandler & JsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    // Static variables for each root type
    private static let JSON_POINTER_ROOT: JsonNodePath = JsonNodePath.root(PathType.JSON_POINTER)
    private static let JSON_PATH_ROOT: JsonNodePath = JsonNodePath.root(PathType.JSON_PATH)
    private static let URI_REFERENCE_ROOT: JsonNodePath = JsonNodePath.root(PathType.URI_REFERENCE)

    protected let suppressSubSchemaRetrieval: Bool
    protected let schemaNode: JsonValue
    protected let validationContext: ValidationContext

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: Keyword,
        validationContext: ValidationContext
    ) {
        this(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext,
            false)
    }

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: ?Keyword,
        validationContext: ValidationContext,
        suppressSubSchemaRetrieval: Bool
    ) {
        super(
            errorMessageType,
            validationContext.getConfig().getErrorMessageKeyword(),
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath
        )

        this.validationContext = validationContext
        this.schemaNode = schemaNode
        this.suppressSubSchemaRetrieval = suppressSubSchemaRetrieval
    }

    public init(
        suppressSubSchemaRetrieval: Bool,
        schemaNode: JsonValue,
        validationContext: ValidationContext,
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: ?String,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        evaluationParentSchema: JsonSchema,
        errorMessage: ?Map<String, String>
    ) {
        super(
            errorMessageType,
            errorMessageKeyword,
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath,
            evaluationParentSchema,
            errorMessage
        )
        this.suppressSubSchemaRetrieval = suppressSubSchemaRetrieval
        this.schemaNode = schemaNode
        this.validationContext = validationContext
    }

    /**
     * Returns the root JsonNodePath for the specified path type.
     * This method provides convenient access to root paths for different path types.
     *
     * @param pathType the type of path to get the root for
     * @return the root JsonNodePath for the specified path type
     * @throws JsonSchemaException if the path type is not supported
     */
    protected func atRoot(): JsonNodePath {
        match (this.validationContext.getConfig().getPathType()) {
            case PathType.JSON_POINTER => return JSON_POINTER_ROOT
            case PathType.JSON_PATH => return JSON_PATH_ROOT
            case PathType.URI_REFERENCE => return URI_REFERENCE_ROOT
            case _ => throw JsonSchemaException("Unsupported path type")
        }
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.02
    public open func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02

    /**
     * Default implementation of walk method that provides schema walking capability.
     * Subclasses should override this method to handle sub-schema walking.
     */
    public open func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        if (shouldValidateSchema) {
            return validate(executionContext, node, rootNode, instanceLocation)
        }
        return HashSet<ValidationMessage>()
    }

    /**
     * Preloads multiple JSON schemas from a collection. This method is used to preload schemas
     * that are referenced in the current schema, improving performance by loading them upfront
     * rather than on-demand during validation.
     *
     * @param schemas list of schemas to preload
     */
    public open func preloadJsonSchemas(schemas: Collection<JsonSchema>): Unit {
        for (schema in schemas) {
            // TODO call initialize on each schema
        }
    }

    public open func message(): MessageSourceValidationMessageBuilder {
        super.message().setSchemaNode(this.schemaNode)
    }

    /**
     * Gets the schema node associated with this validator.
     */
    public func getSchemaNode(): JsonValue {
        return schemaNode
    }

    /**
     * Gets the validation context associated with this validator.
     */
    public func getValidationContext(): ValidationContext {
        return validationContext
    }

    /**
     * Gets whether sub-schema retrieval is suppressed.
     */
    public func isSuppressSubSchemaRetrieval(): Bool {
        return suppressSubSchemaRetrieval
    }

    /**
     * Gets the keyword associated with this validator.
     */
    public open func getKeyword(): String {
        if (let Some(keyword) <- keyword) {
            return keyword.getValue()
        }
        return String.empty
    }

    /**
     * Gets the parent schema associated with this validator.
     */
    protected open func getParentSchema(): ?JsonSchema {
        return parentSchema
    }

    /**
     * Static method to obtain a sub-schema node from a parent schema node.
     * This method navigates through the schema structure to find the specified sub-schema.
     *
     * @param schemaNode the parent schema node
     * @param validationContext the validation context
     * @return the sub-schema if found, or None if not found
     */
    public static func obtainSubSchemaNode(schemaNode: JsonValue, validationContext: ValidationContext): ?JsonSchema {
        match (schemaNode.kind()) {
            case JsonKind.JsObject =>
                let schemaObject = schemaNode.asObject()
                if (let Some(subSchema) <- schemaObject.get("id")) {
                    if (let Some(schema) <- schemaObject.get("$schema")) {
                        if (subSchema.toJsonString() == schema.toJsonString()) {
                            return Option.None
                        }
                    }
                    let text = (subSchema as JsonString)?.getValue()
                    if (let Some(nodeValue) <- text) {
                        // Use the ValidationContext to create a new schema at this location
                        let schemaLocation = SchemaLocation.of(nodeValue)
                        return validationContext
                            .getJsonSchemaFactory()
                            .getSchema(schemaLocation, validationContext.getConfig());
                    } else {
                        return Option.None
                    }
                }
            case _ =>
                // If not an object, return None
                return Option.None
        }
        return Option.None
    }

    /**
     * Fetches a sub-schema node by checking for an "id" field and retrieving the schema.
     * This method is similar to obtainSubSchemaNode but is an instance method that uses
     * the current validator's validation context.
     *
     * @return the sub-schema if found, or None if not found
     */
    public func fetchSubSchemaNode(): ?JsonSchema {
        return if (suppressSubSchemaRetrieval) {
            None
        } else {
            obtainSubSchemaNode(this.schemaNode, this.validationContext)
        }
    }

    /**
     * Gets the evaluation parent schema associated with this validator.
     */
    public open func getEvaluationParentSchema(): ?JsonSchema {
        return if (evaluationParentSchema.isNone()) {
            getParentSchema()
        } else {
            evaluationParentSchema
        }
    }

    /**
     * Gets the type value of a field in a JSON node.
     * This method determines the type of a specific field within a JSON object.
     *
     * @param node the JSON node to check
     * @return the type of the field as a string, or "unknown" if not found
     */
    protected func getNodeFieldType(node: JsonValue): ?String {
        match (node.kind()) {
            case JsonKind.JsObject =>
                let object = node.asObject()
                if (let Some(fieldValue) <- object.get("type")) {
                    return (fieldValue as JsonString)?.getValue()
                } else {
                    return None
                }
            case _ => return None
        }
    }

    public open func getEvaluationPath(): JsonNodePath {
        return evaluationPath
    }

    public open func getSchemaLocation(): SchemaLocation {
        return schemaLocation
    }

    public func logDebug(executionContext: ExecutionContext, node: JsonValue, rootNode: ?JsonValue,
        instanceLocation: JsonNodePath): Unit {
        // TODO: find out how to determine whether debug mode is enabled
        LOGGER.debug(
            "validate(${node.toString()}, rootNode=${rootNode?.toString()}, instanceLocation=${instanceLocation.toString()})")
    }

    /**
     * Determines if the keyword exists adjacent in the evaluation path.
     * <p>
     * This does not check if the keyword exists in the current meta schema as this
     * can be a cross-draft case where the properties keyword is in a Draft 7 schema
     * and the unevaluatedProperties keyword is in an outer Draft 2020-12 schema.
     * <p>
     * The fact that the validator exists in the evaluation path implies that the
     * keyword was valid in whatever meta schema for that schema it was created for.
     *
     * @param keyword the keyword to check
     * @return true if found
     */
    protected func hasAdjacentKeywordInEvaluationPath(keyword: String): Bool {
        var schemaOpt = getEvaluationParentSchema()
        while (let Some(schema) <- schemaOpt) {
            for (validator in schema.getValidators()) {
                if (keyword == validator.getKeyword()) {
                    return true
                }
            }
            let evalPath = schema.getEvaluationPath()
            let element = evalPath.last()
            if (element == "properties" || element == "items") {
                // If there is a change in instance location then return false
                return false
            }
            schemaOpt = schema.getEvaluationParentSchema()
        }
        return false
    }

    /**
     * Determine if annotations should be reported.
     *
     * @param executionContext the execution context
     * @return true if annotations should be reported
     */
    protected func collectAnnotations(executionContext: ExecutionContext): Bool {
        return collectAnnotations(executionContext, getKeyword())
    }

    /**
     * Determine if annotations should be reported.
     *
     * @param executionContext the execution context
     * @param keyword the keyword
     * @return true if annotations should be reported
     */
    protected func collectAnnotations(executionContext: ExecutionContext, keyword: String): Bool {
        return executionContext.getExecutionConfig().isAnnotationCollectionEnabled() &&
            executionContext.getExecutionConfig().getAnnotationCollectionFilter()(keyword)
    }

    /**
     * Puts an annotation into the execution context.
     *
     * @param executionContext the execution context
     * @param instanceLocation the location in the instance document
     * @param value the value to annotate
     */
    func putAnnotation(executionContext: ExecutionContext, creator: (JsonNodeAnnotationBuilder) -> Unit): Unit {
        let builder = JsonNodeAnnotationBuilder()
        builder.setEvaluationPath(getEvaluationPath())
        builder.setSchemaLocation(getSchemaLocation())
        builder.setKeyword(getKeyword())
        creator(builder)
        executionContext.getAnnotations().add(builder.build())
    }
}
