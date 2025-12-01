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
                let runeCount = trimmed.count("") - 1
                var processed: Int64 = 0
                var hasDigit = false
                for (rune in reversedRunes(trimmed)) {
                    if (isAsciiDigit(rune)) {
                        hasDigit = true
                    } else if (isSign(rune) && processed == runeCount - 1) {
                        return hasDigit
                    } else {
                        return false
                    }
                    processed++
                }
                return hasDigit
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
                return isValidNumber(trimmed)
        }
    }

    private static func isValidNumber(value: String): Bool {
        var seenDigitBeforeExponent = false
        var seenDecimalPoint = false
        var seenExponent = false
        var seenDigitAfterExponent = false
        var expectingDigitAfterExponent = false
        var allowSignInSection = true

        for (rune in value.runes()) {
            if (!seenExponent) {
                if (allowSignInSection && isSign(rune)) { // cjlint-ignore !G.EXP.03
                    allowSignInSection = false
                    continue
                }
                allowSignInSection = false
                if (rune == Rune(b'.')) {
                    if (seenDecimalPoint) {
                        return false
                    }
                    seenDecimalPoint = true
                    continue
                }
                if (isExponentMarker(rune)) {
                    if (!seenDigitBeforeExponent) {
                        return false
                    }
                    seenExponent = true
                    expectingDigitAfterExponent = true
                    allowSignInSection = true
                    continue
                }
                if (isAsciiDigit(rune)) {
                    seenDigitBeforeExponent = true
                    continue
                }
                return false
            } else {
                if (allowSignInSection && isSign(rune)) { // cjlint-ignore !G.EXP.03
                    allowSignInSection = false
                    continue
                }
                allowSignInSection = false
                if (isAsciiDigit(rune)) {
                    seenDigitAfterExponent = true
                    expectingDigitAfterExponent = false
                    continue
                }
                return false
            }
        }

        if (!seenExponent) {
            return seenDigitBeforeExponent
        }
        return seenDigitBeforeExponent && seenDigitAfterExponent && !expectingDigitAfterExponent
    }

    private static func isExponentMarker(rune: Rune): Bool {
        rune == Rune(b'e') || rune == Rune(b'E')
    }

    private static func isAsciiDigit(rune: Rune): Bool {
        rune >= Rune(b'0') && rune <= Rune(b'9')
    }

    private static func isSign(rune: Rune): Bool {
        rune == Rune(b'+') || rune == Rune(b'-')
    }
}
