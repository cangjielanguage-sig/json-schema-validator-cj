package jsonschemavalidator.exceptions

/**
 * Thrown when an invalid schema ref is used.
 */
public class InvalidSchemaRefException <: InvalidSchemaException {
    public init(message: ValidationMessage) {
        super(message)
    }
}
