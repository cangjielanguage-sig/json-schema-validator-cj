package jsonschemavalidator.schema


/**
 * Json schema version.
 */
interface JsonSchemaVersion {
    
    /**
     * Gets the meta-schema.
     * 
     * @return the instance
     */
    func getInstance(): JsonMetaSchema
}