package jsonschemavalidator

public class DefaultMessageSource {
    private static let instance = ResourceBundleMessageSource()

    public static func getInstance(): MessageSource {
        instance
    }
}
