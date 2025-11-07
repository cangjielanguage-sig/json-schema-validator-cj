package jsonschemavalidator

import std.collection.Map

/**
 * @brief Builder class for creating SchemaLoaders instances.
 *
 * SchemaLoadersBuilder provides a fluent API for constructing SchemaLoaders
 * with various schema loading configurations including map-based loaders
 * and custom loader implementations.
 *
 * @see SchemaLoaders
 * @see SchemaLoader
 */
public class SchemaLoadersBuilder {
    private let values: SchemaLoaders

    /**
     * @brief Creates a new empty SchemaLoadersBuilder.
     */
    public init() {
        this.values = SchemaLoaders()
    }

    /**
     * @brief Creates a new SchemaLoadersBuilder by copying another builder.
     * @param copy the SchemaLoadersBuilder to copy from
     */
    public init(copy: SchemaLoadersBuilder) {
        this.values = SchemaLoaders()
        let loaders = copy.values.getLoaders()
        if (loaders.isEmpty()) {
            return
        }
        for (i in 0..loaders.size) {
            this.values.add(loaders[i])
        }
    }

    /**
     * @brief Merges another builder's loaders into this builder.
     * @param builder the SchemaLoadersBuilder to merge from
     * @return this builder instance for method chaining
     */
    public func withBuilder(builder: SchemaLoadersBuilder): SchemaLoadersBuilder {
        if (builder.values.size() > 0) {
            let loaders = builder.values.getLoaders()
            if (!loaders.isEmpty()) {
                for (i in 0..loaders.size) {
                    this.values.add(loaders[i])
                }
            }
        }
        return this
    }

    /**
     * @brief Adds a schema loader.
     * @param schemaLoader the schema loader
     * @return this builder instance for method chaining
     */
    public func add(schemaLoader: SchemaLoader): SchemaLoadersBuilder {
        this.values.add(schemaLoader)
        return this
    }

    /**
     * @brief Sets the schema data by absolute IRI using a map.
     * @param schemas the map of IRI to schema data
     * @return this builder instance for method chaining
     */
    public func schemas(schemas: Map<String, String>): SchemaLoadersBuilder {
        this.values.add(MapSchemaLoader(schemas))
        return this
    }

    /**
     * @brief Sets the schema data by absolute IRI using a function.
     * @param schemas the function that returns schema data given IRI
     * @return this builder instance for method chaining
     */
    public func schemas(schemas: (String) -> ?String): SchemaLoadersBuilder {
        this.values.add(MapSchemaLoader(schemas))
        return this
    }

    /**
     * @brief Sets the schema data by using two mapping functions.
     *
     * Firstly to map the IRI to an object. If the object is null no mapping is
     * performed. Next to map the object to the schema data.
     *
     * @param mapIriToObject the mapping of IRI to object
     * @param mapObjectToData the mapping of object to schema data
     * @return this builder instance for method chaining
     */
    public func schemas<T>(mapIriToObject: (String) -> ?Any, mapObjectToData: (Any) -> String): SchemaLoadersBuilder {
        this.values.add(MapSchemaLoader(mapIriToObject, mapObjectToData))
        return this
    }

    /**
     * @brief Builds a SchemaLoaders instance.
     * @return the configured SchemaLoaders
     */
    public func build(): SchemaLoaders {
        return values
    }
}
