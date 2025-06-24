package jsonschemavalidator

public open class EmailValidator {
    public static func getInstance(allowLocal: Bool, allowTld: Bool): EmailValidator {
        return EmailValidator(allowLocal, allowTld)
    }

    protected init(_: Bool, _: Bool) {
    }

    public func isValid(_: ?String): Bool {
        false
    }

    public open func isValidDomain(_: String): Bool {
        false
    }
}
