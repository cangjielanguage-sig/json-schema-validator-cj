package jsonschemavalidator.schema

/**
 * Enum representing the type of path used in JSON schema validation.
 * This determines how paths are formatted and interpreted during validation.
 * TODO get rid of LEGACY
 */
public enum PathType <: ToString {
    | JSON_POINTER
    | JSON_PATH
    | LEGACY
    | URI_REFERENCE

    /**
     * Gets the prefix used for this path type.
     * @return the prefix
     */
    public func getPrefix(): String {
        match (this) {
            case JSON_POINTER => return "/"
            case JSON_PATH => return "$"
            case LEGACY => return ""
            case URI_REFERENCE => return "#"
        }
    }

    /**
     * Gets the separator used for this path type.
     * @return the separator
     */
    public func getSeparator(): String {
        match (this) {
            case JSON_POINTER => return "/"
            case JSON_PATH => return "."
            case LEGACY => return "."
            case URI_REFERENCE => return "/"
        }
    }

    /**
     * Gets the array start character for this path type.
     * @return the array start character
     */
    public func getArrayStart(): String {
        match (this) {
            case JSON_POINTER => return "/"
            case JSON_PATH => return "["
            case LEGACY => return "["
            case URI_REFERENCE => return "/"
        }
    }

    /**
     * Gets the array end character for this path type.
     * @return the array end character
     */
    public func getArrayEnd(): String {
        match (this) {
            case JSON_POINTER => return "/"
            case JSON_PATH => return "]"
            case LEGACY => return "]"
            case URI_REFERENCE => return "/"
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
            case JSON_POINTER | URI_REFERENCE =>
                if (path.isEmpty() || path == "/") {
                    return "/" + segment
                } else {
                    return path + "/" + segment
                }
            case JSON_PATH | LEGACY =>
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
            case JSON_POINTER | URI_REFERENCE => return "/"
            case JSON_PATH | LEGACY => return "$"
        }
    }

    /**
     * Returns the string representation of this path type.
     * @return the string representation
     */
    public func toString(): String {
        match (this) {
            case JSON_POINTER => return "JSON_POINTER"
            case JSON_PATH => return "JSON_PATH"
            case LEGACY => return "LEGACY"
            case URI_REFERENCE => return "URI_REFERENCE"
        }
    }

    /**
     * Equality operator for PathType.
     */
    public operator func ==(right: PathType): Bool {
        return this.toString() == right.toString()
    }
}
