package jsonschemavalidator

/**
 * Interface for creating and retrieving JSON meta-schemas.
 * Provides methods to get meta-schemas by IRI with configuration.
 */
public interface JsonMetaSchemaFactory {
    /**
     * Gets the meta-schema given the IRI.
     *
     * @param iri the meta-schema IRI
     * @param schemaFactory the schema factory
     * @param config the config
     * @return the meta-schema
     */
    func getMetaSchema(iri: String, schemaFactory: JsonSchemaFactory, config: SchemaValidatorsConfig): JsonMetaSchema
}
