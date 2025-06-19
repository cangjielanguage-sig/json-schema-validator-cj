package jsonschemavalidator

enum JsonNodeType {
    | ARRAY
    | BINARY
    | BOOLEAN
    | MISSING
    | NULL
    | NUMBER
    | OBJECT
    | POJO
    | STRING
}

/**
 * Simple stub for JsonNode (placeholder for Jackson JsonNode)
 */
public class JsonNode {
    private var value: String = ""

    public init() {
    }

    public init(textValue: String) {
        value = textValue
    }

    public func textValue(): String {
        value
    }

    public func isArray(): Bool {
        false
    }

    /**
        !!! STUB
     */
    func get(fieldName: String): Option<JsonNode> {
        return Option<JsonNode>.None
    }

    /**
        !!! STUB
     */
    func size(): UInt64 {
        return 0
    }

    /**
        !!! STUB
     */
    func isEmpty(): Bool {
        return size() == 0
    }

    /**
        !!! STUB
     */
    func getNodeType(): JsonNodeType {
        return JsonNodeType.NUMBER
    }

    func isValueNode(): Bool {
        match (getNodeType()) {
            case ARRAY | OBJECT | MISSING => return false
            case _ => return true
        }
    }

    func isContainerNode(): Bool {
        match (getNodeType()) {
            case JsonNodeType.OBJECT | JsonNodeType.ARRAY => return true
            case _ => return false
        }
    }

    /**
        !!! STUB
     */
    func isMissingNode(): Bool {
        return false
    }

    /**
        !!! STUB
     */
    func isObject(): Bool {
        return false
    }

    /**
        !!! STUB
     */
    func asText(): String {
        return "STUB asText()"
    }
}
