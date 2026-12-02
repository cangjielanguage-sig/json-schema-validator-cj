package jsonschemavalidator

/**
 * The absolute IRI is an IRI without the fragment.
 * <p>
 * absolute-IRI = scheme ":" ihier-part [ "?" iquery ]
 * <p>
 * This does not attempt to validate whether the value really conforms to an
 * absolute IRI format as in earlier drafts the IDs are not defined as such.
 */
public class AbsoluteIri {
    public static let NULL_IRI: AbsoluteIri = AbsoluteIri(String.empty)
    private let value: String
    private var hashCodeCache: ?Int64 = None
    private var toStringValueCache: ?String = None
    /**
     * Constructs a new IRI given the value.
     *
     * @param value String
     */
    public init(value: String) {
        this.value = value
    }

    /**
     * Constructs a new IRI given the value.
     *
     * @param iri the value
     * @return the new absolute IRI
     */
    public static func of(iri: String): AbsoluteIri {
        if (iri.isEmpty()) {
            return NULL_IRI
        }
        return AbsoluteIri(iri)
    }

    /**
     * Constructs a new IRI by parsing the given string and then resolving it
     * against this IRI.
     *
     * @param iri to resolve
     * @return the new absolute IRI
     */
    public func resolve(iri: String): AbsoluteIri {
        return AbsoluteIri(AbsoluteIri.parseAndResolve(this.value, iri))
    }

    /**
     * Gets the scheme of the IRI.
     *
     * @return the scheme
     */
    public func getScheme(): String {
        return AbsoluteIri.parseScheme(this.value)
    }

    /**
     * Returns the scheme and authority components of the IRI.
     *
     * @return the scheme and authority components
     */
    protected func getSchemeAuthority(): String {
        return AbsoluteIri.parseSchemeAuthority(this.value)
    }

    /**
     * Determines if the iri is absolute or relative.
     *
     * @param iri to determine
     * @return true if absolute
     */
    private static func isAbsoluteIri(iri: String): Bool {
        let length = iri.size
        for (x in 0..length) {
            let ch = iri[x]
            if (ch == b':') {
                // if the first segment is relative with a colon it must be a dot path segment
                // ie. ./foo:bar
                return true
            } else if (ch == b'/' || ch == b'?' || ch == b'#') {
                return false
            }
        }
        return false
    }

    /**
     * Constructs a new IRI by parsing the given string and then resolving it
     * against this IRI.
     *
     * @param parent the parent absolute IRI
     * @param iri    to resolve
     * @return the new absolute IRI
     */
    public static func parseAndResolve(parent: String, iri: String): String {
        if (AbsoluteIri.isAbsoluteIri(iri)) {
            // IRI is absolute
            return iri
        } else {
            // IRI is relative to this
            if (parent.isEmpty()) {
                return iri
            }
            if (iri.startsWith("/")) {
                // IRI is relative to this root
                return AbsoluteIri.parseSchemeAuthority(parent) + iri
            } else {
                // IRI is relative to this path
                var base = parent
                let scheme = if (let Some(index) <- parent.indexOf("://")) {
                    index + 3
                } else if (let Some(index) <- parent.indexOf(':')) {
                    index
                } else {
                    0
                }
                base = AbsoluteIri.parent(base, scheme)

                let iriParts = iri.split("/")
                for (x in 0..iriParts.size) {
                    if (iriParts[x] == "..") {
                        base = AbsoluteIri.parent(base, scheme)
                    } else if (iriParts[x] == "." || iriParts[x].isEmpty()) {
                    // skip
                    } else {
                        if (base.endsWith(":")) {
                            if (parent.size > base.size && parent[base.size] == b'/') {
                                base = base + "/" + iriParts[x]
                            } else {
                                base = base + iriParts[x]
                            }
                        } else {
                            base = base + "/" + iriParts[x]
                        }
                    }
                }
                if (iri.endsWith("/")) {
                    base = base + "/"
                }
                return base
            }
        }
    }

    protected static func parent(iri: String, scheme: Int64): String {
        let slashIndex = iri.lastIndexOf('/')
        let slash = match (slashIndex) {
            case Some(index) => index
            case None =>
                let colonIndex = iri.lastIndexOf(':')
                match (colonIndex) {
                    case Some(index) => index + 1
                    case None => -1
                }
        }
        if (slash != -1 && slash > scheme) {
            return iri[0..slash]
        }
        return iri
    }

    /**
     * Returns the scheme and authority components of the IRI.
     *
     * @param iri to parse
     * @return the scheme and authority components
     */
    protected static func parseSchemeAuthority(iri: String): String {
        if (iri.isEmpty()) {
            return String.empty
        }
        // iri refers to root
        let schemeIndex = iri.indexOf("://")
        let start = match (schemeIndex) {
            case Some(index) => index + 3
            case None => 0
        }

        let slashIndex = iri.indexOf('/', start)
        match (slashIndex) {
            case Some(index) => return iri[0..index]
            case None => return iri
        }
    }

    /**
     * Returns the scheme of the IRI.
     *
     * @param iri to parse
     * @return the scheme
     */
    public static func parseScheme(iri: String): String {
        if (iri.isEmpty()) {
            return String.empty
        }
        // iri refers to root
        let colonIndex = iri.indexOf(':')
        match (colonIndex) {
            case Some(index) => return iri[0..index]
            case None => return String.empty
        }
    }

    public func toString(): String {
        if (let Some(cached) <- toStringValueCache) {
            return cached
        }
        toStringValueCache = this.value
        return this.value
    }

    public func hashCode(): Int64 {
        if (let Some(cached) <- this.hashCodeCache) {
            return cached
        }
        let hashcode = this.value.hashCode()
        this.hashCodeCache = hashcode
        hashcode
    }

    public operator func ==(other: AbsoluteIri): Bool {
        if (this.hashCode() != other.hashCode()) {
            return false
        }
        return this.value == other.value
    }

    public operator func !=(other: AbsoluteIri): Bool {
        return this.value != other.value
    }

    public func isNullIri(): Bool {
        return refEq(this, NULL_IRI)
    }
}
