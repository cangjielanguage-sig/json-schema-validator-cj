package jsonschemavalidator

import std.collection.Map
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonObject
import stdx.StringCacheManager
import stdx.FCMPString

/**
 * Default implementation of JsonMetaSchemaFactory that supports both well-known dialects
 * and custom meta-schemas.
 */
public class DefaultJsonMetaSchemaFactory <: JsonMetaSchemaFactory {

    public static let VOCABULARY_WRAPPER = StringCacheManager.intern("$vocabulary")
    public init() {
        // Default constructor
    }

    /**
     * Gets the meta-schema given the IRI.
     * First checks if it's a well-known dialect, then falls back to loading a custom meta-schema.
     *
     * @param iri the meta-schema IRI
     * @param schemaFactory the schema factory
     * @param config the config
     * @return the meta-schema
     */
    public override func getMetaSchema(iri: String, schemaFactory: JsonSchemaFactory, config: SchemaValidatorsConfig): JsonMetaSchema {
        // Is it a well-known dialect?
        if (let Some(versionFlag) <- SpecVersionDetector.detectOptionalVersion(iri)) {
            if (let Some(version) <- JsonSchemaFactory.checkVersion(versionFlag)) {
                return version.getInstance()
            }
        }

        // Custom meta schema
        return loadMetaSchema(iri, schemaFactory, config)
    }

    /**
     * Loads a custom meta-schema by IRI.
     *
     * @param iri the meta-schema IRI
     * @param schemaFactory the schema factory
     * @param config the config
     * @return the loaded meta-schema
     * @throws InvalidSchemaException if loading fails
     */
    protected func loadMetaSchema(iri: String, schemaFactory: JsonSchemaFactory, config: SchemaValidatorsConfig): JsonMetaSchema {
        try {
            let result = loadMetaSchemaBuilder(iri, schemaFactory, config).build()
            return result
        } catch (e: Exception) {
            if (e is InvalidSchemaException) {
                throw e
            } else {
                let validationMessage = ValidationMessageBuilder()
                    .setMessage("Failed to load meta-schema '{0}'")
                    .setArguments([iri])
                    .build()
                throw InvalidSchemaException(validationMessage)
            }
        }
    }

    /**
     * Loads a meta-schema builder by IRI.
     *
     * @param iri the meta-schema IRI
     * @param schemaFactory the schema factory
     * @param config the config
     * @return the meta-schema builder
     */
    protected func loadMetaSchemaBuilder(iri: String, schemaFactory: JsonSchemaFactory, config: SchemaValidatorsConfig): JsonMetaSchemaBuilder {
        let schema = schemaFactory.getSchema(SchemaLocation.of(iri), config)
        let builder = JsonMetaSchema.builder(iri, schema.getValidationContext().getMetaSchema())

        if (let Some(specification) <- schema.getValidationContext().getMetaSchema().getSpecification()) {
            if (specification.getVersionFlagValue() >= VersionFlag.V201909.getVersionFlagValue()) {
                // Process vocabularies
                if (let Some(vocabulary) <- schema.getSchemaNode().tryObjectField(VOCABULARY_WRAPPER)) {
                    let vocab = HashMap<FCMPString, Bool>()
                    // TODO: Use FCMPString
                    vocabulary.tryObjectFields {
                        key, value => vocab.add(key, value.tryAsBool() ?? false)
                    }
                    builder.vocabularies {vocab: Map<FCMPString, Bool> => vocab.clear()}
                    builder.vocabularies(vocab)
                }
            }
        }
        return builder
    }
}
