package jsonschemavalidator

public enum JsonType {
    | OBJECT
    | ARRAY
    | STRING
    | NUMBER
    | INTEGER
    | BOOLEAN
    | NULL
    | ANY
    | UNKNOWN
    | UNION

    public func toString(): String {
        return match (this) {
            case OBJECT => "object"
            case ARRAY => "array"
            case STRING => "string"
            case NUMBER => "number"
            case INTEGER => "integer"
            case BOOLEAN => "boolean"
            case NULL => "null"
            case ANY => "any"
            case UNKNOWN => "unknown"
            case UNION => "union"
        }
    }

    public static func fromString(jsonTypeAsString: String): JsonType {
        return match (jsonTypeAsString) {
            case "object" => OBJECT
            case "array" => ARRAY
            case "string" => STRING
            case "number" => NUMBER
            case "integer" => INTEGER
            case "boolean" => BOOLEAN
            case "null" => NULL
            case "any" => ANY
            case "union" => UNION
            case _ => UNKNOWN
        }
    }

    public operator func ==(right: JsonType): Bool {
        this.toString() == right.toString()
    }

    public operator func !=(right: JsonType): Bool {
        this.toString() != right.toString()
    }
}
