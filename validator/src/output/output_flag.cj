package jsonschemavalidator.output

/**
 * The Flag output results.
 */
public class OutputFlag <: ToString & Hashable & Equatable<OutputFlag> {
    private let valid: Bool
    private var hashCodeCache: ?Int64 = Option.None
    private var toStringValueCache: ?String = Option.None

    public init(valid: Bool) {
        this.valid = valid
    }

    public func isValid(): Bool {
        valid
    }

    public override func hashCode(): Int64 {
        if (let Some(h) <- hashCodeCache) {
            return h
        }
        let hashCode = valid.hashCode()
        hashCodeCache = hashCode
        hashCode
    }

    public operator override func ==(obj: OutputFlag): Bool {
        valid == obj.valid
    }

    public override func toString(): String {
        if (let Some(cached) <- toStringValueCache) {
            return cached
        }
        let result = "OutputFlag [valid=${this.valid}]"
        toStringValueCache = result
        result
    }
}
