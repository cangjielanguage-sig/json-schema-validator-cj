package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList

/**
 * DefaultSchemaLoader implements SchemaLoader with support for multiple schema loaders and mappers.
 * It applies schema mappers to transform URIs before attempting to load schemas from various sources.
 */
public class DefaultSchemaLoader <: SchemaLoader {
    private static let DEFAULT: List<SchemaLoader>
    private static let META_SCHEMA_MAPPER: MetaSchemaMapper = MetaSchemaMapper()

    static init() {
        let result = ArrayList<SchemaLoader>()
        result.add(UriSchemaLoader())
        DEFAULT = result
    }

    private let schemaLoaders: List<SchemaLoader>
    private let schemaMappers: List<SchemaMapper>

    public init(schemaLoaders: List<SchemaLoader>, schemaMappers: List<SchemaMapper>) {
        this.schemaLoaders = schemaLoaders
        this.schemaMappers = schemaMappers
    }

    /**
     * Load a schema by applying mappers and trying multiple loaders.
     * First applies custom schema mappers, then the meta-schema mapper,
     * then tries each schema loader in order, and finally falls back to default loaders.
     */
    public override func loadSchema(absoluteIri: AbsoluteIri): ?InputStreamSource {
        var mappedResult = absoluteIri

        // Apply custom schema mappers
        if (!this.schemaMappers.isEmpty()) {
            for (mapper in this.schemaMappers) {
                if (let Some(mapped) <- mapper.map(mappedResult)) {
                    mappedResult = mapped
                }
            }
        }

        // Apply meta-schema mapper
        if (let Some(mapped) <- META_SCHEMA_MAPPER.map(absoluteIri)) {
            mappedResult = mapped
        }

        // Try custom schema loaders
        if (!this.schemaLoaders.isEmpty()) {
            for (loader in this.schemaLoaders) {
                if (let Some(result) <- loader.loadSchema(mappedResult)) {
                    return result
                }
            }
            // Custom loaders fully replace the default chain: when any are
            // registered, a miss must not silently fall back to the default
            // (network-capable) loaders the caller never opted into.
            return Option<InputStreamSource>.None
        }

        // Try default schema loaders
        for (loader in DEFAULT) {
            if (let Some(result) <- loader.loadSchema(mappedResult)) {
                return result
            }
        }

        // Return none if no schema found
        return Option<InputStreamSource>.None
    }
}
