package jsonschemavalidator.resource

import std.collection.ArrayList
import std.collection.List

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
} 