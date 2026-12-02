package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.convert.Parsable
import std.collection.collectString
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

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
    public static let EMPTY_WRAPPER: FCMPString = StringCacheManager.intern(String.empty)
    public static let NULL_POINTER_ROOT: JsonNodePath = JsonNodePath.root(PathType.JsonPointer)
    public static let NULL_PATH_ROOT: JsonNodePath = JsonNodePath.root(PathType.JsonPath)
    public static let NULL_REFERENCE_ROOT: JsonNodePath = JsonNodePath.root(PathType.UriReference)

    private let value: FCMPString
    private let parentPath: ?JsonNodePath
    private let pathType: PathType
    private let depth: Int
    private var toStringValueCache: ?String = None
    private var hashCodeCache: ?Int64 = None
    private var segmentsCache: ?ArrayList<FCMPString> = None

    /**
     * Creates a new JsonNodePath with a value and optional parent.
     *
     * @param value the string value for this path segment
     * @param parent the parent path (None for root)
     * @param pathType the type of path format
     */
    private init(value: FCMPString, parent: ?JsonNodePath, pathType: PathType) {
        this(value, parent, pathType, if (let Some(p) <- parent) {
            p.depth + 1
        } else {
            if (value.value.isEmpty()) {
                0
            } else {
                1
            }
        })
    }

    private init(value: FCMPString, parent: ?JsonNodePath, pathType: PathType, depth: Int) {
        this.value = value
        this.parentPath = parent
        this.pathType = pathType
        this.depth = depth
    }

    /**
     * Returns the number of path segments from the root to this path.
     *
     * Used as an instance nesting depth guard during validation to bound
     * recursion on deeply nested instance documents.
     *
     * @return the nesting depth (root is 0)
     */
    public func getDepth(): Int {
        return depth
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
        return JsonNodePath(EMPTY_WRAPPER, Option<JsonNodePath>.None, pathType)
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
    public func append(segment: FCMPString): JsonNodePath {
        if (segment.value.isEmpty() && this.pathType != PathType.JsonPointer) {
            return this
        }
        return JsonNodePath(segment, this, this.pathType)
    }

    /**
     * @throw IllegalArgumentException if segmentIndex < 0
     */
    public func append(segmentIndex: Int64): JsonNodePath {
        if (segmentIndex < 0) {
            throw IllegalArgumentException("segmentIndex could not be negative: ${segmentIndex}")
        }
        return append(StringCacheManager.intern(segmentIndex.toString()))
    }

    /**
     * Returns the parent path, or root if already at root.
     *
     * This method returns the parent path from the hierarchical structure.
     * If the current path is already at root (has no parent), it returns the null node.
     *
     * @return the parent path, or the null node if already at root
     *
     * @example
     * let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
     * let parent = path.parent()  // "/foo/bar"
     * let grandparent = parent.parent()  // "/foo"
     * let root = grandparent.parent()  // "/"
     */
    public func parent(): JsonNodePath {
        match (this.parentPath) {
            case Option<JsonNodePath>.Some(p) => return p
            case Option<JsonNodePath>.None => return getNullNode()
        }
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
    public func last(): FCMPString {
        return this.value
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
        return this.depth
    }

    /**
     * Returns true if this path is the root.
     *
     * @return true if the path has no parent and empty value, false otherwise
     *
     * @example
     * let root = JsonNodePath.root(PathType.JSON_POINTER)
     * @Assert(root.isRoot(), true)
     *
     * let path = JsonNodePath.fromString("/foo", PathType.JSON_POINTER)
     * @Assert(path.isRoot(), false)
     */
    public func isRoot(): Bool {
        return this.parentPath.isNone()
            || refEq(getNullNode(), this)
            || (this.pathType == PathType.JsonPointer && depth == 1 && this.value == EMPTY_WRAPPER)
    }

    /**
     * Builds the segments list from the hierarchical structure.
     * This method traverses up the parent chain to collect all segments.
     */
    private func buildSegments(): ArrayList<FCMPString> {
        match (this.segmentsCache) {
            case Option<ArrayList<FCMPString>>.Some(cached) => return cached
            case Option<ArrayList<FCMPString>>.None =>
                let segments = ArrayList<FCMPString>()
                var current: ?JsonNodePath = Option<JsonNodePath>.Some(this)
                while (true) {
                    match (current) {
                        case Option<JsonNodePath>.Some(path) =>
                            if (!path.isRoot()) {
                                segments.add(path.value)
                            }
                            current = path.parentPath

                        case Option<JsonNodePath>.None => break
                    }
                }
                // Reverse to get correct order (root to leaf)
                segments.reverse()
                this.segmentsCache = segments
                return segments
        }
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
    public func getElement(index: Int): FCMPString {
        if (index < 0 || index >= this.size()) {
            throw IllegalArgumentException("index could not be negative: ${index}")
        }
        var current: JsonNodePath = this
        while (current.depth > index + 1) {
            current = current.parent()
        }
        return current.value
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
        return Int64.tryParse(getElement(index).value).isSome()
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
        return Int64.tryParse(getElement(index).value)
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
    public func contains(segment: FCMPString): Bool {
        if (Int64.tryParse(segment.value).isSome()) {
            return false
        }
        var current: JsonNodePath = this
        while (current.size() > 0) {
            if (current.value == segment) {
                return true
            }
            current = current.parent()
        }
        return false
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
        if (let Some(cached) <- this.toStringValueCache) {
            return cached
        }
        let result = PathUtils.formatPath(this)
        this.toStringValueCache = result
        return result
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
    // cjlint-ignore -start !G.OPR.01
    public operator func ==(other: JsonNodePath): Bool {
        if (this.pathType != other.pathType || this.hashCode() != other.hashCode()) { // cjlint-ignore !G.EXP.03
            return false
        }
        let thisSegments = toString()
        let otherSegments = other.toString()
        return thisSegments == otherSegments
    }
    // cjlint-ignore -end !G.OPR.01

    /**
     * Hash code.
     *
     * The hash code is computed based on the path type and all segments.
     *
     * @return the hash code for this JsonNodePath
     */
    public func hashCode(): Int64 {
        if (let Some(h) <- hashCodeCache) {
            return h
        }
        var hasher = DefaultHasher(res: this.pathType.hashCode())
        hasher.write(toString().hashCode())
        let h = hasher.finish()
        hashCodeCache = h
        h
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
        let thisSegments = buildSegments()
        let otherSegments = other.buildSegments()
        let minSize = if (thisSegments.size < otherSegments.size) {
            thisSegments.size
        } else {
            otherSegments.size
        }
        for (i in 0..minSize) {
            let cmp = thisSegments[i].value.compare(otherSegments[i].value)
            if (cmp != Ordering.EQ) {
                return cmp
            }
        }
        let diff = thisSegments.size - otherSegments.size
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

        var current = JsonNodePath.root(pathType)
        if (segments.isEmpty()) {
            return current
        }
        for (segment in segments) {
            current = JsonNodePath(segment, current, pathType)
        }
        return current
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
            path[1..]
        } else {
            path
        }
        let pathType = if (withoutAnchor.startsWith("/")) {
            PathType.JsonPointer
        } else {
            PathType.UriReference
        }
        return fromString(withoutAnchor, pathType)
    }

    public func getName(index: Int): FCMPString {
        getElement(index)
    }

    public func isNullNode(): Bool {
        return refEq(this, getNullNode())
    }

    private func getNullNode(): JsonNodePath {
        return match (this.pathType) {
            case PathType.JsonPointer => NULL_POINTER_ROOT
            case PathType.JsonPath => NULL_PATH_ROOT
            case PathType.UriReference => NULL_REFERENCE_ROOT
        }
    }
}
