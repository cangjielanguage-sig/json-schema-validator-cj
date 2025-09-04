package jsonschemavalidator.utils

/**
 * Implements string preparation according to RFC 3491.
 * This is a simplified version that handles basic Unicode normalization
 * and character mapping.
 */
public class NamePrep {

    /**
     * Prepares a string according to RFC 3491 (Nameprep)
     * @param input The string to prepare
     * @return The prepared string
     * @throws IllegalArgumentException if the string contains invalid characters
     */
    public static func prepare(input: String): String {
        // Step 1: Map characters according to RFC 3491
        let mappedInput = mapCharacters(input)

        // Step 2: Check for prohibited characters
        let runes = mappedInput.toRuneArray()
        for (i in 0..runes.size) {
            if (isProhibited(runes[i])) {
                throw IllegalArgumentException("String contains prohibited characters")
            }
        }
        return mappedInput
    }

    /**
     * Maps characters according to RFC 3491.
     */
    private static func mapCharacters(input: String): String {
        let runes = input.toRuneArray()
        let result = StringBuilder()

        for (i in 0..runes.size) {
            let c = runes[i]
            let mapped = mapCharacter(c)
            if (mapped != Rune(0)) {
                result.append(String(mapped))
            }
        }

        return result.toString()
    }

    /**
     * Maps a single character according to RFC 3491.
     */
    private static func mapCharacter(c: Rune): Rune {
        // Basic mapping: convert to lowercase
        if (isUpperCase(c)) {
            return toLowerCase(c)
        }
        return c
    }

    /**
     * Checks if a character is prohibited.
     */
    private static func isProhibited(ch: Rune): Bool {
        let code = UInt32(ch)
        // Check for control characters
        if (code <= 0x001F || (code >= 0x007F && code <= 0x009F)) {
            return true
        }
        // Check for private use characters
        if ((code >= 0xE000 && code <= 0xF8FF) || (code >= 0xF0000 && code <= 0xFFFFD) || (code >= 0x100000 && code <=
            0x10FFFD)) {
            return true
        }
        if (code == 0xFFFD) {
            return true
        }
        // Check for non-characters
        if ((code >= 0xFDD0 && code <= 0xFDEF) || (code & 0xFFFE) == 0xFFFE || (code & 0xFFFF) == 0xFFFF) {
            return true
        }
        return false
    }

    /**
     * Checks if a character is uppercase.
     */
    private static func isUpperCase(c: Rune): Bool {
        let code = UInt32(c)
        return 0x0041 <= code && code <= 0x005A
    }

    /**
     * Converts a character to lowercase.
     */
    private static func toLowerCase(c: Rune): Rune {
        if (isUpperCase(c)) {
            let code = UInt32(c)
            return Rune(code + 32)
        }
        return c
    }
}
