package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind

/**
 * Type factory.
 */
public class TypeFactory {
    public static func getSchemaNodeType(node: JsonValue): JsonType {
        match (node.kind()) {
            case JsonKind.JsString => match (node.asString().getValue()) {
                case "object" => JsonType.OBJECT
                case "array" => JsonType.ARRAY
                case "string" => JsonType.STRING
                case "number" => JsonType.NUMBER
                case "integer" => JsonType.INTEGER
                case "boolean" => JsonType.BOOLEAN
                case "any" => JsonType.ANY
                case "null" => JsonType.NULL
                case _ => JsonType.UNKNOWN
            }
            case JsonKind.JsArray => JsonType.UNION
            case _ => JsonType.UNKNOWN
        }
    }

    /**
     * Gets the {@link JsonType} of the value node.
     */
    public static func getValueNodeType(node: JsonValue): JsonType {
        match (node.kind()) {
            case JsonKind.JsString => JsonType.STRING
            case JsonKind.JsBool => JsonType.BOOLEAN
            case JsonKind.JsObject => JsonType.OBJECT
            case JsonKind.JsArray => JsonType.ARRAY
            case JsonKind.JsFloat => JsonType.NUMBER
            case JsonKind.JsInt => JsonType.INTEGER
            case JsonKind.JsNull => JsonType.NULL
        }
    }
}
