package jsonschemavalidator.utils

/**
 * Utility class for string validation and checking operations.
 * Provides basic string utility methods used in JSON schema validation.
 */
public class StringChecker {

    /**
     * Check if a string represents a valid integer.
     */
    public static func isInteger(str: ?String): Bool {
        match (str) {
            case Option<String>.None => return false
            case Option<String>.Some(s) =>
                let trimmed = s.trimAsciiStart().trimAsciiEnd()
                if (trimmed.isEmpty()) {
                    return false
                }
                let iterator = trimmed.runes()
               return isValidIntegerPart(iterator)
        }
    }

    /**
     * Check if a string represents a valid boolean value.
     */
    public static func isBoolean(str: ?String): Bool {
        match (str) {
            case Option<String>.None => return false
            case Option<String>.Some(s) =>
                let trimmed = s.trimAsciiStart().trimAsciiEnd()
                return trimmed == "true" || trimmed == "false"
        }
    }

    /**
     * Check if a string represents a valid numeric value (integer or decimal).
     */
    public static func isNumeric(str: ?String): Bool {
        match (str) {
            case Option<String>.None => return false
            case Option<String>.Some(s) =>
                let trimmed = s.trimAsciiStart().trimAsciiEnd()
                if (trimmed.isEmpty()) {
                    return false
                }
                let iterator = trimmed.runes()
                let (hasDigit, hasExponent) = isValidNumericPart(iterator)
                if (hasDigit && hasExponent) {
                    return isValidIntegerPart(iterator)
                }
                return hasDigit
        }
    }

    /**
     * Check if a string is a valid numeric part (before 'e' in scientific notation).
     */
    private static func isValidNumericPart(iterator: Iterator<Rune>): (Bool, Bool) {
        let skip = if (let Some(first) <- iterator.first()) {
            if (first == Rune(b'+') || first == Rune(b'-')) {
                1
            } else {
                0
            }
        } else {
            0
        }

        // Check if remaining characters are digits or decimal point
        // cjlint-ignore -start !G.VAR.02
        var hasDecimal = false
        // cjlint-ignore -end !G.VAR.02
        var hasDigit = false
        for (c in iterator.skip(skip)) {
            if (c == Rune(b'.')) {
                if (hasDecimal) {
                    return (false, false) // Multiple decimal points
                }
                hasDecimal = true
            } else if (c == Rune(b'e') || c == Rune(b'E')) {
                return (hasDigit, true)
            } else if (c >= Rune(b'0') && c <= Rune(b'9')) {
                hasDigit = true
            } else {
                return (false, false)
            }
        }
        return (hasDigit, false)
    }

    /**
     * Check if a string is a valid integer part (exponent in scientific notation).
     */
    private static func isValidIntegerPart(iterator: Iterator<Rune>): Bool {
        let skip = if (let Some(first) <- iterator.first()) {
            if (first == Rune(b'+') || first == Rune(b'-')) {
                1
            } else {
                0
            }
        } else {
            0
        }
        // Check if remaining characters are all digits
        for (c in iterator.skip(skip)) {
            if (c < Rune(b'0') || c > Rune(b'9')) {
                return false
            }
        }
        return true
    }
}
