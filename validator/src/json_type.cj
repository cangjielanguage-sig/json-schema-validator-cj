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
        match (this) {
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
        match (jsonTypeAsString) {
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

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(right: JsonType): Bool {
        match ((this, right)) {
            case (OBJECT, OBJECT) => true
            case (ARRAY, ARRAY) => true
            case (STRING, STRING) => true
            case (NUMBER, NUMBER) => true
            case (INTEGER, INTEGER) => true
            case (BOOLEAN, BOOLEAN) => true
            case (NULL, NULL) => true
            case (ANY, ANY) => true
            case (UNKNOWN, UNKNOWN) => true
            case (UNION, UNION) => true
            case _ => false
        }
    }

    public operator func !=(right: JsonType): Bool {
        !(this == right)
    }
    // cjlint-ignore -end !G.OPR.01
}
