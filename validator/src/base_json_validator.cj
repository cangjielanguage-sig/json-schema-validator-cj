package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import jsonschemavalidator.exceptions.ValidationMessage
import std.collection.HashMap

abstract class BaseJsonValidator <: ValidationMessageHandler & JsonValidator {
    protected let suppressSubSchemaRetrieval: Bool

    protected let schemaNode: JsonNode

    protected let validationContext: ValidationContext

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonNode,
        parentSchema: ?JsonSchema,
        errorMessageType: ?ErrorMessageType,
        keyword: ?Keyword,
        validationContext: ValidationContext
    ) {
        this(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext,
            false)
    }

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonNode,
        parentSchema: ?JsonSchema,
        errorMessageType: ?ErrorMessageType,
        keyword: ?Keyword,
        validationContext: ValidationContext,
        suppressSubSchemaRetrieval: Bool
    ) {
        super(
            errorMessageType,
            if (let Some(config) <- validationContext.getConfig()) {
                config.getErrorMessageKeyword()
            } else {
                Option.None
            },
            if (let Some(config) <- validationContext.getConfig()) {
                config.getMessageSource()
            } else {
                DefaultMessageSource.getInstance()
            },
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
        schemaNode: JsonNode,
        validationContext: ValidationContext,
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: String,
        messageSource: MessageSource,
        keyword: Keyword,
        parentSchema: JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        evaluationParentSchema: JsonSchema,
        errorMessage: HashMap<String, String>
    ) {
        super(
            errorMessageType,
            errorMessageKeyword,
            messageSource,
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

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.02
    public open func validate(executionContext: ExecutionContext, node: JsonNode, rootNode: JsonNode,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02

    public func getSchemaNode(): JsonNode {
        schemaNode
    }
}
