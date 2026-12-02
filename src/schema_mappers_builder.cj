package jsonschemavalidator

import std.collection.Map

/**
 * @brief Builder class for creating SchemaMappers instances.
 *
 * SchemaMappersBuilder provides a fluent API for constructing SchemaMappers
 * with various schema mapping configurations including prefix mapping,
 * map-based mapping, and conditional mapping functions.
 *
 * @see SchemaMappers
 * @see SchemaMapper
 */
public class SchemaMappersBuilder {
    private let values: SchemaMappers

    /**
     * @brief Creates a new empty SchemaMappersBuilder.
     */
    public init() {
        values = SchemaMappers()
    }

    /**
     * @brief Creates a new SchemaMappersBuilder by copying another builder.
     * @param copy the SchemaMappersBuilder to copy from
     */
    public init(copy: SchemaMappersBuilder) {
        values = SchemaMappers()
        let mappers = copy.values.getMappers()
        if (mappers.isEmpty()) {
            return
        }
        for (mapper in mappers) {
            values.add(mapper)
        }
    }

    /**
     * @brief Merges another builder's mappers into this builder.
     * @param builder the SchemaMappersBuilder to merge from
     * @return this builder instance for method chaining
     */
    public func withBuilder(builder: SchemaMappersBuilder): SchemaMappersBuilder {
        if (!builder.values.isEmpty()) {
            for (mapper in builder.values.getMappers()) {
                values.add(mapper)
            }
        }
        this
    }

    /**
     * @brief Adds a schema mapper.
     * @param schemaMapper the schema mapper
     * @return this builder instance for method chaining
     */
    public func add(schemaMapper: SchemaMapper): SchemaMappersBuilder {
        values.add(schemaMapper)
        this
    }

    /**
     * @brief Maps a schema given a source prefix with a replacement.
     * @param source the source prefix
     * @param replacement the replacement prefix
     * @return this builder instance for method chaining
     */
    public func mapPrefix(source: String, replacement: String): SchemaMappersBuilder {
        values.add(PrefixSchemaMapper(source, replacement))
        this
    }

    /**
     * @brief Sets the mappings using a map.
     * @param mappings the mappings from source IRI to target IRI
     * @return this builder instance for method chaining
     */
    public func mappings(mappings: Map<String, String>): SchemaMappersBuilder {
        values.add(MapSchemaMapper(mappings))
        this
    }

    /**
     * @brief Sets the function that maps the IRI to another IRI.
     * @param mappings the mapping function
     * @return this builder instance for method chaining
     */
    public func mappings(mappings: (String) -> ?String): SchemaMappersBuilder {
        values.add(MapSchemaMapper(mappings))
        this
    }

    /**
     * @brief Sets the function that maps the IRI to another IRI if the predicate is true.
     * @param test the predicate function to test if mapping should be applied
     * @param mappings the mapping function
     * @return this builder instance for method chaining
     */
    public func mappings(test: (String) -> Bool, mappings: (String) -> ?String): SchemaMappersBuilder {
        values.add(MapSchemaMapper(test, mappings))
        this
    }

    /**
     * @brief Builds a SchemaMappers instance.
     * @return the configured SchemaMappers
     */
    public func build(): SchemaMappers {
        values
    }
}
