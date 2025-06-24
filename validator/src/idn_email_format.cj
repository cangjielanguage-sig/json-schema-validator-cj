package jsonschemavalidator

/**
 * Format for idn-email.
 */
public class IdnEmailFormat <: Format {
    private let emailValidator: EmailValidator

    public init() {
        this(IPv6AwareEmailValidator(true, true))
    }

    public init(emailValidator: EmailValidator) {
        this.emailValidator = emailValidator
    }

    public func matches(_: ExecutionContext, value: ?String): Bool {
        if (let Some(v) <- value) {
            return this.emailValidator.isValid(v)
        }
        return false
    }

    public func getName(): String {
        return "idn-email"
    }

    public func getMessageKey(): String {
        return "format.idn-email"
    }
}
