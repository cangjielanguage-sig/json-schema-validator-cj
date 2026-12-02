package jsonschemavalidator

import std.collection.ArrayList
import std.collection.List
import std.collection.Map

/**
 * @brief Mappers for schema resolution and reference handling.
 *
 * SchemaMappers is a list of SchemaMapper implementations that wraps an internal
 * ArrayList<SchemaMapper> and provides convenience methods for managing schema
 * mapping and reference resolution.
 *
 * @see SchemaMapper
 * @see JsonSchemaFactory
 * @see SchemaMappersBuilder
 */
public class SchemaMappers {
    private let mappers: ArrayList<SchemaMapper>

    /**
     * @brief Creates a new empty SchemaMappers instance.
     */
    public init() {
        mappers = ArrayList<SchemaMapper>()
    }

    /**
     * @brief Add a SchemaMapper to the list.
     * @param mapper the SchemaMapper to add
     */
    public func add(mapper: SchemaMapper): Unit {
        mappers.add(mapper)
    }

    /**
     * @brief Get a SchemaMapper by index.
     * @param index the index of the mapper to retrieve
     * @return the SchemaMapper at the specified index
     * @throws IndexOutOfBoundsException if index is out of bounds
     */
    public func getAt(index: Int): ?SchemaMapper {
        mappers.get(index)
    }

    /**
     * @brief Get the number of mappers.
     * @return the number of mappers in this collection
     */
    public func size(): Int {
        mappers.size
    }

    /**
     * @brief Get all mappers as a List.
     * @return a List containing all SchemaMapper instances
     */
    public func getMappers(): List<SchemaMapper> {
        mappers
    }

    /**
     * @brief Remove a mapper by index.
     * @param index the index of the mapper to remove
     * @return the removed SchemaMapper
     * @throws IndexOutOfBoundsException if index is out of bounds
     */
    public func removeAt(index: Int): ?SchemaMapper {
        if (let Some(mapper) <- mappers.get(index)) {
            return mappers.remove(at: index)
        }
        Option<SchemaMapper>.None
    }

    /**
     * @brief Clear all mappers from the list.
     */
    public func clear(): Unit {
        mappers.clear()
    }

    /**
     * @brief Check if the list is empty.
     * @return true if the list contains no mappers, false otherwise
     */
    public func isEmpty(): Bool {
        mappers.isEmpty()
    }

    /**
     * @brief String representation.
     * @return a string representation of this SchemaMappers instance
     */
    public func toString(): String {
        "SchemaMappers(count=" + size().toString() + ")"
    }

    /**
     * @brief Creates a new SchemaMappersBuilder instance.
     * @return a new SchemaMappersBuilder for configuring SchemaMappers
     */
    public static func builder(): SchemaMappersBuilder {
        SchemaMappersBuilder()
    }
}
