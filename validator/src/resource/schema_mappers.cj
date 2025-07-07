package jsonschemavalidator.resource

import std.collection.ArrayList
import std.collection.List
import std.collection.Map

/**
 * SchemaMappers is a list of SchemaMapper implementations.
 * It wraps an internal ArrayList<SchemaMapper> and provides convenience methods.
 */
public class SchemaMappers {
    private let mappers: ArrayList<SchemaMapper>

    public init() {
        this.mappers = ArrayList<SchemaMapper>()
    }

    /**
     * Add a SchemaMapper to the list.
     */
    public func add(mapper: SchemaMapper): Unit {
        this.mappers.add(mapper)
    }

    /**
     * Get a SchemaMapper by index. Throws if out of bounds.
     */
    public func getAt(index: Int): SchemaMapper {
        return this.mappers.get(index).getOrThrow()
    }

    /**
     * Get the number of mappers.
     */
    public func size(): Int {
        return this.mappers.size
    }

    /**
     * Get all mappers as a List.
     */
    public func getMappers(): List<SchemaMapper> {
        return this.mappers
    }

    /**
     * Remove a mapper by index. Throws if out of bounds.
     */
    public func removeAt(index: Int): SchemaMapper {
        let removed = this.mappers.get(index).getOrThrow()
        this.mappers.remove(at: index)
        return removed
    }

    /**
     * Clear all mappers from the list.
     */
    public func clear(): Unit {
        this.mappers.clear()
    }

    /**
     * Check if the list is empty.
     */
    public func isEmpty(): Bool {
        return this.mappers.isEmpty()
    }

    /**
     * String representation.
     */
    public func toString(): String {
        return "SchemaMappers(count=" + this.size().toString() + ")"
    }

    public static func builder(): SchemaMappersBuilder {
        return SchemaMappersBuilder()
    }
}

/**
 * Builder class for creating SchemaMappers instances.
 */
public class SchemaMappersBuilder {
    private let values: SchemaMappers

    public init() {
        this.values = SchemaMappers()
    }

    public init(copy: SchemaMappersBuilder) {
        this.values = SchemaMappers()
        for (mapper in copy.values.getMappers()) {
            this.values.add(mapper)
        }
    }

    public func withBuilder(builder: SchemaMappersBuilder): SchemaMappersBuilder {
        if (!builder.values.isEmpty()) {
            for (mapper in builder.values.getMappers()) {
                this.values.add(mapper)
            }
        }
        return this
    }

    /**
     * Adds a schema mapper.
     *
     * @param schemaMapper the schema mapper
     * @return the builder
     */
    public func add(schemaMapper: SchemaMapper): SchemaMappersBuilder {
        this.values.add(schemaMapper)
        return this
    }

    /**
     * Maps a schema given a source prefix with a replacement.
     *
     * @param source      the source prefix
     * @param replacement the replacement prefix
     * @return the builder
     */
    public func mapPrefix(source: String, replacement: String): SchemaMappersBuilder {
        this.values.add(PrefixSchemaMapper(source, replacement))
        return this
    }

    /**
     * Sets the mappings.
     *
     * @param mappings the mappings
     * @return the builder
     */
    public func mappings(mappings: Map<String, String>): SchemaMappersBuilder {
        this.values.add(MapSchemaMapper(mappings))
        return this
    }

    /**
     * Sets the function that maps the IRI to another IRI.
     *
     * @param mappings the mappings
     * @return the builder
     */
    public func mappings(mappings: (String) -> ?String): SchemaMappersBuilder {
        this.values.add(MapSchemaMapper(mappings))
        return this
    }

    /**
     * Sets the function that maps the IRI to another IRI if the predicate is true.
     *
     * @param test     the predicate
     * @param mappings the mappings
     * @return the builder
     */
    public func mappings(test: (String) -> Bool, mappings: (String) -> ?String): SchemaMappersBuilder {
        this.values.add(MapSchemaMapper(test, mappings))
        return this
    }

    /**
     * Builds a SchemaMappers
     *
     * @return the schema mappers
     */
    public func build(): SchemaMappers {
        return values
    }
}
