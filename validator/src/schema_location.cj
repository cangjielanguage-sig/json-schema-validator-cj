package jsonschemavalidator

/**
 * The schema location is the canonical IRI of the schema object plus a JSON
 * Pointer fragment indicating the subschema that produced a result. In contrast
 * with the evaluation path, the schema location MUST NOT include by-reference
 * applicators such as $ref or $dynamicRef.
 */
public class SchemaLocation <: Hashable & Equatable<SchemaLocation> & ToString {
    private let absoluteIri: AbsoluteIri
    private let jsonPointer: JsonNodePath
    private static let JSON_POINTER: JsonNodePath = JsonNodePath.root(PathType.JSON_POINTER)
    private static let ANCHOR: JsonNodePath = JsonNodePath.root(PathType.URI_REFERENCE)
    private var toStringValueCache: ?String = None
    /**
     * Document schema location constant.
     */
    public static let DOCUMENT: SchemaLocation = SchemaLocation(AbsoluteIri.of(String.empty), JsonNodePath.NULL_POINTER_ROOT)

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
        return this.jsonPointer.toString()
    }

    /**
     * Returns the full schema location as an IRI with fragment.
     */
    public func toString(): String {
        if (let Some(cached) <- this.toStringValueCache) {
            return cached
        }
        let frag = this.getFragment()
        let iriString = this.absoluteIri.toString()
        let result = if (this.jsonPointer.isNullNode() && !this.absoluteIri.isNullIri()) {
            iriString
        } else if (this.jsonPointer.getPathType() == PathType.URI_REFERENCE) {
            "${iriString}${frag}"
        } else {
            "${iriString}#${frag}"
        }
        this.toStringValueCache = result
        return result
    }

    /**
     * Returns a new SchemaLocation with the given segment appended to the pointer.
     */
    public func append(segment: String): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.append(segment))
    }

    public func append(index: Int64): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.append(index))
    }

    /**
     * Returns the parent SchemaLocation (removes last segment from pointer).
     */
    public func parent(): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.parent())
    }

    public operator func ==(other: SchemaLocation): Bool {
        // cjlint-ignore -start !G.EXP.03
        return this.absoluteIri == other.absoluteIri && this.jsonPointer == other.jsonPointer
        // cjlint-ignore -end !G.EXP.03
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.absoluteIri.toString())
        hasher.write(this.jsonPointer.toString())
        return hasher.finish()
    }

    /**
     * Returns a new SchemaLocation from an IRI string and a JSON Pointer string.
     */
    public static func of(iri: String, pointer: String): SchemaLocation {
        return SchemaLocation(AbsoluteIri.of(iri), JsonNodePath.fromString(pointer, PathType.JSON_POINTER))
    }

    // cjlint-ignore -start !G.OTH.03
    /**
     * Returns a new SchemaLocation from a single string containing both IRI and fragment (e.g., 'http://example.com/schema#/foo/bar').
     */
    // cjlint-ignore -end !G.OTH.03
    public static func of(iriWithFragment: String): SchemaLocation {
        let iri = PathUtils.removeFragment(iriWithFragment)
        let fragment = PathUtils.extractFragment(iriWithFragment)
        let pathType = if (fragment.isEmpty() || fragment.startsWith("/")) {
            PathType.JSON_POINTER
        } else {
            PathType.URI_REFERENCE
        }
        return SchemaLocation(AbsoluteIri.of(iri), JsonNodePath.fromString(fragment, pathType))
    }

    /**
     * Resolves a reference string (IRI and/or fragment) against this SchemaLocation.
     * If the reference contains a '#', splits into IRI and fragment.
     * If the IRI is relative, resolves it against the current absolute IRI.
     * If the fragment is missing, uses the current fragment.
     * @param absoluteIriReferenceOrFragment the reference string
     * @return the resolved SchemaLocation
     */
    public func resolve(absoluteIriReferenceOrFragment: String): SchemaLocation {
        if ("#" == absoluteIriReferenceOrFragment) {
            return SchemaLocation(this.getAbsoluteIri(), JSON_POINTER)
        }
        let hashIdxOpt = absoluteIriReferenceOrFragment.indexOf('#')
        let (refIri, refFragment) = match (hashIdxOpt) {
            case Option<Int64>.Some(idx) => (absoluteIriReferenceOrFragment[0..idx], absoluteIriReferenceOrFragment[idx + 1..absoluteIriReferenceOrFragment.size])
            case Option<Int64>.None => (absoluteIriReferenceOrFragment, String.empty)
        }
        let resolvedIri = if (refIri.isEmpty()) {
            this.absoluteIri
        } else {
            this.absoluteIri.resolve(refIri)
        }
        let fragment = if (!refFragment.isEmpty()) {
            JsonNodePath.fromString("#${refFragment}")
        } else {
            JSON_POINTER
        }
        return SchemaLocation(resolvedIri, fragment)
    }

    /**
     * Resolves against a absolute IRI reference or fragment.
     *
     * @param schemaLocation                 the parent
     * @param absoluteIriReferenceOrFragment to resolve
     * @return the resolved schema location
     */
    public static func resolveStatic(schemaLocation: SchemaLocation, absoluteIriReferenceOrFragment: String): String {
        if ("#" == absoluteIriReferenceOrFragment) {
            return schemaLocation.getAbsoluteIri().toString() + "#"
        }
        let index = absoluteIriReferenceOrFragment.indexOf('#')
        let (refIri, refFragment) = match (index) {
            case Option<Int64>.Some(idx) => (absoluteIriReferenceOrFragment[0..idx], absoluteIriReferenceOrFragment[idx +
                        1..absoluteIriReferenceOrFragment.size])
            case Option<Int64>.None => (absoluteIriReferenceOrFragment, "")
        }
        let absoluteIri = schemaLocation.getAbsoluteIri()
        let resolved = if (!refIri.isEmpty()) {
            absoluteIri.resolve(refIri).toString()
        } else {
            absoluteIri.toString()
        }
        return "${resolved}#${refFragment}"
    }
}
