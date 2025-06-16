package jsonschemavalidator.schema

import stdx.encoding.hex.*
import stdx.encoding.url.Form
import stdx.encoding.url

/**
 * Utility functions for AbsoluteIri.
 */
public class AbsoluteIris {

    /**
     * URL-encodes a string for use in URI path segments
     */
    private static func toHex(b: Int64): String {
        let hexChars = "0123456789ABCDEF"
        let high = (b >> 4) & 0x0F
        let low = b & 0x0F
        let result = StringBuilder()
        result.append(String(hexChars.toRuneArray()[high]))
        result.append(String(hexChars.toRuneArray()[low]))
        return result.toString()
    }

    /**
     * URL encodes a string, preserving the equals sign in query strings
     */
    private static func urlEncode(input: String): String {
        let result = StringBuilder()
        let runes = input.toRuneArray()

        for (i in 0..runes.size) {
            let rune = runes[i]
            let code = UInt32(rune)

            if (code == UInt32(b'=')) {
                result.append("=")
            } else if (code == UInt32(b'[')) {
                result.append("%5B")
            } else if (code == UInt32(b']')) {
                result.append("%5D")
            } else if (code == UInt32(b'&')) {
                result.append("%26")
            } else if (code == UInt32(b'+')) {
                result.append("%2B")
            } else if (code == UInt32(b' ')) {
                result.append("%20")
            } else if (code == UInt32(b'#')) {
                result.append("%23")
            } else if (code == UInt32(b'%')) {
                result.append("%25")
            } else if (code == UInt32(b';')) {
                result.append("%3B")
            } else if (code == UInt32(b',')) {
                result.append("%2C")
            } else if (code == UInt32(b'/')) {
                result.append("%2F")
            } else if (code == UInt32(b'?')) {
                result.append("%3F")
            } else if (code == UInt32(b':')) {
                result.append("%3A")
            } else if (code == UInt32(b'@')) {
                result.append("%40")
            } else if (code == UInt32(b'$')) {
                result.append("%24")
            } else if (code == UInt32(b'!')) {
                result.append("%21")
            } else if (code == UInt32(b'\'')) {
                result.append("%27")
            } else if (code == UInt32(b'(')) {
                result.append("%28")
            } else if (code == UInt32(b')')) {
                result.append("%29")
            } else if (code == UInt32(b'*')) {
                result.append("%2A")
            } else if (code == UInt32(b'-')) {
                result.append("-")
            } else if (code == UInt32(b'.')) {
                result.append(".")
            } else if (code == UInt32(b'_')) {
                result.append("_")
            } else if (code == UInt32(b'~')) {
                result.append("~")
            } else if (code >= UInt32(b'a') && code <= UInt32(b'z')) {
                result.append(String(rune))
            } else if (code >= UInt32(b'A') && code <= UInt32(b'Z')) {
                result.append(String(rune))
            } else if (code >= UInt32(b'0') && code <= UInt32(b'9')) {
                result.append(String(rune))
            } else {
                // UTF-8 percent encoding
                if (code <= 0x7F) {
                    // 1 byte: 0xxxxxxx
                    result.append("%")
                    result.append(toHex(Int64(code)))
                } else if (code <= 0x7FF) {
                    // 2 bytes: 110xxxxx 10xxxxxx
                    let byte1 = Int64((code >> 6) | 0xC0)
                    let byte2 = Int64((code & 0x3F) | 0x80)
                    result.append("%")
                    result.append(toHex(byte1))
                    result.append("%")
                    result.append(toHex(byte2))
                } else if (code <= 0xFFFF) {
                    // 3 bytes: 1110xxxx 10xxxxxx 10xxxxxx
                    let byte1 = Int64((code >> 12) | 0xE0)
                    let byte2 = Int64(((code >> 6) & 0x3F) | 0x80)
                    let byte3 = Int64((code & 0x3F) | 0x80)
                    result.append("%")
                    result.append(toHex(byte1))
                    result.append("%")
                    result.append(toHex(byte2))
                    result.append("%")
                    result.append(toHex(byte3))
                } else if (code <= 0x10FFFF) {
                    // 4 bytes: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
                    let byte1 = Int64((code >> 18) | 0xF0)
                    let byte2 = Int64(((code >> 12) & 0x3F) | 0x80)
                    let byte3 = Int64(((code >> 6) & 0x3F) | 0x80)
                    let byte4 = Int64((code & 0x3F) | 0x80)
                    result.append("%")
                    result.append(toHex(byte1))
                    result.append("%")
                    result.append(toHex(byte2))
                    result.append("%")
                    result.append(toHex(byte3))
                    result.append("%")
                    result.append(toHex(byte4))
                }
            }
        }

        return result.toString()
    }

    /**
     * Handles query string encoding
     */
    private static func handleQuery(result: StringBuilder, query: String) {
        result.append(urlEncode(query))
    }

    /**
     * Converts IRI to URI with proper encoding
     */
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
            var isFirst = true
            if (path.startsWith("/")) {
                result.append("/")
            }
            for (i in 0..pathSegments.size) {
                if (pathSegments[i].size > 0) {
                    if (!isFirst) {
                        result.append("/")
                    }
                    result.append(urlEncode(pathSegments[i]))
                    isFirst = false
                }
            }
            if (path.endsWith("/") && !result.toString().endsWith("/")) {
                result.append("/")
            }
        }
        if (query.size > 0) {
            result.append("?")
            result.append(urlEncode(query))
        }
        return result.toString()
    }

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
