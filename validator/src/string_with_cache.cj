package jsonschemavalidator

/**
 * A String wrapper class that caches the hash code for performance optimization.
 * Implements Equatable and Hashable interfaces.
 */
public class StringWithCache <: Hashable & Equatable<StringWithCache> {
    public let value: String
    private let hashcodeCache: Int64

    public init(value: String) {
        this.value = value
        this.hashcodeCache = value.hashCode()
    }

    public override func hashCode(): Int64 {
        hashcodeCache
    }

    public operator override func ==(other: StringWithCache): Bool {
        if (hashcodeCache != other.hashCode()) {
            return false
        }
        value == other.value
    }
}
