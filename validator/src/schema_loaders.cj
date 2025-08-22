package jsonschemavalidator

import std.collection.ArrayList
import std.collection.List
import std.collection.Map

/**
 * @brief Loaders for schemas from different sources (strings, files, URIs).
 *
 * SchemaLoaders is a list of SchemaLoader implementations that wraps an internal
 * ArrayList<SchemaLoader> and provides convenience methods for managing schema
 * loading from various sources.
 *
 * @see SchemaLoader
 * @see JsonSchemaFactory
 * @see SchemaLoadersBuilder
 */
public class SchemaLoaders {
    private let loaders: ArrayList<SchemaLoader>

    /**
     * @brief Creates a new empty SchemaLoaders instance.
     */
    public init() {
        loaders = ArrayList<SchemaLoader>()
    }

    /**
     * @brief Add a SchemaLoader to the list.
     * @param loader the SchemaLoader to add
     */
    public func add(loader: SchemaLoader): Unit {
        loaders.add(loader)
    }

    /**
     * @brief Get a SchemaLoader by index.
     * @param index the index of the loader to retrieve
     * @return the SchemaLoader at the specified index
     * @throws IndexOutOfBoundsException if index is out of bounds
     */
    public func getAt(index: Int): ?SchemaLoader {
        loaders.get(index)
    }

    /**
     * @brief Get the number of loaders.
     * @return the number of loaders in this collection
     */
    public func size(): Int {
        loaders.size
    }

    /**
     * @brief Get all loaders as a List.
     * @return a List containing all SchemaLoader instances
     */
    public func getLoaders(): List<SchemaLoader> {
        loaders
    }

    /**
     * @brief Remove a loader by index.
     * @param index the index of the loader to remove
     * @return the removed SchemaLoader
     * @throws IndexOutOfBoundsException if index is out of bounds
     */
    public func removeAt(index: Int): ?SchemaLoader {
        if (let Some(loader) <- loaders.get(index)) {
            return loaders.remove(at: index)
        }
        Option<SchemaLoader>.None
    }

    /**
     * @brief Clear all loaders from the list.
     */
    public func clear(): Unit {
        loaders.clear()
    }

    /**
     * @brief String representation.
     * @return a string representation of this SchemaLoaders instance
     */
    public func toString(): String {
        "SchemaLoaders(count=" + size().toString() + ")"
    }

    /**
     * @brief Creates a new SchemaLoadersBuilder instance.
     * @return a new SchemaLoadersBuilder for configuring SchemaLoaders
     */
    public static func builder(): SchemaLoadersBuilder {
        SchemaLoadersBuilder()
    }
}
