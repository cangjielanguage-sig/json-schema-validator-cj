package jsonschemavalidator

/**
 * Base implementation of {@link Format}.
 */
public abstract class BaseFormat <: Format {
    private let name: String
    private let errorMessageDescription: String

    public init(name: String, errorMessageDescription: String) {
        this.name = name
        this.errorMessageDescription = errorMessageDescription
    }

    public override func getName(): String {
        return name
    }

    public override func getErrorMessageDescription(): String {
        return errorMessageDescription
    }
}
