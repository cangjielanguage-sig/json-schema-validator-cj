package jsonschemavalidator.resource

import std.collection.ArrayList
import std.collection.List
import std.collection.Map

/**
 * SchemaLoaders is a list of SchemaLoader implementations.
 * It wraps an internal ArrayList<SchemaLoader> and provides convenience methods.
 */
public class SchemaLoaders {
    private let loaders: ArrayList<SchemaLoader>

    public init() {
        this.loaders = ArrayList<SchemaLoader>()
    }

    /**
     * Add a SchemaLoader to the list.
     */
    public func add(loader: SchemaLoader): Unit {
        this.loaders.add(loader)
    }

    /**
     * Get a SchemaLoader by index. Throws if out of bounds.
     */
    public func getAt(index: Int): SchemaLoader {
        return this.loaders.get(index).getOrThrow()
    }

    /**
     * Get the number of loaders.
     */
    public func size(): Int {
        return this.loaders.size
    }

    /**
     * Get all loaders as a List.
     */
    public func getLoaders(): List<SchemaLoader> {
        return this.loaders
    }

    /**
     * Remove a loader by index. Throws if out of bounds.
     */
    public func removeAt(index: Int): SchemaLoader {
        let removed = this.loaders.get(index).getOrThrow()
        this.loaders.remove(at: index)
        return removed
    }

    /**
     * Clear all loaders from the list.
     */
    public func clear(): Unit {
        this.loaders.clear()
    }

    /**
     * String representation.
     */
    public func toString(): String {
        return "SchemaLoaders(count=" + this.size().toString() + ")"
    }

    public static func builder(): SchemaLoadersBuilder {
        return SchemaLoadersBuilder()
    }
}

/**
 * Builder class for creating SchemaLoaders instances.
 */
public class SchemaLoadersBuilder {
    private let values: SchemaLoaders

    public init() {
        this.values = SchemaLoaders()
    }

    public init(copy: SchemaLoadersBuilder) {
        this.values = SchemaLoaders()
        for (loader in copy.values.getLoaders()) {
            this.values.add(loader)
        }
    }

    public func withBuilder(builder: SchemaLoadersBuilder): SchemaLoadersBuilder {
        if (builder.values.size() > 0) {
            for (loader in builder.values.getLoaders()) {
                this.values.add(loader)
            }
        }
        return this
    }

    /**
     * Adds a schema loader.
     *
     * @param schemaLoader the schema loader
     * @return the builder
     */
    public func add(schemaLoader: SchemaLoader): SchemaLoadersBuilder {
        this.values.add(schemaLoader)
        return this
    }

    /**
     * Sets the schema data by absolute IRI.
     *
     * @param schemas the map of IRI to schema data
     * @return the builder
     */
    public func schemas(schemas: Map<String, String>): SchemaLoadersBuilder {
        this.values.add(MapSchemaLoader(schemas))
        return this
    }

    /**
     * Sets the schema data by absolute IRI function.
     *
     * @param schemas the function that returns schema data given IRI
     * @return the builder
     */
    public func schemas(schemas: (String) -> ?String): SchemaLoadersBuilder {
        this.values.add(MapSchemaLoader(schemas))
        return this
    }

    /**
     * Sets the schema data by using two mapping functions.
     * <p>
     * Firstly to map the IRI to an object. If the object is null no mapping is
     * performed.
     * <p>
     * Next to map the object to the schema data.
     *
     * @param mapIriToObject  the mapping of IRI to object
     * @param mapObjectToData the mapping of object to schema data
     * @return the builder
     */
    public func schemas<T>(mapIriToObject: (String) -> ?Any, mapObjectToData: (Any) -> String): SchemaLoadersBuilder {
        this.values.add(MapSchemaLoader(mapIriToObject, mapObjectToData))
        return this
    }

    /**
     * Builds a SchemaLoaders.
     *
     * @return the schema loaders
     */
    public func build(): SchemaLoaders {
        return values
    }
}
