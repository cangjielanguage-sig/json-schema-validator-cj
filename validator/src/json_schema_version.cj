package jsonschemavalidator


/**
 * Json schema version.
 */
public interface JsonSchemaVersion {
    
    /**
     * Gets the meta-schema.
     * 
     * @return the instance
     */
    func getInstance(): JsonMetaSchema
}