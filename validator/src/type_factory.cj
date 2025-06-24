package jsonschemavalidator

/**
 * Type factory.
 */
public class TypeFactory {
    public static func getSchemaNodeType(node: JsonNode): JsonType {
        match {
            case node.isTextual() => match (node.textValue()) {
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
            case node.isArray() => JsonType.UNION
            case _ => JsonType.UNKNOWN
        }
    }

    /**
     * Gets the {@link JsonType} of the value node.
     */
    public static func getValueNodeType(node: ?JsonNode, config: ?SchemaValidatorsConfig): JsonType {
        match (node?.getNodeType() ?? JsonNodeType.MISSING) {
            case JsonNodeType.OBJECT => JsonType.OBJECT
            case JsonNodeType.ARRAY => JsonType.ARRAY
            case JsonNodeType.STRING | JsonNodeType.BINARY => JsonType.STRING
            case JsonNodeType.NUMBER =>
                let isIntegralNumber = node?.isIntegralNumber() ?? false
                if (isIntegralNumber) {
                    JsonType.INTEGER
                } else {
                    if (let Some(conf) <- config) {
                        let canConvertToExactIntegral = node?.canConvertToExactIntegral() ?? false
                        if (conf.isJavaSemantics() || conf.isLosslessNarrowing() && canConvertToExactIntegral) {
                            JsonType.INTEGER
                        } else {
                            JsonType.NUMBER
                        }
                    } else {
                        JsonType.NUMBER
                    }
                }
            case JsonNodeType.BOOLEAN => JsonType.BOOLEAN
            case JsonNodeType.NULL => JsonType.NULL
            case _ => JsonType.UNKNOWN
        }
    }
}
