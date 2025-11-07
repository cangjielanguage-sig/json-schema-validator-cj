package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.collection.Map
import std.collection.HashMap
import std.core.Iterator

/**
 * A collection of JsonNodeResult objects, grouped by JsonNodePath.
 * Provides methods to add, retrieve, and manage results.
 */
public class JsonNodeResults {
    private let results: Map<JsonNodePath, ArrayList<JsonNodeResult>>

    /**
     * Creates a new empty JsonNodeResults.
     */
    public init() {
        this.results = HashMap<JsonNodePath, ArrayList<JsonNodeResult>>()
    }

    /**
     * Adds a result to the collection, grouped by its instance location.
     * @param result the result to add
     */
    public func add(result: JsonNodeResult): Unit {
        let path = result.getInstanceLocation()
        let list = this.results.get(path).getOrDefault() {ArrayList<JsonNodeResult>()}
        list.add(result)
        this.results.add(path, list)
    }

    /**
     * Adds all results from another collection.
     * @param other the other JsonNodeResults
     */
    public func addAll(other: JsonNodeResults): Unit {
        if (other.results.isEmpty()) {
            return
        }
        for (path in other.results.keys()) {
            let otherList = other.results[path]
            let list = this.results.get(path).getOrDefault() {ArrayList<JsonNodeResult>()}
            if (otherList.size > 0) {
                for (i in 0..otherList.size) {
                    list.add(otherList[i])
                }
            }
            this.results.add(path, list)
        }
    }

    /**
     * Returns all results as a flat list.
     */
    public func getAll(): List<JsonNodeResult> {
        let all = ArrayList<JsonNodeResult>()
        if (this.results.isEmpty()) {
            return all
        }
        for (list in this.results.values()) {
            if (list.size > 0) {
                all.add(all: list)
            }
        }
        return all
    }

    /**
     * Returns all results for a given path.
     */
    public func get(path: JsonNodePath): List<JsonNodeResult> {
        return this.results.get(path).getOrDefault() {ArrayList<JsonNodeResult>()}
    }

    /**
     * Returns true if the collection is empty.
     */
    public func isEmpty(): Bool {
        return this.results.isEmpty()
    }

    /**
     * Returns the number of results (total, across all paths).
     */
    public func size(): Int {
        var count = 0
        if (this.results.isEmpty()) {
            return count
        }
        for (list in this.results.values()) {
            count = count + list.size
        }
        return count
    }

    /**
     * Returns an iterator over all results (flat).
     */
    public func iterator(): Iterator<JsonNodeResult> {
        return getAll().iterator()
    }

    /**
     * Merges another JsonNodeResults into this one.
     * @param other the other JsonNodeResults
     */
    public func merge(other: JsonNodeResults): Unit {
        addAll(other)
    }

    public func isValid(instanceLocation: JsonNodePath, evaluationPath: JsonNodePath): Bool {
        let instance = get(instanceLocation)
        if (instance.isEmpty()) {
            return true
        }
        for (i in 0..instance.size) {
            let result = instance[i]
            if (evaluationPath.startsWith(result.getEvaluationPath())) {
                if (!result.isValid()) {
                    return false
                }
            }
        }
        return true
    }
}
