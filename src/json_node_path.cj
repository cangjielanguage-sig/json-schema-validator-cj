package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList

/**
 *
 * Represents a path to a JSON node.
 * Immutable and supports path segment operations and formatting for different path types.
 */
public class JsonNodePath <: Comparable<JsonNodePath> & Hashable {
    private let segments: ArrayList<String>
    private let pathType: PathType

    /**
     * Creates a new JsonNodePath from a list of segments and a path type.
     */
    public init(segments: List<String>, pathType: PathType) {
        this.segments = ArrayList<String>(segments)
        this.pathType = pathType
    }

    /**
     * Creates a new, empty JsonNodePath (root) for a given path type.
     */
    public static func root(pathType: PathType): JsonNodePath {
        return JsonNodePath(ArrayList<String>(), pathType)
    }

    /**
     * Returns a new JsonNodePath with the given segment appended.
     */
    public func append(segment: String): JsonNodePath {
        let newSegments = ArrayList<String>(this.segments)
        newSegments.add(segment)
        return JsonNodePath(newSegments, this.pathType)
    }

    /**
     * Returns the parent path, or root if already at root.
     */
    public func parent(): JsonNodePath {
        if (this.segments.isEmpty()) {
            return this
        }
        let newSegments = ArrayList<String>(this.segments)
        newSegments.remove(at: newSegments.size - 1)
        return JsonNodePath(newSegments, this.pathType)
    }

    /**
     * Returns the last segment, or empty string if at root.
     */
    public func last(): String {
        return this.segments.last.getOrDefault() {""}
    }

    /**
     * Returns the number of segments in the path.
     */
    public func size(): Int {
        return this.segments.size
    }

    /**
     * Returns true if this path is the root.
     */
    public func isRoot(): Bool {
        return this.segments.isEmpty()
    }

    /**
     * Returns the segments as a list.
     */
    public func getSegments(): List<String> {
        return ArrayList<String>(this.segments)
    }

    /**
     * Returns the path type of this path.
     */
    public func getPathType(): PathType {
        return this.pathType
    }

    /**
     * Returns the string representation in the path's type format.
     */
    public func toString(pathType: PathType): String {
        return PathUtils.formatPath(pathType, this.segments)
    }

    /**
     * Returns the string representation in this path's type format.
     */
    public func toString(): String {
        return PathUtils.formatPath(this.pathType, this.segments)
    }

    /**
     * Equality check.
     */
    public operator func ==(other: JsonNodePath): Bool {
        return listEquals(this.segments, other.segments) && pathTypeEquals(this.pathType, other.pathType)
    }

    private static func listEquals(a: List<String>, b: List<String>): Bool {
        if (a.size != b.size) {
            return false
        }
        for (i in 0..a.size) {
            if (a.get(i) != b.get(i)) {
                return false
            }
        }
        return true
    }

    private static func pathTypeEquals(a: PathType, b: PathType): Bool {
        return a == b
    }

    /**
     * Hash code.
     */
    public func hashCode(): Int64 {
        var hash: Int64 = 1
        for (i in 0..this.segments.size-1) {
            hash = 31 * hash + this.segments.get(i).hashCode()
        }
        hash = hash + this.pathType.toString().hashCode() / 1000000000 * 31
        return hash
    }

    public func compare(other: JsonNodePath): Ordering {
        // Compare by pathType first, then by segments lexicographically
        let typeCmp = this.pathType.toString().compare(other.pathType.toString())
        if (typeCmp != Ordering.EQ) {
            return typeCmp
        }
        let minSize = if (this.segments.size < other.segments.size) {
            this.segments.size
        } else {
            other.segments.size
        }
        for (i in 0..minSize) {
            let cmp = this.segments.get(i).toString().compare(other.segments.get(i).toString())
            if (cmp != Ordering.EQ) {
                return cmp
            }
        }
        let diff = this.segments.size - other.segments.size
        return if (diff < 0) {
            Ordering.LT
        } else if (diff > 0) {
            Ordering.GT
        } else {
            Ordering.EQ
        }
    }

    /**
     * Creates a JsonNodePath from a string and path type.
     */
    public static func fromString(path: String, pathType: PathType): JsonNodePath {
        let segments = PathUtils.parsePath(pathType, path)
        return JsonNodePath(segments, pathType)
    }
}
