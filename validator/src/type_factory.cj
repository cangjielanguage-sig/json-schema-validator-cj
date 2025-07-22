package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind

/**
 * Type factory.
 */
public class TypeFactory {
    public static func getSchemaNodeType(node: JsonValue): JsonType {
        match (node.kind()) {
            case JsonKind.JsString => match (node.tryAsString()) {
                case Some("object") => JsonType.OBJECT
                case Some("array") => JsonType.ARRAY
                case Some("string") => JsonType.STRING
                case Some("number") => JsonType.NUMBER
                case Some("integer") => JsonType.INTEGER
                case Some("boolean") => JsonType.BOOLEAN
                case Some("any") => JsonType.ANY
                case Some("null") => JsonType.NULL
                case _ => JsonType.UNKNOWN
            }
            case JsonKind.JsArray => JsonType.UNION
            case _ => JsonType.UNKNOWN
        }
    }

    /**
     * Gets the {@link JsonType} of the value node.
     */
    public static func getValueNodeType(node: JsonValue, config: ?SchemaValidatorsConfig): JsonType {
        match (node.kind()) {
            case JsonKind.JsObject => JsonType.OBJECT
            case JsonKind.JsArray => JsonType.ARRAY
            case JsonKind.JsString => JsonType.STRING
            case JsonKind.JsFloat => JsonType.NUMBER
            case JsonKind.JsInt =>
                let isIntegralNumber = node.tryAsInt()
                if (isIntegralNumber.isSome()) {
                    JsonType.INTEGER
                } else {
                    if (let Some(conf) <- config) {
                        if (conf.isLosslessNarrowing()) {
                            JsonType.INTEGER
                        } else {
                            JsonType.NUMBER
                        }
                    } else {
                        JsonType.NUMBER
                    }
                }
            case JsonKind.JsBool => JsonType.BOOLEAN
            case JsonKind.JsNull => JsonType.NULL
            case _ => JsonType.UNKNOWN
        }
    }
}
