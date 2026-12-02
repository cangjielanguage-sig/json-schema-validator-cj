package jsonschemavalidator

import std.collection.HashMap
import std.collection.concurrent.ConcurrentHashMap
import std.collection.ArrayList
import std.sync.Mutex
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.io.InputStream
import stdxlocal.StringCacheManager
import stdxlocal.FCMPString

// Upper bound on the number of schemas kept in the per-factory cache. The
// cache used to grow without bound, which leaks memory for applications
// validating documents that reference many distinct schema URIs.
const SCHEMA_CACHE_MAX_ENTRIES: Int64 = 1000 //cjlint-ignore !G.VAR.02 // package-level constant shared by JsonSchemaFactory cache

/**
 * @brief Main entry point for creating JSON schemas.
 *
 * This factory provides methods to create JsonSchema instances from various sources
 * such as strings, input streams, and schema locations. It manages schema caching,
 * meta-schema resolution, and validation context creation.
 *
 * @see JsonSchema
 * @see SchemaLocation
 * @see VersionFlag
 */
public class JsonSchemaFactory {
    public static let SCHEMA_WRAPPER: FCMPString = StringCacheManager.intern("$schema")
    private let jsonNodeReader: JsonNodeReader
    private let defaultMetaSchemaIri: String
    private let schemaLoader: SchemaLoader
    private let metaSchemas: ConcurrentHashMap<String, JsonMetaSchema>
    private let schemaCache = ConcurrentHashMap<SchemaLocation, JsonSchema>()
    private let schemaCacheEvictionLock: Mutex = Mutex()
    // Insertion order of schemaCache keys (oldest first), guarded by
    // schemaCacheEvictionLock; drives the FIFO eviction below.
    private let schemaCacheOrder = ArrayList<SchemaLocation>()
    private let schemaLoadersBuilder: SchemaLoadersBuilder
    private let schemaMappersBuilder: SchemaMappersBuilder
    private let enableSchemaCache: Bool
    private let metaSchemaFactory: JsonMetaSchemaFactory

    /**
     * @brief Constructor for JsonSchemaFactory with all configuration options.
     *
     * @param jsonNodeReader the JSON node reader for parsing JSON content
     * @param defaultMetaSchemaIri the default meta-schema IRI to use when no $schema is specified
     * @param schemaLoadersBuilder builder for configuring schema loaders
     * @param schemaMappersBuilder builder for configuring schema mappers
     * @param metaSchemas map of available meta-schemas indexed by IRI
     * @param enableSchemaCache whether to enable caching of loaded schemas
     * @param metaSchemaFactory factory for creating meta-schema instances
     * @throws IllegalArgumentException if required arguments are invalid
     */
    public init(
        jsonNodeReader: JsonNodeReader,
        defaultMetaSchemaIri: String,
        schemaLoadersBuilder: SchemaLoadersBuilder,
        schemaMappersBuilder: SchemaMappersBuilder,
        metaSchemas: ConcurrentHashMap<String, JsonMetaSchema>,
        enableSchemaCache: Bool,
        metaSchemaFactory: JsonMetaSchemaFactory
    ) {
        this.jsonNodeReader = jsonNodeReader
        this.defaultMetaSchemaIri = defaultMetaSchemaIri
        this.metaSchemas = metaSchemas
        this.schemaLoadersBuilder = schemaLoadersBuilder
        this.schemaMappersBuilder = schemaMappersBuilder
        this.enableSchemaCache = enableSchemaCache
        this.metaSchemaFactory = metaSchemaFactory
        this.schemaLoader = DefaultSchemaLoader(schemaLoadersBuilder.build().getLoaders(),
            schemaMappersBuilder.build().getMappers())
        if (defaultMetaSchemaIri.isEmpty()) {
            throw IllegalArgumentException("defaultMetaSchemaIri must not be null or empty")
        }
        if (metaSchemas.isEmpty()) {
            throw IllegalArgumentException("Json Meta Schemas must not be null or empty")
        } else if (metaSchemas.get(normalizeMetaSchemaUri(defaultMetaSchemaIri)).isNone()) {
            throw IllegalArgumentException("Meta Schema for default Meta Schema URI must be provided")
        }
    }

    /**
     * @brief Normalizes the standard JSON schema dialects.
     *
     * This should not normalize any other unrecognized dialects.
     *
     * @param id the $schema identifier
     * @return the normalized uri
     */
    public static func normalizeMetaSchemaUri(id: String): String {
        var found = false
        var resultId = id
        for (flag in FLAGS_ALL_VERSIONS) {
            if (flag.getId() == id) {
                found = true
                break
            }
        }
        if (!found) {
            if (id.contains("://json-schema.org/draft")) {
                // unnormalized $schema
                if (id.contains("/draft-07/")) {
                    resultId = SchemaId.V7
                } else if (id.contains("/draft/2019-09/")) {
                    resultId = SchemaId.V201909
                } else if (id.contains("/draft/2020-12/")) {
                    resultId = SchemaId.V202012
                } else if (id.contains("/draft-04/")) {
                    resultId = SchemaId.V4
                } else if (id.contains("/draft-06/")) {
                    resultId = SchemaId.V6
                }
            }
        }
        return resultId
    }

    /**
     * Creates a json schema from initial input.
     *
     * @param schemaUri the schema location
     * @param schemaNode the schema data node
     * @param config the config to use
     * @return the schema
     */
    protected func newJsonSchema(schemaUri: ?SchemaLocation, schemaNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema {
        let validationContext = createValidationContext(schemaNode, config)
        let jsonSchema = doCreate(validationContext, getSchemaLocation(schemaUri),
            JsonNodePath.root(validationContext.getConfig().getPathType()), schemaNode, Option.None, false)
        preload(jsonSchema, config)
        return jsonSchema
    }

    /**
     * Preloads the json schema if the configuration option is set.
     *
     * @param jsonSchema the schema to preload
     * @param config containing the configuration option
     * @throws Exception propagated from jsonSchema.initializeValidators when preloading is enabled
     */
    private func preload(jsonSchema: JsonSchema, config: SchemaValidatorsConfig): Unit {
        if (config.isPreloadJsonSchemas()) {
            try {
                /*
                 * Attempt to preload and resolve $refs for performance.
                 */
                jsonSchema.initializeValidators()
            } catch (e: Exception) {
                /*
                 * Do nothing here to allow the schema to be cached even if the remote $ref
                 * cannot be resolved at this time. If the developer wants to ensure that all
                 * remote $refs are currently resolvable they need to call initializeValidators
                 * themselves.
                 */
                ()
            }
        }
    }

    /**
     * @brief Creates a JSON schema from validation context and schema node.
     *
     * @param validationContext the validation context
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema
     * @return the created JsonSchema instance
     */
    public func create(validationContext: ValidationContext, schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema): JsonSchema {
        return doCreate(validationContext, schemaLocation, evaluationPath, schemaNode, parentSchema, false)
    }

    /**
     * @brief Internal method to create a JsonSchema instance.
     *
     * @param validationContext the validation context
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema
     * @param suppressSubSchemaRetrieval whether to suppress sub-schema retrieval
     * @return the created JsonSchema instance
     */
    private func doCreate( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        validationContext: ValidationContext, schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema, suppressSubSchemaRetrieval: Bool): JsonSchema {
        return JsonSchema(
            withMetaSchema(validationContext, schemaNode),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            suppressSubSchemaRetrieval
        )
    }

    /**
     * Gets the base IRI from the schema retrieval IRI if present otherwise return
     * one with a null base IRI.
     * <p>
     * Note that the resolving of the $id or id in the schema node will take place
     * in the JsonSchema constructor.
     *
     * @param schemaLocation the schema retrieval uri
     * @return the schema location
     */
    protected func getSchemaLocation(schemaLocation: ?SchemaLocation): SchemaLocation {
        return schemaLocation ?? SchemaLocation.DOCUMENT
    }

    /**
     * @brief Creates a validation context for the given schema node and configuration.
     *
     * @param schemaNode the schema node to create context for
     * @param config the schema validators configuration
     * @return the created ValidationContext instance
     */
    protected func createValidationContext(schemaNode: JsonValue, config: SchemaValidatorsConfig): ValidationContext {
        let jsonMetaSchema = getMetaSchemaOrDefault(schemaNode, config)
        var configResult = config
        if (jsonMetaSchema.getKeywords().contains("discriminator") && !config.isDiscriminatorKeywordEnabled()) {
            configResult = SchemaValidatorsConfig
                .builder(config)
                .nullableKeywordEnabled(true)
                .discriminatorKeywordEnabled(true)
                .build()
        }
        return ValidationContext(jsonMetaSchema, this, configResult)
    }

    /**
     * @brief Gets the meta-schema from the schema node's $schema field.
     *
     * @param schemaNode the schema node to extract meta-schema from
     * @param config the schema validators configuration
     * @return the meta-schema if found, None otherwise
     */
    private func getMetaSchema(schemaNode: JsonValue, config: SchemaValidatorsConfig): ?JsonMetaSchema {
        let iriNode = schemaNode.tryStringField(SCHEMA_WRAPPER)
        if (let Some(iri) <- iriNode) {
            return Some(getMetaSchema(iri, config))
        }
        return Option.None
    }

    /**
     * @brief Gets the meta-schema from the schema node or returns the default meta-schema.
     *
     * @param schemaNode the schema node to extract meta-schema from
     * @param config the schema validators configuration
     * @return the meta-schema (either from node or default)
     * @throws JsonSchemaException if the $schema field has an invalid format
     */
    private func getMetaSchemaOrDefault(schemaNode: JsonValue, config: SchemaValidatorsConfig): JsonMetaSchema {
        let iriNode = schemaNode.tryObjectField(SCHEMA_WRAPPER)
        if (let Some(iri) <- iriNode && !iri.isJsNull() && !iri.isJsString()) {
            throw JsonSchemaException("Unknown MetaSchema: " + iri.toString())
        }
        let iri = match (iriNode) {
            case None => defaultMetaSchemaIri
            case Some(node) =>
                if (node.isJsNull()) {
                    defaultMetaSchemaIri
                } else {
                    if (let Some(iri) <- node.tryAsString()) {
                        iri
                    } else {
                        defaultMetaSchemaIri
                    }
                }
        }
        return getMetaSchema(iri, config)
    }

    /**
     * @brief Gets the meta-schema that is available to the factory.
     *
     * @param iri    the IRI of the meta-schema
     * @param config the schema validators config
     * @return the meta-schema
     */
    public func getMetaSchema(iri: String, config: SchemaValidatorsConfig): JsonMetaSchema {
        let key = normalizeMetaSchemaUri(iri)
        if (let Some(metaSchema) <- metaSchemas.get(key)) {
            metaSchema
        } else {
            let newMetaSchema = loadMetaSchema(key, config)
            metaSchemas.add(key, newMetaSchema)
            newMetaSchema
        }
    }

    /**
     * Loads the meta-schema from the configured meta-schema factory.
     *
     * @param iri    the IRI of the meta-schema
     * @param config the schema validators config
     * @return the meta-schema
     */
    protected func loadMetaSchema(iri: String, config: SchemaValidatorsConfig): JsonMetaSchema {
        return this.metaSchemaFactory.getMetaSchema(iri, this, config)
    }

    /**
     * @brief Reads and parses content from a string into a JsonValue.
     *
     * @param content the string content to parse
     * @param inputFormat the input format (defaults to JSON)
     * @return the parsed JsonValue
     */
    func readTree(content: String, inputFormat!: InputFormat = InputFormat.JSON): JsonValue {
        return this.jsonNodeReader.readTree(content, inputFormat)
    }

    /**
     * @brief Reads and parses content from an input stream into a JsonValue.
     *
     * @param content the input stream to read from
     * @param inputFormat the input format (defaults to JSON)
     * @return the parsed JsonValue
     */
    func readTree(content: InputStream, inputFormat!: InputFormat = InputFormat.JSON): JsonValue {
        return this.jsonNodeReader.readTree(content, inputFormat)
    }

    /**
     * @brief Creates a JSON schema from a string with configuration.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI.
     *
     * @param schema the schema data as a string
     * @param config the config
     * @return the schema
     */
    public func getSchema(schema: String, config: SchemaValidatorsConfig): JsonSchema {
        return getSchema(schema, InputFormat.JSON, config)
    }

    /**
     * @brief Creates a JSON schema from a string with specified format and configuration.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI.
     *
     * @param schema the schema data as a string
     * @param inputFormat input format
     * @param config the config
     * @return the schema
     */
    public func getSchema(schema: String, inputFormat: InputFormat, config: SchemaValidatorsConfig): JsonSchema {
        let schemaNode = readTree(schema, inputFormat: inputFormat)
        return newJsonSchema(Option<SchemaLocation>.None, schemaNode, config)
    }

    /**
     * @brief Creates a JSON schema from a string representation.
     *
     * @warning Using this method is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI. Consider using getSchema(SchemaLocation) instead.
     *
     * @param schema the schema data as a string
     * @return the created JsonSchema instance
     */
    public func getSchema(schema: String): JsonSchema {
        return getSchema(schema, createSchemaValidatorsConfig())
    }

    /**
     * @brief Creates a JSON schema from a string with specified format.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI.
     *
     * @param schema the schema data as a string
     * @param inputFormat input format
     * @return the schema
     */
    public func getSchema(schema: String, inputFormat: InputFormat): JsonSchema {
        return getSchema(schema, inputFormat, createSchemaValidatorsConfig())
    }

    /**
     * @brief Creates a JSON schema from an input stream with configuration.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI.
     *
     * @param schemaStream the input stream with the schema data
     * @param config the config
     * @return the schema
     */
    public func getSchema(schemaStream: InputStream, config: SchemaValidatorsConfig): JsonSchema {
        return getSchema(schemaStream, InputFormat.JSON, config)
    }

    /**
     * @brief Creates a JSON schema from an input stream with specified format and configuration.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI.
     *
     * @param schemaStream the input stream with the schema data
     * @param inputFormat input format
     * @param config the config
     * @return the schema
     */
    public func getSchema(schemaStream: InputStream, inputFormat: InputFormat, config: SchemaValidatorsConfig): JsonSchema {
        let schemaNode = readTree(schemaStream, inputFormat: inputFormat)
        return newJsonSchema(SchemaLocation.DOCUMENT, schemaNode, config)
    }

    /**
     * @brief Creates a JSON schema from an input stream.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI.
     *
     * @param schemaStream the input stream with the schema data
     * @return the schema
     */
    public func getSchema(schemaStream: InputStream): JsonSchema {
        return getSchema(schemaStream, createSchemaValidatorsConfig())
    }

    /**
     * @brief Creates a JSON schema from a schema location with configuration.
     *
     * @param schemaUri the absolute IRI of the schema which can map to the retrieval IRI.
     * @param config the config
     * @return the schema
     */
    public func getSchema(schemaUri: SchemaLocation, config: SchemaValidatorsConfig): JsonSchema {
        let schema = loadSchema(schemaUri, config)
        preload(schema, config)
        return schema
    }

    /**
     * Loads the schema.
     *
     * @param schemaUri the absolute IRI of the schema which can map to the retrieval IRI.
     * @param config the config
     * @return the schema
     */
    protected func loadSchema(schemaUri: SchemaLocation, config: SchemaValidatorsConfig): JsonSchema {
        if (enableSchemaCache) {
            // ConcurrentHashMap addIfAbsent does not allow calls that result in a
            // recursive update to the map.
            // The getMapperSchema potentially recurses to call back to getSchema again
            return if (let Some(cachedUriSchema) <- schemaCache.get(schemaUri)) {
                cachedUriSchema.withConfig(config)
            } else {
                evictSchemaCacheIfFull()
                let mappedSchema = getMappedSchema(schemaUri, config)
                schemaCache.add(schemaUri, mappedSchema)
                trackSchemaCacheInsertion(schemaUri)
                mappedSchema.withConfig(config)
            }
        }
        return getMappedSchema(schemaUri, config)
    }

    // Bounds the schema cache size by evicting the oldest entries (FIFO) once
    // the cap is reached. Evicted schemas are simply re-fetched on the next
    // reference. (The previous "drop everything" sweep periodically
    // invalidated the whole cache as soon as the cap was reached.)
    protected func evictSchemaCacheIfFull(): Unit {
        if (schemaCache.size < SCHEMA_CACHE_MAX_ENTRIES) {
            return
        }
        synchronized(schemaCacheEvictionLock) {
            while (schemaCache.size >= SCHEMA_CACHE_MAX_ENTRIES && !schemaCacheOrder.isEmpty()) {
                let oldest = schemaCacheOrder.remove(at: 0)
                schemaCache.remove(oldest)
            }
            if (schemaCache.size >= SCHEMA_CACHE_MAX_ENTRIES) {
                // Order bookkeeping drift (e.g. recursive inserts racing with
                // eviction): fall back to a full sweep to restore the bound.
                let keys = ArrayList<SchemaLocation>()
                for ((key, _) in schemaCache) {
                    keys.add(key)
                }
                for (key in keys) {
                    schemaCache.remove(key)
                }
                schemaCacheOrder.clear()
            }
        }
    }

    // Records the insertion order of a freshly cached schema for FIFO
    // eviction. Called after every cache insert; re-inserting an existing
    // key keeps its original position.
    protected func trackSchemaCacheInsertion(schemaUri: SchemaLocation): Unit {
        synchronized(schemaCacheEvictionLock) {
            if (!schemaCacheOrder.contains(schemaUri)) {
                schemaCacheOrder.add(schemaUri)
            }
        }
    }

    /**
     * Creates a schema validators config.
     *
     * @return the schema validators config
     */
    protected func createSchemaValidatorsConfig(): SchemaValidatorsConfig {
        // Remain as constructor until constructor is removed
        return SchemaValidatorsConfig.builder().build()
    }

    /**
     * @brief Gets the mapped schema from the given schema URI.
     *
     * This method loads the schema from the specified URI, handles schema fragments,
     * and creates the appropriate JsonSchema instance.
     *
     * @param schemaUri the schema location URI
     * @param config the schema validators configuration
     * @return the mapped JsonSchema instance
     * @throws JsonSchemaException if the schema cannot be loaded or parsed
     */
    protected func getMappedSchema(schemaUri: SchemaLocation, config: SchemaValidatorsConfig): JsonSchema {
        try {
            if (let Some(inputStream) <- schemaLoader.loadSchema(schemaUri.getAbsoluteIri())) {
                let schemaNode = readTree(inputStream())
                // cjlint-ignore -start !G.VAR.02
                let jsonMetaSchema = getMetaSchemaOrDefault(schemaNode, config)
                // cjlint-ignore -end !G.VAR.02

                let evaluationPath = JsonNodePath.root(config.getPathType())
                if (schemaUri.getJsonPointer().isRoot()) {
                    // Schema without fragment
                    let validationContext = ValidationContext(jsonMetaSchema, this, config)
                    return doCreate(validationContext, schemaUri, evaluationPath, schemaNode, Option.None, true /* retrieved via id, resolving will not change anything */ )
                } else {
                    // Schema with fragment pointing to sub schema
                    let validationContext = createValidationContext(schemaNode, config)
                    let documentLocation = SchemaLocation.of(schemaUri.getAbsoluteIri().toString())
                    let document = doCreate(validationContext, documentLocation, evaluationPath, schemaNode, Option.None,
                        false)
                    return document.getRefSchema(schemaUri.getJsonPointer())
                }
            } else {
                throw Exception("Cannot load schema at ${schemaUri.toString()}")
            }
        // cjlint-ignore -start !G.VAR.02
        } catch (e: Exception) {
            // cjlint-ignore -end !G.VAR.02
            throw JsonSchemaException(
                "Failed to load json schema from ${schemaUri.getAbsoluteIri().toString()} ${e.message}")
        }
    }

    /**
     * @brief Creates a JSON schema from a schema location.
     *
     * @param schemaUri the absolute IRI of the schema which can map to the retrieval IRI.
     * @return the schema
     */
    public func getSchema(schemaUri: SchemaLocation): JsonSchema {
        return getSchema(schemaUri, createSchemaValidatorsConfig())
    }

    /**
     * @brief Creates a JSON schema from a schema location and JSON node with configuration.
     *
     * @param schemaUri the absolute IRI of the schema which can map to the retrieval IRI.
     * @param jsonNode the node
     * @param config the config
     * @return the schema
     */
    public func getSchema(schemaUri: SchemaLocation, jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema {
        return newJsonSchema(schemaUri, jsonNode, config)
    }

    /**
     * @brief Creates a JSON schema from a schema location and JSON node.
     *
     * @param schemaUri the absolute IRI of the schema which can map to the retrieval IRI.
     * @param jsonNode the node
     * @return the schema
     */
    public func getSchema(schemaUri: SchemaLocation, jsonNode: JsonValue): JsonSchema {
        return newJsonSchema(schemaUri, jsonNode, createSchemaValidatorsConfig())
    }

    /**
     * @brief Creates a JSON schema from a JsonValue node with configuration.
     *
     * @warning Using this is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI. Consider using getSchema(SchemaLocation, JsonValue, SchemaValidatorsConfig) instead.
     *
     * @param jsonNode the node
     * @param config   the config
     * @return the schema
     */
    public func getSchema(jsonNode: JsonValue, config: SchemaValidatorsConfig): JsonSchema {
        return newJsonSchema(SchemaLocation.DOCUMENT, jsonNode, config)
    }

    /**
     * Creates a JSON schema from a JsonValue node.
     *
     * @warning Using this method is not recommended as there is potentially no base IRI for
     * resolving references to the absolute IRI. Consider using getSchema(SchemaLocation, JsonValue) instead.
     *
     * @param jsonNode the JSON node containing the schema
     * @return the created JsonSchema instance
     */
    public func getSchema(jsonNode: JsonValue): JsonSchema {
        return newJsonSchema(SchemaLocation.DOCUMENT, jsonNode, createSchemaValidatorsConfig())
    }

    /**
     * @brief Gets the schema loader associated with this factory.
     *
     * @return the schema loader
     */
    public func getSchemaLoader(): SchemaLoader {
        return schemaLoader
    }

    /**
     * @brief Creates a factory instance with a default schema dialect.
     *
     * The schema dialect will only be used if the input does not specify a $schema.
     *
     * @param versionFlag the default schema version flag
     * @return the configured JsonSchemaFactory instance
     */
    public static func getInstance(versionFlag: VersionFlag): JsonSchemaFactory {
        return getInstance(versionFlag, Option<(JsonSchemaFactoryBuilder) -> Unit>.None)
    }

    /**
     * @brief Creates a factory instance with a default schema dialect and custom builder configuration.
     *
     * The schema dialect will only be used if the input does not specify a $schema.
     *
     * @param versionFlag the default schema version flag
     * @param builderCustomizer optional function to customize the factory builder
     * @return the configured JsonSchemaFactory instance
     * @throws IllegalArgumentException if the version flag is unsupported
     */
    public static func getInstance(versionFlag: VersionFlag, builderCustomizer: ?(JsonSchemaFactoryBuilder) -> Unit): JsonSchemaFactory {
        if (let Some(jsonSchemaVersion) <- checkVersion(versionFlag)) {
            let metaSchema = jsonSchemaVersion.getInstance()
            let builder = builder().defaultMetaSchemaIri(metaSchema.getIri()).metaSchema(metaSchema)
            if (let Some(customizer) <- builderCustomizer) {
                customizer(builder)
            }
            return builder.build()
        } else {
            throw IllegalArgumentException("Unsupported version flag: ${versionFlag.toString()}")
        }
    }

    /**
     * @brief Gets the json schema version to get the meta schema.
     * <p>
     * This throws an {@link IllegalArgumentException} for an unsupported value.
     *
     * @param versionFlag the schema dialect
     * @return the version
     */
    public static func checkVersion(versionFlag: ?VersionFlag): ?JsonSchemaVersion {
        return match (versionFlag) {
            case Some(VersionFlag.V202012) => Some(Version202012())
            case Some(VersionFlag.V201909) => Some(Version201909())
            case Some(VersionFlag.V7) => Some(Version7())
            case Some(VersionFlag.V6) => Some(Version6())
            case Some(VersionFlag.V4) => Some(Version4())
            case None => Option.None
        }
    }

    /**
     * @brief Builder from an existing {@link JsonSchemaFactory}.
     * <p>
     * <code>
     * JsonSchemaFactory.builder(JsonSchemaFactory.getInstance(SpecVersion.VersionFlag.V201909));
     * </code>
     *
     * @param blueprint the existing factory
     * @return the builder
     */
    public static func builder(blueprint: JsonSchemaFactory): JsonSchemaFactoryBuilder {
        let builder = builder()
            .metaSchemas(HashMap(blueprint.metaSchemas).values())
            .defaultMetaSchemaIri(blueprint.defaultMetaSchemaIri)
            .jsonNodeReader(blueprint.jsonNodeReader)
            .schemaLoaders(SchemaLoaders.builder().withBuilder(blueprint.schemaLoadersBuilder))
            .schemaMappers(SchemaMappers.builder().withBuilder(blueprint.schemaMappersBuilder))
        return builder
    }

    /**
     * @brief Creates a new JsonSchemaFactoryBuilder instance.
     *
     * @return a new JsonSchemaFactoryBuilder
     */
    public static func builder(): JsonSchemaFactoryBuilder {
        return JsonSchemaFactoryBuilder()
    }

    /**
     * Determines the validation context to use for the schema given the parent
     * validation context.
     * <p>
     * This is typically the same validation context unless the schema has a
     * different $schema from the parent.
     * <p>
     * If the schema does not define a $schema, the parent should be used.
     *
     * @param validationContext the parent validation context
     * @param schemaNode        the schema node
     * @return the validation context to use
     */
    private func withMetaSchema(validationContext: ValidationContext, schemaNode: JsonValue): ValidationContext {
        let maybeMetaSchems = getMetaSchema(schemaNode, validationContext.getConfig())
        if (let Some(metaSchema) <- maybeMetaSchems) {
            if (metaSchema.getIri() != validationContext.getMetaSchema().getIri()) {
                var config = validationContext.getConfig()
                if (metaSchema.getKeywords().contains("discriminator") && !config.isDiscriminatorKeywordEnabled()) {
                    config = SchemaValidatorsConfig
                        .builder(config)
                        .nullableKeywordEnabled(true)
                        .discriminatorKeywordEnabled(true)
                        .build()
                }
                return ValidationContext(
                    metaSchema,
                    validationContext.getJsonSchemaFactory(),
                    config,
                    validationContext.getSchemaReferences(),
                    validationContext.getSchemaResources(),
                    validationContext.getDynamicAnchors()
                )
            }
        }
        return validationContext
    }
}

/**
 * @brief Builder class for creating JsonSchemaFactory instances.
 *
 * This class provides a fluent API for configuring and building JsonSchemaFactory instances
 * with custom settings such as meta-schemas, loaders, mappers, and caching options.
 */
public class JsonSchemaFactoryBuilder {
    private var _jsonNodeReader: JsonNodeReader = DefaultJsonNodeReader.INSTANCE
    private var _defaultMetaSchemaIri: String = String.empty
    private let _metaSchemas: ConcurrentHashMap<String, JsonMetaSchema> = ConcurrentHashMap<String, JsonMetaSchema>()
    private var _schemaLoadersBuilder: SchemaLoadersBuilder = SchemaLoaders.builder()
    private var _schemaMappersBuilder: SchemaMappersBuilder = SchemaMappers.builder()
    private var _enableSchemaCache: Bool = true
    private var _metaSchemaFactory: JsonMetaSchemaFactory = DefaultJsonMetaSchemaFactory()

    /**
     * @brief Default constructor that initializes the builder with default settings.
     */
    public init() {
        // Default constructor
    }

    /**
     * @brief Sets the json node reader to read the data.
     *
     * If set this takes precedence over the configured json mapper and yaml mapper.
     * A location aware object reader can be created using JsonNodeReader.builder().locationAware().build().
     *
     * @param jsonNodeReader the object reader
     * @return the builder
     */
    public func jsonNodeReader(jsonNodeReader: JsonNodeReader): JsonSchemaFactoryBuilder {
        this._jsonNodeReader = jsonNodeReader
        return this
    }

    /**
     * @brief Sets the default meta schema IRI.
     *
     * @param defaultMetaSchemaIri the default meta schema IRI
     * @return the builder
     */
    public func defaultMetaSchemaIri(defaultMetaSchemaIri: String): JsonSchemaFactoryBuilder {
        this._defaultMetaSchemaIri = defaultMetaSchemaIri
        return this
    }

    /**
     * @brief Sets the meta schema factory.
     *
     * @param jsonMetaSchemaFactory the meta schema factory
     * @return the builder
     */
    public func metaSchemaFactory(jsonMetaSchemaFactory: JsonMetaSchemaFactory): JsonSchemaFactoryBuilder {
        this._metaSchemaFactory = jsonMetaSchemaFactory
        return this
    }

    /**
     * @brief Adds a meta schema.
     *
     * @param jsonMetaSchema the meta schema
     * @return the builder
     */
    public func metaSchema(jsonMetaSchema: JsonMetaSchema): JsonSchemaFactoryBuilder {
        this._metaSchemas.add(JsonSchemaFactory.normalizeMetaSchemaUri(jsonMetaSchema.getIri()), jsonMetaSchema)
        return this
    }

    /**
     * @brief Adds multiple meta schemas.
     *
     * @param jsonMetaSchemas the meta schemas
     * @return the builder
     */
    public func metaSchemas(jsonMetaSchemas: Collection<JsonMetaSchema>): JsonSchemaFactoryBuilder {
        for (jsonMetaSchema in jsonMetaSchemas) {
            metaSchema(jsonMetaSchema)
        }
        return this
    }

    /**
     * @brief Enables or disables schema caching.
     *
     * @param enableSchemaCache whether to enable schema caching
     * @return the builder
     */
    public func enableSchemaCache(enableSchemaCache: Bool): JsonSchemaFactoryBuilder {
        this._enableSchemaCache = enableSchemaCache
        return this
    }

    /**
     * @brief Sets the schema loaders builder.
     *
     * @param builder the schema loaders builder
     * @return the builder
     */
    public func schemaLoaders(builder: SchemaLoadersBuilder): JsonSchemaFactoryBuilder {
        this._schemaLoadersBuilder = builder
        return this
    }

    /**
     * @brief Sets the schema mappers builder.
     *
     * @param builder the schema mappers builder
     * @return the builder
     */
    public func schemaMappers(builder: SchemaMappersBuilder): JsonSchemaFactoryBuilder {
        this._schemaMappersBuilder = builder
        return this
    }

    /**
     * @brief Builds a JsonSchemaFactory.
     *
     * @return the JsonSchemaFactory
     */
    public func build(): JsonSchemaFactory {
        return JsonSchemaFactory(
            _jsonNodeReader,
            _defaultMetaSchemaIri,
            _schemaLoadersBuilder,
            _schemaMappersBuilder,
            _metaSchemas,
            _enableSchemaCache,
            _metaSchemaFactory
        )
    }
}
