package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.convert.Parsable
import std.collection.collectString

/**
 * Represents a path to a JSON node.
 *
 * This class provides an immutable representation of paths to JSON nodes, supporting
 * multiple path formats including JSON Pointer, JSON Path, and URI Reference formats.
 * The class is thread-safe and provides methods for path manipulation, comparison,
 * and formatting.
 *
 * @example
 * // Create a JSON Pointer path
 * let pointerPath = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
 *
 * // Create a JSON Path
 * let pathPath = JsonNodePath.fromString("foo.bar.baz", PathType.JSON_PATH)
 *
 * // Create a URI Reference path
 * let uriPath = JsonNodePath.fromString("foo/bar/baz", PathType.URI_REFERENCE)
 */
public class JsonNodePath <: Comparable<JsonNodePath> & Hashable & ToString {
    
    public static let NULL_POINTER_ROOT: JsonNodePath = JsonNodePath.root(PathType.JSON_POINTER)
    public static let NULL_PATH_ROOT: JsonNodePath = JsonNodePath.root(PathType.JSON_PATH)
    public static let NULL_REFERENCE_ROOT: JsonNodePath = JsonNodePath.root(PathType.URI_REFERENCE)

    private let segments: ArrayList<String>
    private let pathType: PathType

    /**
     * Creates a new JsonNodePath from a list of segments and a path type.
     *
     * @param segments the list of path segments
     * @param pathType the type of path format
     */
    public init(segments: List<String>, pathType: PathType) {
        this.segments = ArrayList<String>(segments)
        this.pathType = pathType
    }

    /**
     * Creates a new, empty JsonNodePath (root) for a given path type.
     *
     * This method creates a root path with no segments. The string representation
     * will be the root indicator for the specified path type.
     *
     * @param pathType the type of path format
     * @return a new root JsonNodePath
     *
     * @example
     * let pointerRoot = JsonNodePath.root(PathType.JSON_POINTER)  // "/"
     * let pathRoot = JsonNodePath.root(PathType.JSON_PATH)        // "$"
     * let uriRoot = JsonNodePath.root(PathType.URI_REFERENCE)     // "#"
     */
    public static func root(pathType: PathType): JsonNodePath {
        return JsonNodePath(ArrayList<String>(), pathType)
    }

    /**
     * Returns a new JsonNodePath with the given segment appended.
     *
     * This method creates a new path by adding the specified segment to the end
     * of the current path. The original path remains unchanged.
     *
     * @param segment the segment to append
     * @return a new JsonNodePath with the appended segment
     *
     * @example
     * let path = JsonNodePath.root(PathType.JSON_POINTER)
     * let newPath = path.append("foo").append("bar")  // "/foo/bar"
     */
    public func append(segment: String): JsonNodePath {
        if (segment.isEmpty()) {
            return this
        }
        let newSegments = ArrayList<String>(this.segments)
        newSegments.add(segment)
        return JsonNodePath(newSegments, this.pathType)
    }

    /**
    * @throw IllegalArgumentException if segmentIndex < 0
    */
    public func append(segmentIndex: Int64): JsonNodePath {
        if (segmentIndex < 0) {
            throw IllegalArgumentException("segmentIndex could not be negative: ${segmentIndex}")
        }
        return append(segmentIndex.toString())
    }


    /**
     * Returns the parent path, or root if already at root.
     *
     * This method creates a new path by removing the last segment from the current path.
     * If the current path is already at root (has no segments), it returns the same path.
     *
     * @return the parent path, or the current path if already at root
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * let parent = path.parent()  // "/foo/bar"
     * let grandparent = parent.parent()  // "/foo"
     * let root = grandparent.parent()  // "/"
     */
    public func parent(): JsonNodePath {
        if (this.segments.isEmpty()) {
            return getNullNode()
        }
        let newSegments = ArrayList<String>(this.segments)
        newSegments.remove(at: newSegments.size - 1)
        return JsonNodePath(newSegments, this.pathType)
    }

    /**
     * Returns the last segment, or empty string if at root.
     *
     * @return the last segment of the path, or empty string if the path is at root
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * @Assert(path.last(), "baz")
     *
     * let root = JsonNodePath.root(PathType.JSON_POINTER)
     * @Assert(root.last(), "")
     */
    public func last(): String {
        return this.segments.last.getOrDefault() {String.empty}
    }

    /**
     * Returns the number of segments in the path.
     *
     * @return the number of segments in the path
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * @Assert(path.size(), 3)
     *
     * let root = JsonNodePath.root(PathType.JSON_POINTER)
     * @Assert(root.size(), 0)
     */
    public func size(): Int {
        return this.segments.size
    }

    /**
     * Returns true if this path is the root.
     *
     * @return true if the path has no segments, false otherwise
     *
     * @example
     * let root = JsonNodePath.root(PathType.JSON_POINTER)
     * @Assert(root.isRoot(), true)
     *
     * let path = JsonNodePath.fromString("/foo", PathType.JSON_POINTER)
     * @Assert(path.isRoot(), false)
     */
    public func isRoot(): Bool {
        return this.segments.isEmpty()
    }

    /**
     * Returns the segments as a list.
     *
     * This method returns a copy of the internal segments list to maintain
     * immutability of the original path.
     *
     * @return a copy of the segments list
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * let segments = path.getSegments()
     * @Assert(segments.get(0), "foo")
     * @Assert(segments.get(1), "bar")
     * @Assert(segments.get(2), "baz")
     */
    public func getSegments(): List<String> {
        return ArrayList<String>(this.segments)
    }

    /**
     * Gets the element at the specified index.
     *
     * This method returns the segment at the given index. If the index is out of bounds,
     * an IllegalArgumentException is thrown.
     *
     * @param index the index of the segment to retrieve
     * @return the segment at the specified index
     * @throws IllegalArgumentException if the index is out of bounds
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * @Assert(path.getElement(0), "foo")
     * @Assert(path.getElement(1), "bar")
     * @Assert(path.getElement(2), "baz")
     */
    public func getElement(index: Int): String {
        if (let Some(segment) <- this.segments.get(index)) {
            return segment
        }
        throw IllegalArgumentException("Index out of bounds")
    }

    /**
     * Checks if the element at the specified index represents an array index.
     *
     * This method determines if the segment at the given index can be parsed as an integer,
     * which typically indicates an array index in JSON paths.
     *
     * @param index the index of the segment to check
     * @return true if the segment can be parsed as an integer, false otherwise
     *
     * @example
     * let path = JsonNodePath.fromString("/items/0/name", PathType.JSON_POINTER)
     * @Assert(path.isElementArrayIndex(1), true)   // "0" is an array index
     * @Assert(path.isElementArrayIndex(0), false)  // "items" is not an array index
     * @Assert(path.isElementArrayIndex(2), false)  // "name" is not an array index
     */
    public func isElementArrayIndex(index: Int): Bool {
        return Int64.tryParse(getElement(index)).isSome()
    }

    /**
     * Attempts to parse the element at the specified index as an array index.
     *
     * This method tries to parse the segment at the given index as an integer.
     * If successful, it returns the parsed integer; otherwise, it returns None.
     *
     * @param index the index of the segment to parse
     * @return Some(integer) if the segment can be parsed as an integer, None otherwise
     *
     * @example
     * let path = JsonNodePath.fromString("/items/0/name", PathType.JSON_POINTER)
     * if (let Some(arrayIndex) <- path.tryElementAsArrayIndex(1)) {
     *     @Assert(arrayIndex, 0)  // Successfully parsed "0" as integer
     * }
     *
     * let result = path.tryElementAsArrayIndex(0)  // None, "items" is not an integer
     * @Assert(result.isNone(), true)
     */
    public func tryElementAsArrayIndex(index: Int): ?Int {
        return Int64.tryParse(getElement(index))
    }

    /**
     * Returns the path type of this path.
     *
     * @return the path type (JSON_POINTER, JSON_PATH, or URI_REFERENCE)
     *
     * @example
     * let pointerPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * @Assert(pointerPath.getPathType(), PathType.JSON_POINTER)
     *
     * let pathPath = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
     * @Assert(pathPath.getPathType(), PathType.JSON_PATH)
     */
    public func getPathType(): PathType {
        return this.pathType
    }

    /**
     * Tests if this path starts with the other path.
     *
     * This method checks if the current path begins with the segments of the other path.
     * The paths must have the same path type for this method to return true.
     *
     * @param other the other path to check against
     * @return true if this path starts with the other path, false otherwise
     *
     * @example
     * let path1 = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * @Assert(path1.startsWith(path2), true)  // path1 starts with path2
     *
     * let path3 = JsonNodePath.fromString("/foo/qux", PathType.JSON_POINTER)
     * @Assert(path1.startsWith(path3), false)  // path1 does not start with path3
     *
     * let path4 = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JSON_POINTER)
     * @Assert(path1.startsWith(path4), false)  // path1 does not start with longer path4
     *
     * // Different path types always return false
     * let path5 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
     * @Assert(path1.startsWith(path5), false)
     */
    public func startsWith(other: JsonNodePath): Bool {
        let count = this.size()
        let otherCount = other.size()

        if (otherCount > count) {
            return false
        } else if (otherCount == count) {
            return this == other
        } else {
            var compare = this
            var x = count - otherCount
            while (x > 0) {
                compare = compare.parent()
                x = x - 1
            }
            return other == compare
        }
    }

    /**
     * Tests if this path contains a string segment that is an exact match.
     *
     * This method checks if any segment in the path (including the current path and all its parent paths)
     * exactly matches the given string segment. This will not match if the segment is a number.
     *
     * @param segment the segment to test for
     * @return true if the string segment is found in any part of the path, false otherwise
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * @Assert(path.contains("foo"), true)   // "foo" is found in the path
     * @Assert(path.contains("bar"), true)   // "bar" is found in the path
     * @Assert(path.contains("baz"), true)   // "baz" is found in the path
     * @Assert(path.contains("qux"), false)  // "qux" is not found in the path
     *
     * let numericPath = JsonNodePath.fromString("/items/0/name", PathType.JSON_POINTER)
     * @Assert(numericPath.contains("0"), false)  // Numbers are not matched
     * @Assert(numericPath.contains("items"), true)  // String segments are matched
     * @Assert(numericPath.contains("name"), true)   // String segments are matched
     */
    public func contains(segment: String): Bool {
        if (Int64.tryParse(segment).isSome()) {
            return false
        }
        return this.segments.contains(segment)
    }

    /**
     * Returns the string representation in the specified path type format.
     *
     * This method formats the path segments according to the specified path type,
     * regardless of the current path's type.
     *
     * @param pathType the path type to use for formatting
     * @return the string representation in the specified format
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * @Assert(path.toString(PathType.JSON_POINTER), "/foo/bar")
     * @Assert(path.toString(PathType.JSON_PATH), "$.foo.bar")
     * @Assert(path.toString(PathType.URI_REFERENCE), "#foo/bar")
     */
    public func toString(pathType: PathType): String {
        return PathUtils.formatPath(pathType, this.segments)
    }

    /**
     * Returns the string representation in this path's type format.
     *
     * @return the string representation in the current path's format
     *
     * @example
     * let pointerPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * @Assert(pointerPath.toString(), "/foo/bar")
     *
     * let pathPath = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
     * @Assert(pathPath.toString(), "$.foo.bar")
     */
    public func toString(): String {
        return PathUtils.formatPath(this.pathType, this.segments)
    }

    /**
     * Equality check.
     *
     * Two JsonNodePath objects are considered equal if they have the same path type
     * and the same segments in the same order.
     *
     * @param other the JsonNodePath to compare with
     * @return true if the paths are equal, false otherwise
     *
     * @example
     * let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * @Assert(path1 == path2, true)
     *
     * let path3 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
     * @Assert(path1 == path3, false)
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
     *
     * The hash code is computed based on the path type and all segments.
     *
     * @return the hash code for this JsonNodePath
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        for (segment in this.segments) {
            hasher.write(segment)
        }
        hasher.write(this.pathType.hashCode())
        return hasher.finish()
    }

    /**
     * Compares this JsonNodePath with another for ordering.
     *
     * The comparison is performed first by path type (alphabetically), then by
     * segments lexicographically. If all segments are equal, shorter paths come first.
     *
     * @param other the JsonNodePath to compare with
     * @return Ordering.LT if this path comes before other, Ordering.EQ if equal, Ordering.GT if after
     *
     * @example
     * let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * let path2 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
     * @Assert(path1.compare(path2), Ordering.LT)  // "bar" < "baz"
     *
     * let path3 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
     * @Assert(path1.compare(path3) != Ordering.EQ, true)  // Different path types
     *
     * let path4 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
     * @Assert(path1.compare(path4), Ordering.EQ)  // Equal paths
     */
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
     * Creates a JsonNodePath from a string and specified path type.
     *
     * This method parses the given path string according to the specified path type
     * and creates a JsonNodePath with the extracted segments. The path type determines
     * how the string is parsed and what format is expected.
     *
     * @param path the path string to parse
     * @param pathType the type of path format to use for parsing
     * @return a new JsonNodePath with the parsed segments and specified path type
     * @throws JsonSchemaException if the path contains invalid syntax for the specified path type
     *
     * @example
     * // JSON Pointer format
     * let pointerPath = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * // Result: segments = ["foo", "bar", "baz"], pathType = JSON_POINTER
     *
     * // JSON Path format
     * let pathPath = JsonNodePath.fromString("foo.bar.baz", PathType.JSON_PATH)
     * // Result: segments = ["foo", "bar", "baz"], pathType = JSON_PATH
     *
     * // URI Reference format
     * let uriPath = JsonNodePath.fromString("foo/bar/baz", PathType.URI_REFERENCE)
     * // Result: segments = ["foo", "bar", "baz"], pathType = URI_REFERENCE
     */
    public static func fromString(path: String, pathType: PathType): JsonNodePath {
        let segments = PathUtils.parsePath(pathType, path)
        return JsonNodePath(segments, pathType)
    }

    /**
     * Creates a JsonNodePath from a string by automatically detecting the path type.
     *
     * This method automatically determines the path type based on the string format:
     * - If the string starts with "#", it's treated as a URI fragment and the "#" is removed
     * - If the remaining string starts with "/", it's parsed as JSON Pointer format
     * - Otherwise, it's parsed as URI Reference format
     *
     * @param path the path string to parse
     * @return a new JsonNodePath with the parsed segments and automatically detected path type
     * @throws JsonSchemaException if the path contains invalid syntax for the detected path type
     *
     * @example
     * // JSON Pointer format (starts with /)
     * let pointerPath = JsonNodePath.fromString("/foo/bar/baz")
     * // Result: segments = ["foo", "bar", "baz"], pathType = JSON_POINTER
     *
     * // URI fragment format (starts with #)
     * let fragmentPath = JsonNodePath.fromString("#/foo/bar/baz")
     * // Result: segments = ["foo", "bar", "baz"], pathType = JSON_POINTER
     *
     * // URI Reference format (no leading /)
     * let uriPath = JsonNodePath.fromString("foo/bar/baz")
     * // Result: segments = ["foo", "bar", "baz"], pathType = URI_REFERENCE
     */
    public static func fromString(path: String): JsonNodePath {
        let withoutAnchor = if (path.startsWith("#")) {
            String(path.toRuneArray().slice(1, path.size - 1))
        } else {
            path
        }
        let pathType = if (withoutAnchor.startsWith("/")) {
            PathType.JSON_POINTER
        } else {
            PathType.URI_REFERENCE
        }
        return fromString(withoutAnchor, pathType)
    }

    public func getName(index: Int): String {
        getElement(index)
    }

    public func isNullNode(): Bool {
        return refEq(this, getNullNode())
    }

    private func getNullNode(): JsonNodePath {
        return match (this.pathType) {
            case PathType.JSON_POINTER => NULL_POINTER_ROOT
            case PathType.JSON_PATH => NULL_PATH_ROOT
            case PathType.URI_REFERENCE => NULL_REFERENCE_ROOT
        }
    }
}
