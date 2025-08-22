package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap
import stdx.encoding.json.JsonValue

public class ValidationContext {
    private let metaSchema: JsonMetaSchema
    private let jsonSchemaFactory: JsonSchemaFactory
    private let config: SchemaValidatorsConfig
    private let schemaReferences: ConcurrentHashMap<String, JsonSchema>
    private let schemaResources: ConcurrentHashMap<String, JsonSchema>
    private let dynamicAnchors: ConcurrentHashMap<String, JsonSchema>

    public init(metaSchema: JsonMetaSchema, jsonSchemaFactory: JsonSchemaFactory, config: ?SchemaValidatorsConfig) {
        this(
            metaSchema,
            jsonSchemaFactory,
            config,
            ConcurrentHashMap<String, JsonSchema>(),
            ConcurrentHashMap<String, JsonSchema>(),
            ConcurrentHashMap<String, JsonSchema>()
        )
    }

    /**
     * @throws IllegalArgumentException if metaSchema or jsonSchemaFactory is null
     * @throws IllegalArgumentException if config is null
     */
    public init(
        metaSchema: ?JsonMetaSchema,
        jsonSchemaFactory: ?JsonSchemaFactory,
        config: ?SchemaValidatorsConfig,
        schemaReferences: ConcurrentHashMap<String, JsonSchema>,
        schemaResources: ConcurrentHashMap<String, JsonSchema>,
        dynamicAnchors: ConcurrentHashMap<String, JsonSchema>
    ) {
        this.metaSchema = metaSchema.getOrDefault(
            {
                => throw IllegalArgumentException("JsonMetaSchema must not be null")
            })
        this.jsonSchemaFactory = jsonSchemaFactory.getOrDefault(
            {
                => throw IllegalArgumentException("JsonSchemaFactory must not be null")
            })
        this.config = config ?? SchemaValidatorsConfigBuilder().build()
        this.schemaReferences = schemaReferences
        this.schemaResources = schemaResources
        this.dynamicAnchors = dynamicAnchors
    }

    public func newSchema(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema): JsonSchema {
        return getJsonSchemaFactory().create(this, schemaLocation, evaluationPath, schemaNode, parentSchema)
    }

    public func newValidator(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        keyword: String,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema
    ): ?JsonValidator {
        metaSchema.newValidator(this, schemaLocation, evaluationPath, keyword, schemaNode, parentSchema)
    }

    public func resolveSchemaId(schemaNode: JsonValue): ?String {
        metaSchema.readId(schemaNode)
    }

    public func getJsonSchemaFactory(): JsonSchemaFactory {
        jsonSchemaFactory
    }

    public func getConfig(): SchemaValidatorsConfig {
        config
    }

    /**
     * Gets the schema references identified by the ref uri.
     *
     * @return the schema references
     */
    public func getSchemaReferences(): ConcurrentHashMap<String, JsonSchema> {
        schemaReferences
    }

    /**
     * Gets the schema resources identified by id.
     *
     * @return the schema resources
     */
    public func getSchemaResources(): ConcurrentHashMap<String, JsonSchema> {
        schemaResources
    }

    /**
     * Gets the dynamic anchors.
     *
     * @return the dynamic anchors
     */
    public func getDynamicAnchors(): ConcurrentHashMap<String, JsonSchema> {
        dynamicAnchors
    }

    public func getMetaSchema(): JsonMetaSchema {
        metaSchema
    }

    public func activeDialect(): Option<VersionFlag> {
        metaSchema.getSpecification()
    }
}
