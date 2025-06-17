package json_schema_validator.exceptions


/**
 * Thrown when an invalid schema is used.
 */
public abstract class InvalidSchemaException <: JsonSchemaException {
    public init(message: ValidationMessage) {
        super(message)
    }
}
