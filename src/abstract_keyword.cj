package jsonschemavalidator

public abstract class AbstractKeyword <: Keyword {
    private let value: String
    private var hashCodeCache: ?Int64 = Option.None
    private var toStringValueCache: ?String = Option.None

    public init(value: String) {
        this.value = value
    }

    public func getValue(): String {
        value
    }

    public func hashCode(): Int64 {
        if (let Some(h) <- hashCodeCache) {
            return h
        }
        let hashCode = getValue().hashCode()
        hashCodeCache = hashCode
        hashCode
    }

    public operator func ==(other: Keyword): Bool {
        getValue() == other.getValue()
    }

    public func toString(): String {
        if (let Some(cached) <- toStringValueCache) {
            return cached
        }
        let result = "Keyword(value: ${getValue()})"
        toStringValueCache = result
        result
    }
}
