package jsonschemavalidator

import std.unicode.UnicodeStringExtension
import std.collection.List
import std.collection.ArrayList
import std.core.StringBuilder
import std.collection.forEach
import stdx.encoding.url.URL
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

/**
 * Utility class for formatting and parsing paths according to different path types.
 */
public class PathUtils {

    /**
     * Formats a list of path segments into a path string according to the path type.
     *
     * @param path the path to format
     * @return the formatted path
     */
    public static func formatPath(path: JsonNodePath): String {
        let pathType = path.getPathType()
        let result = StringBuilder(pathType.getRootToken())
        // cjlint-ignore -start !G.VAR.02
        var idx = 0
        let segments = ArrayList<JsonNodePath>(path.size())
        var current = path
        while (current.size() > 0) {
            segments.add(current)
            current = current.parent()
        }
        segments.reverse()

        // cjlint-ignore -end !G.VAR.02
        for (segment in segments) {
            if (isNumeric(segment.last().value)) {
                result.append(pathType.getArrayStart())
                result.append(segment.last().value)
                if (pathType == PathType.JsonPath) {
                    result.append(pathType.getArrayEnd())
                }
            } else {
                if (idx == 0 && pathType == PathType.UriReference) {
                    // 对齐上游 URI_REFERENCE append：根路径为空时首段直接拼接，不加前缀/分隔符
                } else if (idx == 0 && pathType != PathType.JsonPath) {
                    result.append(pathType.getPrefix())
                } else {
                    result.append(pathType.getSeparator())
                }
                result.append(escapeSegment(pathType, segment.last()))
            }
            idx++
        }
        return result.toString()
    }

    /**
     * Parses a path string into a list of segments according to the path type.
     *
     * @param pathType the type of path to parse
     * @param path the path string
     * @return the list of path segments
     * @throws JsonSchemaException if the path contains an invalid array index
     */
    public static func parsePath(pathType: PathType, path: String): ArrayList<FCMPString> {
        if (path.isEmpty() || path == pathType.getPrefix()) {
            return ArrayList<FCMPString>()
        }
        let pathWithoutPrefix = if (path.startsWith(pathType.getPrefix())) {
            path[pathType.getPrefix().size..]
        } else {
            path
        }

        let segments = ArrayList<FCMPString>()
        let parts: Array<String> = pathWithoutPrefix.split(pathType.getSeparator())
        for (part in parts) {
            if (part.trim().isEmpty() || part == pathType.getPrefix()) {
                continue
            }
            if (pathType.getArrayStart() == pathType.getSeparator()) {
                segments.add(unescapeSegment(pathType, part))
            } else {
                let arrayStartIdx = part.indexOf(pathType.getArrayStart()) ?? -1
                let arrayEndIdx = part.indexOf(pathType.getArrayEnd()) ?? -1
                if (arrayStartIdx < 0 && arrayEndIdx < 0) {
                    segments.add(unescapeSegment(pathType, part))
                    continue
                }
                if (arrayStartIdx > arrayEndIdx) {
                    throw JsonSchemaException("Invalid array index: ${path}")
                }
                if (arrayStartIdx < 0 && arrayEndIdx >= 0) {
                    throw JsonSchemaException("Missing start array index: ${path}")
                }
                if (arrayStartIdx >= 0 && arrayEndIdx < 0) {
                    throw JsonSchemaException("Missing end array index: ${path}")
                }
                segments.add(unescapeSegment(pathType, part[0..arrayStartIdx]))
                let numericIdx = part[(arrayStartIdx + 1)..arrayEndIdx]
                if (!isNumeric(numericIdx)) {
                    throw JsonSchemaException("Invalid array index: ${path}")
                }
                segments.add(StringCacheManager.intern(numericIdx))
            }
        }
        return segments
    }

    private static func escapeSegment(pathType: PathType, segment: FCMPString): String {
        match (pathType) {
            case PathType.JsonPointer => return escapePointer(segment.value)
            case PathType.JsonPath => return escapePath(segment.value)
            case PathType.UriReference => return escapeSchema(segment.value)
        }
    }

    private static func unescapeSegment(pathType: PathType, segment: String): FCMPString {
        match (pathType) {
            case PathType.JsonPointer => return unescapePointer(segment)
            case PathType.JsonPath => return unescapePath(segment)
            case PathType.UriReference => return unescapeSchema(segment)
        }
    }

    private static func escapePointer(segment: String): String {
        return segment.replace("~", "~0").replace("/", "~1")
    }

    private static func unescapePointer(segment: String): FCMPString {
        let replacement = segment.replace("~1", "/").replace("~0", "~")
        if (replacement.contains("%")) {
            // there is no built in function to decode url. This a workaround
            return StringCacheManager.intern(URL.parse("http://host/${replacement}").path[1..])
        }
        return StringCacheManager.intern(replacement)
    }

    private static func escapePath(segment: String): String {
        return segment.replace(".", "\\.").replace("[", "\\[").replace("]", "\\]")
    }

    private static func unescapePath(segment: String): FCMPString {
        let replacement = segment.replace("\\.", ".").replace("\\[", "[").replace("\\]", "]")
        return StringCacheManager.intern(replacement)
    }

    private static func escapeSchema(segment: String): String {
        return segment.replace("~", "~0").replace("/", "~1").replace("%", "~2")
    }

    private static func unescapeSchema(segment: String): FCMPString {
        let replacement = segment.replace("~2", "%").replace("~1", "/").replace("~0", "~")
        return StringCacheManager.intern(replacement)
    }

    private static func isNumeric(str: String): Bool {
        for (i in 0..str.size) {
            let c = str[i]
            if (c < b'0' || c > b'9') {
                return false
            }
        }
        return true
    }

    /**
     * Extracts the fragment from an IRI (the part after '#'), or returns an empty string if none.
     */
    public static func extractFragment(iri: String): String {
        let idx = iri.indexOf('#')
        match (idx) {
            case Option<Int64>.Some(i) => return iri[(i + 1)..iri.size]
            case Option<Int64>.None => return String.empty
        }
    }

    /**
     * Removes the fragment from an IRI, returning the IRI up to (but not including) '#'.
     */
    public static func removeFragment(iri: String): String {
        let idx = iri.indexOf('#')
        match (idx) {
            case Option<Int64>.Some(i) => return iri[0..i]
            case Option<Int64>.None => return iri
        }
    }

    /**
     * Joins an IRI and a fragment (without leading '#').
     */
    public static func joinFragment(iri: String, fragment: String): String {
        if (fragment.isEmpty()) {
            return iri
        }
        return removeFragment(iri) + "#" + fragment
    }

    /**
     * Returns true if the IRI contains a fragment.
     */
    public static func isFragment(iri: String): Bool {
        return iri.indexOf('#').isSome()
    }

    /**
     * Converts a fragment string (with or without leading '#') to a JSON Pointer string.
     */
    public static func fragmentToPointer(fragment: String): String {
        if (fragment.isEmpty()) {
            return "/"
        }
        if (fragment.startsWith("#")) {
            return fragment[1..]
        }
        return fragment
    }

    /**
     * Converts a JSON Pointer string to a fragment (with leading '#').
     */
    public static func pointerToFragment(pointer: String): String {
        if (pointer.isEmpty()) {
            return "#/"
        }
        if (pointer.startsWith("/")) {
            return "#" + pointer
        }
        return "#/" + pointer
    }

    /**
     * Appends a segment to a fragment (as JSON Pointer).
     */
    public static func appendFragment(fragment: String, segment: String): String {
        let pointer = fragmentToPointer(fragment)
        if (pointer == "/") {
            return pointer + segment
        }
        return pointer + "/" + segment
    }

    /**
     * Gets the parent fragment (as JSON Pointer).
     */
    public static func parentFragment(fragment: String): String {
        let pointer = fragmentToPointer(fragment)
        if (pointer == "/" || pointer.isEmpty()) {
            return pointer
        }
        let lastSlash = pointer.lastIndexOf('/')
        match (lastSlash) {
            case Option<Int64>.Some(idx) =>
                if (idx == 0) {
                    return "/"
                }
                return pointer[0..idx]
            case Option<Int64>.None => return "/"
        }
    }

    /**
     * Checks if the fragment is the root.
     */
    public static func isRootFragment(fragment: String): Bool {
        let pointer = fragmentToPointer(fragment)
        return pointer == "/" || pointer.isEmpty()
    }

    /**
     * Returns true if the given fragment is a valid JSON Pointer fragment (starts with '/' or is empty).
     */
    public static func isJsonPointerFragment(fragment: String): Bool {
        return fragment.startsWith("#/")
    }

    /**
     * Returns true if the given fragment is a document fragment (empty, '#' or '#/').
     */
    public static func isDocumentFragment(fragment: String): Bool {
        return fragment == "#"
    }

    /**
     * Returns true if the given fragment is an anchor fragment (starts with '#' but is not just '#', '#/', or empty).
     */
    public static func isAnchorFragment(fragment: String): Bool {
        return fragment.startsWith("#") && fragment != "#" && fragment != "#/" && !fragment.isEmpty()
    }

    // cjlint-ignore -start !G.OTH.03 documentation example
    /**
     * Returns the string from start until '#' or the original string if '#' is not found.
     * This method extracts the path portion of a URI, removing any fragment identifier.
     *
     * @param uri the URI string to process
     * @return the part before '#' or the original string if no '#' is found
     *
     * @example
     * PathUtils.extractPath("http://example.com/schema#/foo/bar") // returns "http://example.com/schema"
     * PathUtils.extractPath("http://example.com/schema") // returns "http://example.com/schema"
     * PathUtils.extractPath("#fragment") // returns ""
     * PathUtils.extractPath("") // returns ""
     */
    // cjlint-ignore -end !G.OTH.03
    public static func extractPath(uri: String): String {
        let idx = uri.indexOf('#')
        match (idx) {
            case Option<Int64>.Some(i) => return uri[0..i]
            case Option<Int64>.None => return uri
        }
    }
}
