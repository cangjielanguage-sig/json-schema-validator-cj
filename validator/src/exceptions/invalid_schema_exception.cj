package jsonschemavalidator.exceptions


/**
 * Thrown when an invalid schema is used.
 */
public abstract class InvalidSchemaException <: JsonSchemaException {
    public init(message: ValidationMessage) {
        super(message)
    }
}
