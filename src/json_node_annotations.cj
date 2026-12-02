package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.collection.Map
import std.collection.HashMap

/**
 * A collection of annotations for JSON nodes.
 * Provides methods to add, retrieve, and manage annotations.
 */
public class JsonNodeAnnotations {
    private let annotations: Map<JsonNodePath, List<JsonNodeAnnotation>>

    /**
     * Creates a new empty JsonNodeAnnotations.
     */
    public init() {
        annotations = HashMap<JsonNodePath, List<JsonNodeAnnotation>>()
    }

    public func asMap(): Map<JsonNodePath, List<JsonNodeAnnotation>> {
        return annotations
    }

    /**
     * Adds an annotation to the collection.
     *
     * @param annotation the annotation to add
     */
    public func add(annotation: JsonNodeAnnotation): Unit {
        let path = annotation.getInstanceLocation()
        let pathAnnotations = annotations.get(path).getOrDefault() {ArrayList<JsonNodeAnnotation>()}
        pathAnnotations.add(annotation)
        annotations.add(path, pathAnnotations)
    }

    /**
     * Adds multiple annotations to the collection.
     *
     * @param annotations the annotations to add
     */
    public func addAll(annotations: List<JsonNodeAnnotation>): Unit {
        if (annotations.isEmpty()) {
            return
        }
        for (i in 0..annotations.size) {
            add(annotations[i])
        }
    }

    /**
     * Returns all annotations for a given path.
     *
     * @param path the path to get annotations for
     * @return a list of annotations for the path, or an empty list if none exist
     */
    public func getAnnotations(path: JsonNodePath): List<JsonNodeAnnotation> {
        return this.annotations.get(path).getOrDefault() {ArrayList<JsonNodeAnnotation>()}
    }

    /**
     * Returns all annotations for a given path and keyword.
     *
     * @param path the path to get annotations for
     * @param keyword the keyword to filter by
     * @return a list of annotations for the path and keyword, or an empty list if none exist
     */
    public func getAnnotations(path: JsonNodePath, keyword: String): List<JsonNodeAnnotation> {
        let pathAnnotations = getAnnotations(path)
        let result = ArrayList<JsonNodeAnnotation>()
        if (pathAnnotations.isEmpty()) {
            return result
        }
        for (i in 0..pathAnnotations.size) {
            let annotation = pathAnnotations[i]
            if (annotation.getKeyword() == keyword) {
                result.add(annotation)
            }
        }
        return result
    }

    /**
     * Returns all annotations in the collection.
     *
     * @return a list of all annotations
     */
    public func getAllAnnotations(): Collection<JsonNodeAnnotation> {
        let result = ArrayList<JsonNodeAnnotation>()
        if (annotations.isEmpty()) {
            return result
        }
        for (pathAnnotations in this.annotations.values()) {
            result.add(all: pathAnnotations)
        }
        return result
    }

    /**
     * Returns true if there are any annotations for the given path.
     *
     * @param path the path to check
     * @return true if there are annotations for the path
     */
    public func hasAnnotations(path: JsonNodePath): Bool {
        return this.annotations.keys().contains(path)
    }

    /**
     * Returns true if there are any annotations for the given path and keyword.
     *
     * @param path the path to check
     * @param keyword the keyword to check
     * @return true if there are annotations for the path and keyword
     */
    public func hasAnnotations(path: JsonNodePath, keyword: String): Bool {
        return !getAnnotations(path, keyword).isEmpty()
    }

    /**
     * Removes all annotations for a given path.
     *
     * @param path the path to remove annotations for
     */
    public func removeAnnotations(path: JsonNodePath): Unit {
        this.annotations.remove(path)
    }

    /**
     * Removes all annotations for a given path and keyword.
     *
     * @param path the path to remove annotations for
     * @param keyword the keyword to filter by
     */
    public func removeAnnotations(path: JsonNodePath, keyword: String): Unit {
        let pathAnnotations = getAnnotations(path)
        let remaining = ArrayList<JsonNodeAnnotation>()
        if (!pathAnnotations.isEmpty()) {
            for (i in 0..pathAnnotations.size) {
                let annotation = pathAnnotations[i]
                if (annotation.getKeyword() != keyword) {
                    remaining.add(annotation)
                }
            }
        }
        if (remaining.isEmpty()) {
            this.annotations.remove(path)
        } else {
            this.annotations.add(path, remaining)
        }
    }

    /**
     * Removes all annotations.
     */
    public func clear(): Unit {
        this.annotations.clear()
    }

    /**
     * Returns the number of paths with annotations.
     */
    public func size(): Int {
        return this.annotations.size
    }

    /**
     * Returns true if there are no annotations.
     */
    public func isEmpty(): Bool {
        return this.annotations.isEmpty()
    }
}
