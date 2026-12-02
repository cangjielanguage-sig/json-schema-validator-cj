package jsonschemavalidator

/**
 * Thrown when an invalid schema is used.
 */
public open class InvalidSchemaException <: JsonSchemaException {
    public init(message: ValidationMessage) {
        super(message)
    }
}
