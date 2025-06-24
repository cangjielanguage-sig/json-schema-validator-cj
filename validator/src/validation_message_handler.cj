package jsonschemavalidator

import jsonschemavalidator.exceptions.ValidationMessage
import std.collection.HashMap

/**
 * !!! STUB
 * TODO: Implement this
 *
 * Validation message handler.
 */
public abstract class ValidationMessageHandler {
    protected let errorMessageType: ?ErrorMessageType
    protected let errorMessageKeyword: ?String
    protected let messageSource: MessageSource
    protected let keyword: ?Keyword
    protected let parentSchema: ?JsonSchema
    protected let schemaLocation: SchemaLocation
    protected let evaluationPath: JsonNodePath
    protected let evaluationParentSchema: ?JsonSchema
    protected let errorMessage: ?HashMap<String, String>

    protected init(
        errorMessageType: ?ErrorMessageType,
        errorMessageKeyword: ?String,
        messageSource: MessageSource,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath
    ) {
        this.errorMessageType = errorMessageType
        this.messageSource = messageSource
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.parentSchema = parentSchema
        this.evaluationParentSchema = Option.None
        this.errorMessageKeyword = errorMessageKeyword
        this.keyword = keyword

        // cjlint-ignore -start !G.VAR.02
        errorMessage = if (let Some(k) <- keyword) {
            // cjlint-ignore -end !G.VAR.02
            if (let Some(errorMessageKeyword) <- errorMessageKeyword && let Some(parentSchema) <- parentSchema) {
                Option.Some(getErrorMessage(errorMessageKeyword, parentSchema.getSchemaNode(), k.getValue()))
            } else {
                Option.None
            }
        } else {
            Option.None
        }
    }

    public init(
        errorMessageType: ?ErrorMessageType,
        errorMessageKeyword: String,
        messageSource: MessageSource,
        // cjlint-ignore -start !G.ITF.04
        keyword: Keyword,
        // cjlint-ignore -end !G.ITF.04
        parentSchema: JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        evaluationParentSchema: JsonSchema,
        errorMessage: HashMap<String, String>
    ) {
        this.errorMessageType = errorMessageType
        this.errorMessageKeyword = errorMessageKeyword
        this.messageSource = messageSource
        this.keyword = keyword
        this.parentSchema = parentSchema
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.evaluationParentSchema = evaluationParentSchema
        this.errorMessage = errorMessage
    }

    // TODO
    // cjlint-ignore -start !G.FUN.02
    private static func getErrorMessage(errorMessageKeyword: ?String, schemaNode: JsonNode, keyword: ?String): HashMap<String,
        String> {
        HashMap<String, String>()
    }
    // cjlint-ignore -end !G.FUN.02

    // TODO
    // cjlint-ignore -start !G.FUN.02
    public func handle(message: ValidationMessage): Unit {
    }
    // cjlint-ignore -end !G.FUN.02
}
