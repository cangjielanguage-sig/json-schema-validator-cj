package jsonschemavalidator.output

/**
 * The Flag output results.
 */
public class OutputFlag <: ToString & Hashable & Equatable<OutputFlag> {
    private let valid: Bool

    public init(valid: Bool) {
        this.valid = valid
    }

    public func isValid(): Bool {
        valid
    }

    public override func hashCode(): Int64 {
        valid.hashCode()
    }

    public override operator func ==(obj: OutputFlag): Bool {
        valid == obj.valid
    }

    public override func toString(): String {
        "OutputFlag [valid=${this.valid}]"
    }
}
