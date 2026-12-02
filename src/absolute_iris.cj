package jsonschemavalidator

import stdx.encoding.url.Form
import stdx.encoding.url
import jsonschemavalidator.utils.IDN
import jsonschemavalidator.utils.UrlUtils
import jsonschemavalidator.utils.reversedRunes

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
    public static func toUri(iri: AbsoluteIri): String {
        let iriString: String = iri.toString()
        if (iriString.isAscii()) {
            if (let Some(index) <- iriString.indexOf("?")) {
                let rest = iriString[0..index + 1]
                let query = iriString[index + 1..iriString.size]
                let result = StringBuilder(rest)
                handleQuery(result, query)
                return result.toString()
            } else {
                return iriString
            }
        }

        // scheme://authority/path?query
        if (let Some(schemeStart) <- iriString.indexOf("://")) {
            let scheme = iriString[0..schemeStart]
            let rest = iriString[schemeStart + 3..iriString.size]
            if (scheme.size == 0 || rest.size == 0) {
                return iriString
            }

            // authority (domain) + path + query
            var authority = rest
            var pathAndQuery = String.empty
            if (let Some(idx) <- rest.indexOf("/")) {
                authority = rest[0..idx]
                pathAndQuery = rest[idx..rest.size]
            }
            if (authority.size == 0) {
                return iriString
            }

            // path + query
            var path = String.empty
            var query = String.empty
            if (pathAndQuery.size > 0) {
                if (let Some(idx) <- pathAndQuery.indexOf("?")) {
                    path = pathAndQuery[0..idx]
                    if (idx + 1 < pathAndQuery.size) {
                        query = pathAndQuery[idx + 1..pathAndQuery.size]
                    }
                } else {
                    path = pathAndQuery
                }
            }

            return buildUri(scheme, authority, path, query)
        }
        iriString
    }

    /**
     * Builds URI from components with proper encoding
     */
    private static func buildUri(scheme: String, authority: String, path: String, query: String): String {
        let result = StringBuilder()
        result.append(scheme)
        result.append("://")
        result.append(IDN.toASCII(authority))
        if (path.size > 0) {
            let pathSegments = path.split("/")
            if (path.startsWith("/")) {
                result.append("/")
            }
            // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
            // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/85 // cjlint-ignore !G.OTH.03 documentation link
            // Cangjie: cjlint generates misleading warning for the variable before the for loop
            var isFirst = true // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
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
            let reversed = reversedRunes(value)
            match (reversed.next()) {
                case Option<Rune>.Some(lastChar) =>
                    if (lastChar == r'\u{002E}' || lastChar == r'\u{3002}' || lastChar == r'\u{FF0E}' || lastChar ==
                        r'\u{FF61}') {
                        return ascii + "."
                    }
                case Option<Rune>.None => ()
            }
            return ascii
        } catch (_: Exception) {
            return value
        }
    }

    private static let IDN_TOASCII_PRESERVES_TRAILING_DOTS = keepsTrailingDot()

    private static func keepsTrailingDot(): Bool {
        let input = "a."
        return input == IDN.toASCII(input)
    }
}
