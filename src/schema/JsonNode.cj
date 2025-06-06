package jsonschemavalidator.schema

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

public class JsonNode {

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
    func isArray(): Bool {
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

    /**
        !!! STUB
    */
    func textValue(): String {
        return "STUB textValue()"
    }
}