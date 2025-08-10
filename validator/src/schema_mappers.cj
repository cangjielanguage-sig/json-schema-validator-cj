package jsonschemavalidator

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
        mappers = ArrayList<SchemaMapper>()
    }

    /**
     * Add a SchemaMapper to the list.
     */
    public func add(mapper: SchemaMapper): Unit {
        mappers.add(mapper)
    }

    /**
     * Get a SchemaMapper by index. Throws if out of bounds.
     */
    public func getAt(index: Int): SchemaMapper {
        mappers.get(index).getOrThrow()
    }

    /**
     * Get the number of mappers.
     */
    public func size(): Int {
        mappers.size
    }

    /**
     * Get all mappers as a List.
     */
    public func getMappers(): List<SchemaMapper> {
        mappers
    }

    /**
     * Remove a mapper by index. Throws if out of bounds.
     */
    public func removeAt(index: Int): SchemaMapper {
        let removed = mappers.get(index).getOrThrow()
        mappers.remove(at: index)
        removed
    }

    /**
     * Clear all mappers from the list.
     */
    public func clear(): Unit {
        mappers.clear()
    }

    /**
     * Check if the list is empty.
     */
    public func isEmpty(): Bool {
        mappers.isEmpty()
    }

    /**
     * String representation.
     */
    public func toString(): String {
        "SchemaMappers(count=" + size().toString() + ")"
    }

    public static func builder(): SchemaMappersBuilder {
        SchemaMappersBuilder()
    }
}

/**
 * Builder class for creating SchemaMappers instances.
 */
public class SchemaMappersBuilder {
    private let values: SchemaMappers

    public init() {
        values = SchemaMappers()
    }

    public init(copy: SchemaMappersBuilder) {
        values = SchemaMappers()
        for (mapper in copy.values.getMappers()) {
            values.add(mapper)
        }
    }

    public func withBuilder(builder: SchemaMappersBuilder): SchemaMappersBuilder {
        if (!builder.values.isEmpty()) {
            for (mapper in builder.values.getMappers()) {
                values.add(mapper)
            }
        }
        this
    }

    /**
     * Adds a schema mapper.
     *
     * @param schemaMapper the schema mapper
     * @return the builder
     */
    public func add(schemaMapper: SchemaMapper): SchemaMappersBuilder {
        values.add(schemaMapper)
        this
    }

    /**
     * Maps a schema given a source prefix with a replacement.
     *
     * @param source      the source prefix
     * @param replacement the replacement prefix
     * @return the builder
     */
    public func mapPrefix(source: String, replacement: String): SchemaMappersBuilder {
        values.add(PrefixSchemaMapper(source, replacement))
        this
    }

    /**
     * Sets the mappings.
     *
     * @param mappings the mappings
     * @return the builder
     */
    public func mappings(mappings: Map<String, String>): SchemaMappersBuilder {
        values.add(MapSchemaMapper(mappings))
        this
    }

    /**
     * Sets the function that maps the IRI to another IRI.
     *
     * @param mappings the mappings
     * @return the builder
     */
    public func mappings(mappings: (String) -> ?String): SchemaMappersBuilder {
        values.add(MapSchemaMapper(mappings))
        this
    }

    /**
     * Sets the function that maps the IRI to another IRI if the predicate is true.
     *
     * @param test     the predicate
     * @param mappings the mappings
     * @return the builder
     */
    public func mappings(test: (String) -> Bool, mappings: (String) -> ?String): SchemaMappersBuilder {
        values.add(MapSchemaMapper(test, mappings))
        this
    }

    /**
     * Builds a SchemaMappers
     *
     * @return the schema mappers
     */
    public func build(): SchemaMappers {
        values
    }
}
