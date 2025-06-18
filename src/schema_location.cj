package json_schema_validator

// cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

/**
 * The schema location is the canonical IRI of the schema object plus a JSON
 * Pointer fragment indicating the subschema that produced a result. In contrast
 * with the evaluation path, the schema location MUST NOT include by-reference
 * applicators such as $ref or $dynamicRef.
 */
public class SchemaLocation {
    private let absoluteIri: AbsoluteIri
    private let jsonPointer: JsonNodePath
    private static let EMPTY_DOCUMENT_LOCATION: SchemaLocation = SchemaLocation(AbsoluteIri.of(""),
        JsonNodePath.root(PathType.JSON_POINTER))

    public init(absoluteIri: AbsoluteIri, jsonPointer: JsonNodePath) {
        this.absoluteIri = absoluteIri
        this.jsonPointer = jsonPointer
    }

    /**
     * Returns the canonical IRI (without fragment).
     */
    public func getAbsoluteIri(): AbsoluteIri {
        return this.absoluteIri
    }

    /**
     * Returns the JSON Pointer fragment.
     */
    public func getJsonPointer(): JsonNodePath {
        return this.jsonPointer
    }

    /**
     * Returns the fragment as a string (without leading '#').
     */
    public func getFragment(): String {
        let pointerStr = this.jsonPointer.toString(PathType.JSON_POINTER)
        if (pointerStr.isEmpty()) {
            return "/"
        } else if (pointerStr.startsWith("/")) {
            return pointerStr
        } else {
            return "/" + pointerStr
        }
    }

    /**
     * Returns the full schema location as an IRI with fragment.
     */
    public func toString(): String {
        let frag = this.getFragment()
        if (frag == "/") {
            return this.absoluteIri.toString()
        } else {
            return this.absoluteIri.toString() + "#" + frag
        }
    }

    /**
     * Returns a new SchemaLocation with the given segment appended to the pointer.
     */
    public func append(segment: String): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.append(segment))
    }

    /**
     * Returns the parent SchemaLocation (removes last segment from pointer).
     */
    public func parent(): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.parent())
    }

    public operator func ==(other: SchemaLocation): Bool {
        return this.absoluteIri == other.absoluteIri && this.jsonPointer == other.jsonPointer
    }

    public func hashCode(): Int64 {
        return 31 * 17 + this.absoluteIri.hashCode() + this.jsonPointer.hashCode()
    }

    /**
     * Returns a new SchemaLocation from an IRI string and a JSON Pointer string.
     */
    public static func of(iri: String, pointer: String): SchemaLocation {
        return SchemaLocation(AbsoluteIri.of(iri), JsonNodePath.fromString(pointer, PathType.JSON_POINTER))
    }

    /**
     * Returns a new SchemaLocation from a single string containing both IRI and fragment (e.g., 'http://example.com/schema#/foo/bar').
     */
    public static func of(iriWithFragment: String): SchemaLocation {
        let iri = PathUtils.removeFragment(iriWithFragment)
        let fragment = PathUtils.extractFragment(iriWithFragment)
        let pointer = if (fragment.isEmpty()) {
            "/"
        } else if (fragment.startsWith("/")) {
            fragment
        } else {
            "/" + fragment
        }
        return SchemaLocation(AbsoluteIri.of(iri), JsonNodePath.fromString(pointer, PathType.JSON_POINTER))
    }

    /**
     * Resolves a reference string (IRI and/or fragment) against this SchemaLocation.
     * If the reference contains a '#', splits into IRI and fragment.
     * If the IRI is relative, resolves it against the current absolute IRI.
     * If the fragment is missing, uses the current fragment.
     * @param ref the reference string
     * @return the resolved SchemaLocation
     */
    public func resolve(ref: String): SchemaLocation {
        let hashIdxOpt = ref.indexOf('#')
        let (refIri, refFragment) = match (hashIdxOpt) {
            case Option<Int64>.Some(idx) => (String(ref.toRuneArray().slice(0, idx)), String(
                    ref.toRuneArray().slice(idx + 1, ref.size - idx - 1)))
            case Option<Int64>.None => (ref, "")
        }
        let resolvedIri = if (refIri.isEmpty()) {
            this.absoluteIri
        } else {
            this.absoluteIri.resolve(refIri)
        }
        let fragment = if (!refFragment.isEmpty()) {
            refFragment
        } else {
            this.getFragment()
        }
        let pointer = if (fragment.isEmpty()) {
            "/"
        } else if (fragment.startsWith("/")) {
            fragment
        } else {
            "/" + fragment
        }
        return SchemaLocation(resolvedIri, JsonNodePath.fromString(pointer, PathType.JSON_POINTER))
    }
}

// cjlint-ignore -end
