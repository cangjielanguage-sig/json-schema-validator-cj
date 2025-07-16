package jsonschemavalidator

/**
 * Utility methods for JsonSchemaRef.
 */
public class JsonSchemaRefs {

    /**
     * Gets the ref.
     *
     * @param schema the schema
     * @return the ref
     */
    public static func from(schema: JsonSchema): ?JsonSchemaRef {
        for (validator in schema.getValidators()) {
            if (validator is ReferenceValidator) {
                return (validator as ReferenceValidator)?.getSchemaRef()
            }
        }
        return None
    }
}
