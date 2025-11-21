package jsonschemavalidator

public abstract class AbstractKeyword <: Keyword {
    private let value: String

    public init(value: String) {
        this.value = value
    }

    public func getValue(): String {
        value
    }

    public func hashCode(): Int64 {
        getValue().hashCode()
    }

    public operator func ==(other: Keyword): Bool {
        getValue() == other.getValue()
    }

    public func toString(): String {
        "Keyword(value: " + getValue() + ")"
    }
}
