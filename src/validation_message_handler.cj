package jsonschemavalidator

import std.collection.HashMap
import std.collection.Map
import std.collection.map
import std.collection.collectHashMap
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.encoding.json.JsonObject
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

/**
 * Abstract base class for handling validation messages.
 * Provides methods for creating and managing validation messages during JSON schema validation.
 */
public abstract class ValidationMessageHandler {
    protected let errorMessageType: ErrorMessageType
    protected let errorMessageKeyword: ?String
    protected let keyword: ?Keyword
    protected let parentSchema: ?JsonSchema
    protected let schemaLocation: SchemaLocation
    protected let evaluationPath: JsonNodePath
    protected let evaluationParentSchema: ?JsonSchema
    protected let errorMessage: ?Map<String, String>

    protected init(
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: ?String,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath
    ) {
        this.errorMessageType = errorMessageType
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
                    getErrorMessageInternal(errorMessageKeyword, parentSchema.getSchemaNode(), parentSchema,
                        k.getValue())
            } else {
                Option.None
            }
        } else {
            Option.None
        }
    }

    public init(
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: ?String,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        evaluationParentSchema: JsonSchema,
        errorMessage: ?Map<String, String>
    ) {
        this.errorMessageType = errorMessageType
        this.errorMessageKeyword = errorMessageKeyword
        this.keyword = keyword
        this.parentSchema = parentSchema
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.evaluationParentSchema = evaluationParentSchema
        this.errorMessage = errorMessage
    }

    public func getErrorMessage(errorMessageKeyword: String, schemaNode: JsonValue, keyword: String): Map<String, String> {
        // Public contract returns a non-optional Map; the internal lookup keeps
        // the None fast path (no empty-map allocation) and only materializes an
        // empty map here at the boundary when no custom message exists.
        return getErrorMessageInternal(errorMessageKeyword, schemaNode, this.parentSchema, keyword) ?? HashMap<String, String>()
    }

    /**
     * Creates a MessageSourceValidationMessageBuilder for building validation messages.
     * Uses DefaultMessageSource.getInstance() to get the MessageSource.
     *
     * @return a MessageSourceValidationMessageBuilder
     * @throws FailFastAssertionException when failFast is true in the observer callback
     */
    protected open func message(): MessageSourceValidationMessageBuilder {
        return MessageSourceValidationMessage.builder(
            DefaultMessageSource.getInstance(),
            this.errorMessage,
            {
                validationMessage, failFast => if (failFast) {
                    throw FailFastAssertionException(validationMessage)
                }
            }
        ).setCode(this.errorMessageType.getErrorCode()).setSchemaLocation(this.schemaLocation).setEvaluationPath(
            this.evaluationPath).setType(this.keyword?.getValue() ?? String.empty).setMessageKey(
            this.errorMessageType.getErrorCodeValue())
    }

    /**
     * Gets the error message for the given key.
     * Returns the message from the schema or errorMessage map, or the key itself if not found.
     */
    private static func getErrorMessageInternal(errorMessageKeyword: String, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, keyword: String): ?Map<String, String> {
        // First try to get message from schema using getMessageNode

        let message = getMessageNode(errorMessageKeyword, schemaNode, parentSchema, keyword)
        match (message) {
            case Some(messageNode) => match (messageNode.kind()) {
                case JsonKind.JsObject =>
                    let messageObject = messageNode.asObject()
                    if (let Some(messageNode) <- messageObject.get(StringCacheManager.intern(keyword))) {
                        match (messageNode.kind()) {
                            case JsonKind.JsObject =>
                                let result = HashMap<String, String>()
                                let fields = (messageNode as JsonObject)?.getFields() ?? HashMap<FCMPString, JsonValue>()
                                if (!fields.isEmpty()) {
                                    for ((k, v) in fields) {
                                        result.add(k.value, v.toJsonString())
                                    }
                                }
                                return result
                            case JsonKind.JsString | JsonKind.JsInt | JsonKind.JsFloat | JsonKind.JsBool => return HashMap<String, String>(
                                Array<(String, String)>(1, repeat: (String.empty, messageNode.toJsonString())))
                            case _ => return Option<Map<String, String>>.None
                        }
                    } else {
                        return Option<Map<String, String>>.None
                    }
                case _ => return Option<Map<String, String>>.None
            }
            case None => return Option<Map<String, String>>.None
        }
        return Option.None
    }

    /**
     * Gets the message node for the given key.
     * Returns a JsonNode containing the message, or null if not found.
     */
    protected static func getMessageNode(errorMessageKeyword: String, schemaNode: JsonValue, parentSchema: ?JsonSchema,
        pname: String): ?JsonValue {
        match (schemaNode.kind()) {
            case JsonKind.JsObject =>
                let schemaObject = schemaNode.asObject()
                if (let Some(message) <- schemaObject.get(StringCacheManager.intern(errorMessageKeyword))) {
                    match (message.kind()) {
                        case JsonKind.JsObject =>
                            let messageObject = message.asObject()
                            if (let Some(pname) <- messageObject.get(StringCacheManager.intern(pname))) {
                                return pname
                            }
                        case _ => return Option<JsonValue>.None
                    }
                } else {
                    if (let Some(ps) <- parentSchema) {
                        if (let Some(psn) <- (ps
                            .schemaNode as JsonObject)?
                            .get(StringCacheManager.intern(errorMessageKeyword))) {
                            return psn
                        }
                        return getMessageNode(errorMessageKeyword, ps.schemaNode, ps.getParentSchema(), pname)
                    } else {
                        return Option<JsonValue>.None
                    }
                }
            case _ => return Option<JsonValue>.None
        }
        return Option<JsonValue>.None
    }
}
