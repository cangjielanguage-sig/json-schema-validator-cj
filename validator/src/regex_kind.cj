package jsonschemavalidator
/**
 * Identifies the regular expression engine to use for this test-case.
 */
public enum RegexKind {
    | UNSPECIFIED
    | JONI
    | JDK

    public func toString(): String {
        match (this) {
            case UNSPECIFIED => "unspecified"
            case JONI => "ecma-262"
            case JDK => "jdk"
        }
    }

    public static func fromString(value: String): RegexKind {
        match (value) {
            case "unspecified" => UNSPECIFIED
            case "ecma-262" => JONI
            case "jdk" => JDK
            case _ => UNSPECIFIED
        }
    }
}
