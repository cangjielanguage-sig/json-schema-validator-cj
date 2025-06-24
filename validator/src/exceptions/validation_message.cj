package jsonschemavalidator.exceptions

/**
 * The output format.
 */
public class ValidationMessage <: Hashable & Equatable<ValidationMessage> {
    private let message: String

    public init(message: String) {
        this.message = message
    }

    public func getMessage(): String {
        "STUB"
    }

    public func hashCode(): Int64 {
        message.hashCode()
    }

    public operator func ==(other: ValidationMessage): Bool {
        this == other
    }
}
