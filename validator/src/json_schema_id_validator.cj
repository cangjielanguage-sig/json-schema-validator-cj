package jsonschemavalidator

/**
 * Interface for validating JSON Schema IDs.
 * This interface provides methods for validating and handling schema identifiers
 * in JSON Schema documents.
 */
public interface JsonSchemaIdValidator {
    /**
     * Validates the schema ID.
     *
     * @param id the ID to validate
     * @param rootSchema whether this is a root schema
     * @param schemaLocation the schema location
     * @param resolvedSchemaLocation the resolved schema location
     * @param validationContext the validation context
     * @return true if the ID is valid, false otherwise
     */
    func validate(id: String, rootSchema: Bool, schemaLocation: SchemaLocation, resolvedSchemaLocation: SchemaLocation,
        validationContext: ValidationContext): Bool
}
