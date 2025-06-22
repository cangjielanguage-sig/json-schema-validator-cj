package jsonschemavalidator

/**
 * Utility functions for URL encoding and decoding
 */
public class UrlUtils {

    private static let HEX_CHARS = "0123456789ABCDEF"

    /**
     * Converts an integer to hex string representation
     */
    public static func toHexString(value: Int64): String {
        if (value == 0) {
            return "00"
        }
        
        var result = ""
        var num = value
        
        while (num > 0) {
            let remainder = num % 16
            result = String(HEX_CHARS.toRuneArray()[remainder]) + result
            num = num / 16
        }
        
        if (result.size == 1) {
            result = "0" + result
        }
        
        return result
    }

    /**
     * URL encodes a string according to RFC 3986
     * Encodes all characters except unreserved characters: A-Z, a-z, 0-9, -, ., _, ~
     */
    public static func encode(value: String): String {
        let result = StringBuilder()
        let runes = value.toRuneArray()
        
        for (rune in runes) {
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
                    // 1 byte: 0xxxxxxx
                    result.append("%")
                    result.append(toHexString(Int64(code)))
                } else if (code <= 0x7FF) {
                    // 2 bytes: 110xxxxx 10xxxxxx
                    let byte1 = Int64((code >> 6) | 0xC0)
                    let byte2 = Int64((code & 0x3F) | 0x80)
                    result.append("%")
                    result.append(toHexString(byte1))
                    result.append("%")
                    result.append(toHexString(byte2))
                } else if (code <= 0xFFFF) {
                    // 3 bytes: 1110xxxx 10xxxxxx 10xxxxxx
                    let byte1 = Int64((code >> 12) | 0xE0)
                    let byte2 = Int64(((code >> 6) & 0x3F) | 0x80)
                    let byte3 = Int64((code & 0x3F) | 0x80)
                    result.append("%")
                    result.append(toHexString(byte1))
                    result.append("%")
                    result.append(toHexString(byte2))
                    result.append("%")
                    result.append(toHexString(byte3))
                } else if (code <= 0x10FFFF) {
                    // 4 bytes: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
                    let byte1 = Int64((code >> 18) | 0xF0)
                    let byte2 = Int64(((code >> 12) & 0x3F) | 0x80)
                    let byte3 = Int64(((code >> 6) & 0x3F) | 0x80)
                    let byte4 = Int64((code & 0x3F) | 0x80)
                    result.append("%")
                    result.append(toHexString(byte1))
                    result.append("%")
                    result.append(toHexString(byte2))
                    result.append("%")
                    result.append(toHexString(byte3))
                    result.append("%")
                    result.append(toHexString(byte4))
                }
            }
        }

        return result.toString()
    }
} 