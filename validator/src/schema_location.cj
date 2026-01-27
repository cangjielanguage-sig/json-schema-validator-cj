package jsonschemavalidator

import stdx.FCMPString

/**
 * @brief Represents the location/URI of a schema.
 *
 * The schema location is the canonical IRI of the schema object plus a JSON
 * Pointer fragment indicating the subschema that produced a result. In contrast
 * with the evaluation path, the schema location MUST NOT include by-reference
 * applicators such as $ref or $dynamicRef.
 *
 * @see JsonSchema
 * @see AbsoluteIri
 * @see JsonNodePath
 */
public class SchemaLocation <: Hashable & Equatable<SchemaLocation> & ToString {
    private let absoluteIri: AbsoluteIri
    private let jsonPointer: JsonNodePath
    private static let JSON_POINTER: JsonNodePath = JsonNodePath.root(PathType.JsonPointer)
    private var toStringValueCache: ?String = None
    private var hashCodeCache: ?Int64 = None
    /**
     * Document schema location constant.
     */
    public static let DOCUMENT: SchemaLocation = SchemaLocation(AbsoluteIri.of(String.empty),
        JsonNodePath.NULL_POINTER_ROOT)

    /**
     * @brief Creates a new SchemaLocation with the given absolute IRI and JSON pointer.
     * @param absoluteIri the absolute IRI for the schema location
     * @param jsonPointer the JSON pointer fragment
     */
    public init(absoluteIri: AbsoluteIri, jsonPointer: JsonNodePath) {
        this.absoluteIri = absoluteIri
        this.jsonPointer = jsonPointer
    }

    /**
     * @brief Returns the canonical IRI (without fragment).
     * @return the absolute IRI of this schema location
     */
    public func getAbsoluteIri(): AbsoluteIri {
        return this.absoluteIri
    }

    /**
     * @brief Returns the JSON Pointer fragment.
     * @return the JSON pointer fragment of this schema location
     */
    public func getJsonPointer(): JsonNodePath {
        return this.jsonPointer
    }

    /**
     * @brief Returns the fragment as a string (without leading '#').
     * @return the fragment string representation
     */
    public func getFragment(): String {
        return this.jsonPointer.toString()
    }

    /**
     * @brief Returns the full schema location as an IRI with fragment.
     * @return the complete schema location as a string
     */
    public func toString(): String {
        if (let Some(cached) <- this.toStringValueCache) {
            return cached
        }
        let frag = this.getFragment()
        let iriString = this.absoluteIri.toString()
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" opeartions reduces code readability.
        let result = if (this.jsonPointer.isNullNode() && !this.absoluteIri.isNullIri()) { // cjlint-ignore !G.EXP.03
            iriString
        } else if (this.jsonPointer.getPathType() == PathType.UriReference) {
            "${iriString}${frag}"
        } else {
            "${iriString}#${frag}"
        }
        this.toStringValueCache = result
        return result
    }

    /**
     * @brief Returns a new SchemaLocation with the given segment appended to the pointer.
     * @param segment the string segment to append to the JSON pointer
     * @return a new SchemaLocation with the appended segment
     */
    public func append(segment: FCMPString): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.append(segment))
    }

    /**
     * @brief Returns a new SchemaLocation with the given index appended to the pointer.
     * @param index the array index to append to the JSON pointer
     * @return a new SchemaLocation with the appended index
     */
    public func append(index: Int64): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.append(index))
    }

    /**
     * @brief Returns the parent SchemaLocation (removes last segment from pointer).
     * @return a new SchemaLocation representing the parent location
     */
    public func parent(): SchemaLocation {
        return SchemaLocation(this.absoluteIri, this.jsonPointer.parent())
    }

    /**
     * @brief Compares this SchemaLocation with another for equality.
     * @param other the other SchemaLocation to compare with
     * @return true if both absolute IRI and JSON pointer are equal, false otherwise
     */
    public operator func ==(other: SchemaLocation): Bool {
        if (this.hashCode() != other.hashCode()) {
            return false
        }
        // cjlint-ignore -start !G.EXP.03
        return this.absoluteIri == other.absoluteIri && this.jsonPointer == other.jsonPointer
        // cjlint-ignore -end !G.EXP.03
    }

    /**
     * @brief Computes the hash code for this SchemaLocation.
     * @return the hash code based on absolute IRI and JSON pointer
     */
    public func hashCode(): Int64 {
        if (let Some(cached) <- this.hashCodeCache) {
            return cached
        }
        var hasher = DefaultHasher()
        hasher.write(this.absoluteIri.toString())
        hasher.write(this.jsonPointer.toString())
        let hashcode = hasher.finish()
        this.hashCodeCache = hashcode
        hashcode
    }

    /**
     * @brief Returns a new SchemaLocation from an IRI string and a JSON Pointer string.
     * @param iri the IRI string for the schema location
     * @param pointer the JSON pointer string
     * @return a new SchemaLocation instance
     */
    public static func of(iri: String, pointer: String): SchemaLocation {
        return SchemaLocation(AbsoluteIri.of(iri), JsonNodePath.fromString(pointer, PathType.JsonPointer))
    }

    // cjlint-ignore -start !G.OTH.03
    /**
     * @brief Returns a new SchemaLocation from a single string containing both IRI and fragment.
     * @param iriWithFragment the complete IRI string with fragment (e.g., 'http://example.com/schema#/foo/bar')
     * @return a new SchemaLocation instance parsed from the input string
     */
    // cjlint-ignore -end !G.OTH.03
    public static func of(iriWithFragment: String): SchemaLocation {
        let iri = PathUtils.removeFragment(iriWithFragment)
        let fragment = PathUtils.extractFragment(iriWithFragment)
        let pathType = if (fragment.isEmpty() || fragment.startsWith("/")) {
            PathType.JsonPointer
        } else {
            PathType.UriReference
        }
        return SchemaLocation(AbsoluteIri.of(iri), JsonNodePath.fromString(fragment, pathType))
    }

    /**
     * @brief Resolves a reference string (IRI and/or fragment) against this SchemaLocation.
     *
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
            case Option<Int64>.Some(idx) => (absoluteIriReferenceOrFragment[0..idx], absoluteIriReferenceOrFragment[idx +
                        1..absoluteIriReferenceOrFragment.size])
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
     * @brief Resolves against a absolute IRI reference or fragment.
     *
     * @param schemaLocation the location to resolve against
     * @param absoluteIriReferenceOrFragment to resolve
     * @return the resolved schema location as a string
     */
    public static func resolveStatic(schemaLocation: SchemaLocation, absoluteIriReferenceOrFragment: String): String {
        if ("#" == absoluteIriReferenceOrFragment) {
            return schemaLocation.getAbsoluteIri().toString() + "#"
        }
        let index = absoluteIriReferenceOrFragment.indexOf('#')
        // cjlint-ignore -start !G.VAR.02
        let (refIri, refFragment) = match (index) {
            // cjlint-ignore -end !G.VAR.02
            case Option<Int64>.Some(idx) => (absoluteIriReferenceOrFragment[0..idx], absoluteIriReferenceOrFragment[idx +
                        1..absoluteIriReferenceOrFragment.size])
            case Option<Int64>.None => (absoluteIriReferenceOrFragment, String.empty)
        }
        let absoluteIri = schemaLocation.getAbsoluteIri()
        // cjlint-ignore -start !G.VAR.02
        let resolved = if (!refIri.isEmpty()) {
            absoluteIri.resolve(refIri).toString()
        } else {
            absoluteIri.toString()
        }
        // cjlint-ignore -end !G.VAR.02
        return "${resolved}#${refFragment}"
    }
}
