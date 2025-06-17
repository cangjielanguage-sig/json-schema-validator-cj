package json_schema_validator.exceptions

/**
 * The output format.
 */
public class ValidationMessage <: Hashable & Equatable<ValidationMessage> {
    private let message: String

    public init(message: String) {
        this.message = message
    }

    public func hashCode(): Int64 {
        return this.message.hashCode()
    }

    public operator func ==(another: ValidationMessage): Bool {
        return this.message == another.message
    }
}
