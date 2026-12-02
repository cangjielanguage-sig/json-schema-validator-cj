package jsonschemavalidator

/**
 * Interface for validators that reference other schemas.
 * Provides a common method to access the referenced schema.
 */
public interface ReferenceValidator {
    /**
     * Gets the referenced schema.
     *
     * @return the referenced schema
     */
    func getSchemaRef(): JsonSchemaRef
}
