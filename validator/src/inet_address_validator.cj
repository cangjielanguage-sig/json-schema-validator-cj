package jsonschemavalidator

public class InetAddressValidator {
    public static func getInstance(): InetAddressValidator {
        InetAddressValidator()
    }

    public func isValid(_: String): Bool {
        return true
    }
}
