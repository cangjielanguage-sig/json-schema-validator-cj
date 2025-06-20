package jsonschemavalidator

import stdx.encoding.url.Form
import stdx.encoding.url

/**
 * Utility functions for AbsoluteIri.
 */
public class AbsoluteIris {
    private static func handleQuery(result: StringBuilder, query: String) {
        let queryParts = query.split("&")
        for (y in 0..queryParts.size) {
            let queryPart = queryParts[y]
            let nameValue = queryPart.split("=")

            // Encode the name part
            result.append(UrlUtils.encode(nameValue[0]))

            // If there's a value part, add = and encode the value
            if (nameValue.size == 2) {
                result.append("=")
                result.append(UrlUtils.encode(nameValue[1]))
            }

            // Add & separator between parameters (but not after the last one)
            if (y != queryParts.size - 1) {
                result.append("&")
            }
        }
    }

    /**
     * Converts IRI to URI with proper encoding
     */
    // cjlint-ignore -start !G.FUN.01
    public static func toUri(iri: AbsoluteIri): String {
        let iriString: String = iri.toString()
        if (iriString.isAscii()) {
            let index = iriString.indexOf("?")
            if (!index.isSome()) {
                return iriString
            }
            let idx = index.getOrThrow()
            let rest = iriString[0..idx + 1]
            let query = iriString[idx + 1..iriString.size]
            let result = StringBuilder(rest)
            handleQuery(result, query)
            return result.toString()
        }

        // scheme://authority/path?query
        let schemeIdx = iriString.indexOf("://")
        if (!schemeIdx.isSome()) {
            return iriString
        }
        let schemeStart = schemeIdx.getOrThrow()
        let scheme = iriString[0..schemeStart]
        let rest = iriString[schemeStart + 3..iriString.size]
        if (scheme.size == 0 || rest.size == 0) {
            return iriString
        }

        // authority (domain) + path + query
        let slashIdx = rest.indexOf("/")
        var authority = rest
        var pathAndQuery = ""
        if (slashIdx.isSome()) {
            let idx = slashIdx.getOrThrow()
            authority = rest[0..idx]
            pathAndQuery = rest[idx..rest.size]
        }
        if (authority.size == 0) {
            return iriString
        }

        // path + query
        var path = ""
        var query = ""
        if (pathAndQuery.size > 0) {
            let queryIdx = pathAndQuery.indexOf("?")
            if (queryIdx.isSome()) {
                let idx = queryIdx.getOrThrow()
                path = pathAndQuery[0..idx]
                if (idx + 1 < pathAndQuery.size) {
                    query = pathAndQuery[idx + 1..pathAndQuery.size]
                }
            } else {
                path = pathAndQuery
            }
        }

        let result = StringBuilder()
        result.append(scheme)
        result.append("://")
        result.append(IDN.toASCII(authority))
        if (path.size > 0) {
            let pathSegments = path.split("/")
            if (path.startsWith("/")) {
                result.append("/")
            }
            // cjlint-ignore -start !G.VAR.02
            var isFirst = true
            // cjlint-ignore -end !G.VAR.02
            for (i in 0..pathSegments.size) {
                if (pathSegments[i].size > 0) {
                    if (!isFirst) {
                        result.append("/")
                    }
                    result.append(UrlUtils.encode(pathSegments[i]))
                    isFirst = false
                }
            }
            if (path.endsWith("/") && !result.toString().endsWith("/")) {
                result.append("/")
            }
        }
        if (query.size > 0) {
            result.append("?")
            handleQuery(result, query)
        }
        return result.toString()
    }
    // cjlint-ignore -end !G.FUN.01

    /**
     * Converts Unicode domain to ASCII (Punycode)
     */
    private static func unicodeToASCII(s: String): String {
        return Punycode.encode(s)
    }

    static func unicodeToAscii(value: String): String {
        try {
            let ascii = IDN.toASCII(value)
            if (IDN_TOASCII_PRESERVES_TRAILING_DOTS) {
                return ascii
            }

            let size = value.size

            if (size == 0) { // check there is a last character
                return value
            }

            // RFC3490 3.1. 1)
            // Whenever dots are used as label separators, the following
            // characters MUST be recognized as dots: U+002E (full stop), U+3002
            // (ideographic full stop), U+FF0E (fullwidth full stop), U+FF61
            // (halfwidth ideographic full stop).
            let lastChar = value.toRuneArray()[size - 1]
            if (lastChar == r'\u{002E}' || lastChar == r'\u{3002}' || lastChar == r'\u{FF0E}' || lastChar == r'\u{FF61}') {
                return ascii + "."
            }
            return ascii
        } catch (e: Exception) {
            return value
        }
    }

    private static let IDN_TOASCII_PRESERVES_TRAILING_DOTS = keepsTrailingDot()

    private static func keepsTrailingDot(): Bool {
        let input = "a."
        return input == IDN.toASCII(input)
    }
}
