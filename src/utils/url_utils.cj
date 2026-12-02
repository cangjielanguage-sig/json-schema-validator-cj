package jsonschemavalidator.utils

import std.unicode.UnicodeStringExtension
import stdx.encoding.hex.toHexString

/**
 * Utility functions for URL encoding and decoding
 */
public class UrlUtils {

    /**
     * URL encodes a string according to RFC 3986
     * Encodes all characters except unreserved characters: A-Z, a-z, 0-9, -, ., _, ~
     */
    public static func encode(value: String): String {
        let result = StringBuilder()
        if (value.isEmpty()) {
            return String.empty
        }

        for (rune in value.runes()) {
            let code = UInt32(rune)

            if (code == UInt32(b'*')) {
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
                    codeIsLessOrEqual0x7F(code, result)
                } else if (code <= 0x7FF) {
                    codeIsLessOrEqual0x7FF(code, result)
                } else if (code <= 0xFFFF) {
                    codeIsLessOrEqual0xFFFF(code, result)
                } else if (code <= 0x10FFFF) {
                    codeIsLessOrEqual0x10FFFF(code, result)
                }
            }
        }

        return result.toString()
    }

    private static func codeIsLessOrEqual0x7F(code: UInt32, result: StringBuilder): Unit {
        // 1 byte: 0xxxxxxx
        result.append("%")
        let byteArray = [UInt8(code)]
        result.append(toHexString(byteArray).toUpper())
    }

    private static func codeIsLessOrEqual0x7FF(code: UInt32, result: StringBuilder): Unit {
        // 2 bytes: 110xxxxx 10xxxxxx
        let byte1 = UInt8((code >> 6) | 0xC0)
        let byte2 = UInt8((code & 0x3F) | 0x80)
        result.append("%")
        result.append(toHexString([byte1]).toUpper())
        result.append("%")
        result.append(toHexString([byte2]).toUpper())
    }

    private static func codeIsLessOrEqual0xFFFF(code: UInt32, result: StringBuilder): Unit {
        // 3 bytes: 1110xxxx 10xxxxxx 10xxxxxx
        let byte1 = UInt8((code >> 12) | 0xE0)
        let byte2 = UInt8(((code >> 6) & 0x3F) | 0x80)
        let byte3 = UInt8((code & 0x3F) | 0x80)
        result.append("%")
        result.append(toHexString([byte1]).toUpper())
        result.append("%")
        result.append(toHexString([byte2]).toUpper())
        result.append("%")
        result.append(toHexString([byte3]).toUpper())
    }

    private static func codeIsLessOrEqual0x10FFFF(code: UInt32, result: StringBuilder): Unit {
        // 4 bytes: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
        let byte1 = UInt8((code >> 18) | 0xF0)
        let byte2 = UInt8(((code >> 12) & 0x3F) | 0x80)
        let byte3 = UInt8(((code >> 6) & 0x3F) | 0x80)
        let byte4 = UInt8((code & 0x3F) | 0x80)
        result.append("%")
        result.append(toHexString([byte1]).toUpper())
        result.append("%")
        result.append(toHexString([byte2]).toUpper())
        result.append("%")
        result.append(toHexString([byte3]).toUpper())
        result.append("%")
        result.append(toHexString([byte4]).toUpper())
    }
}
