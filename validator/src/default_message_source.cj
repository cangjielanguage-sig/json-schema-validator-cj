package jsonschemavalidator

public class DefaultMessageSource {
    private static let INSTANCE = ResourceBundleMessageSource()

    public static func getInstance(): MessageSource {
        INSTANCE
    }
}
