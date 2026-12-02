package jsonschemavalidator

import std.deriving.Derive
import std.core.Hashable
import std.core.Comparable

/**
 * Enum representing the type of path used in JSON schema validation.
 * This determines how paths are formatted and interpreted during validation.
 */
@Derive[Hashable, Comparable]
public enum PathType <: ToString {
    | JsonPointer
    | JsonPath
    | UriReference

    /**
     * Gets the prefix used for this path type.
     * @return the prefix
     */
    public func getPrefix(): String {
        match (this) {
            case JsonPointer => return "/"
            case JsonPath => return "$"
            // 对齐上游 PathType.URI_REFERENCE：append 根路径为空时直接拼接裸 token，无前缀；
            // "#" 前缀由 SchemaLocation 层（iri#fragment）负责，不在此处
            case UriReference => return String.empty
        }
    }

    /**
     * Gets the prefix used for this path type.
     * @return the prefix
     */
    public func getRootToken(): String {
        match (this) {
            case JsonPointer => return String.empty
            case JsonPath => return "$"
            case UriReference => return String.empty
        }
    }

    /**
     * Gets the separator used for this path type.
     * @return the separator
     */
    public func getSeparator(): String {
        match (this) {
            case JsonPointer => return "/"
            case JsonPath => return "."
            case UriReference => return "/"
        }
    }

    /**
     * Gets the array start character for this path type.
     * @return the array start character
     */
    public func getArrayStart(): String {
        match (this) {
            case JsonPointer => return "/"
            case JsonPath => return "["
            case UriReference => return "/"
        }
    }

    /**
     * Gets the array end character for this path type.
     * @return the array end character
     */
    public func getArrayEnd(): String {
        match (this) {
            case JsonPointer => return "/"
            case JsonPath => return "]"
            case UriReference => return "/"
        }
    }

    /**
     * Appends a segment to the given path according to the path type.
     * @param path the current path
     * @param segment the segment to append
     * @return the new path
     */
    public func append(path: String, segment: String): String {
        match (this) {
            case JsonPointer | UriReference =>
                if (path.isEmpty() || path == "/") {
                    return "/" + segment
                } else {
                    return path + "/" + segment
                }
            case JsonPath =>
                if (path.isEmpty() || path == "$") {
                    return "$" + segment
                } else {
                    return path + "." + segment
                }
        }
    }

    /**
     * Gets the root path for this path type.
     * @return the root path string
     */
    public func getRoot(): String {
        match (this) {
            case JsonPointer => return String.empty
            case JsonPath => return "$"
            case UriReference => return String.empty
        }
    }

    /**
     * Returns the string representation of this path type.
     * @return the string representation
     */
    public func toString(): String {
        match (this) {
            case JsonPointer => return "JSON_POINTER"
            case JsonPath => return "JSON_PATH"
            case UriReference => return "URI_REFERENCE"
        }
    }
}
