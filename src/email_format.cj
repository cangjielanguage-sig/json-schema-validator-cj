package jsonschemavalidator

/**
 * Format for email.
 */
public class EmailFormat <: Format {
    private let emailValidator: EmailValidator

    public init() {
        this.emailValidator = IPv6AwareEmailValidator(true, true)
    }

    public init(emailValidator: EmailValidator) {
        this.emailValidator = emailValidator
    }

    public override func matches(_: ExecutionContext, value: ?String): Bool {
        return emailValidator.isValid(value)
    }

    public override func getName(): String {
        return "email"
    }

    public override func getMessageKey(): String {
        return "format.email"
    }
}
