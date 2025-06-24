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
                // Check for sign
                var start = 0
                if (trimmed.startsWith("+") || trimmed.startsWith("-")) {
                    start = 1
                }
                // Must have at least one digit after the sign
                if (start >= trimmed.size) {
                    return false
                }
                // Check if remaining characters are all digits
                let trimmedRunes = trimmed.toRuneArray()
                for (i in start..trimmedRunes.size) {
                    let c = trimmedRunes[i]
                    if (c < Rune(b'0') || c > Rune(b'9')) {
                        return false
                    }
                }
                return true
            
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
                let runeArray = trimmed.toRuneArray()
                
                // Check for scientific notation (e.g., 1.23E10, 1.23e-10)
                let eIndex = findScientificNotation(runeArray)
                if (eIndex >= 0) {
                    // Check the part before 'e' or 'E'
                    let beforeE = String(runeArray.slice(0, eIndex))
                    if (!isValidNumericPart(beforeE)) {
                        return false
                    }
                    // Check the part after 'e' or 'E' (exponent)
                    let afterE = String(runeArray.slice(eIndex + 1, runeArray.size - eIndex - 1))
                    return isValidIntegerPart(afterE)
                }
                
                // Regular numeric (no scientific notation)
                return isValidNumericPart(trimmed)
        }
    }
    
    /**
     * Find the position of 'e' or 'E' for scientific notation.
     */
    private static func findScientificNotation(runes: Array<Rune>): Int {
        for (i in 0..runes.size) {
            if (runes[i] == Rune(b'e') || runes[i] == Rune(b'E')) {
                return i
            }
        }
        return -1
    }
    
    /**
     * Check if a string is a valid numeric part (before 'e' in scientific notation).
     */
    private static func isValidNumericPart(str: String): Bool {
        if (str.isEmpty()) {
            return false
        }
        let runeArray = str.toRuneArray()
        
        // Check for sign
        var start = 0
        if (runeArray.size > 0 && (runeArray[0] == Rune(b'+') || runeArray[0] == Rune(b'-'))) {
            start = 1
        }
        
        // Must have at least one digit after the sign
        if (start >= runeArray.size) {
            return false
        }
        
        // Check if remaining characters are digits or decimal point
        var hasDecimal = false
        var hasDigit = false
        for (i in start..runeArray.size) {
            let c = runeArray[i]
            if (c == Rune(b'.')) {
                if (hasDecimal) {
                    return false // Multiple decimal points
                }
                hasDecimal = true
            } else if (c >= Rune(b'0') && c <= Rune(b'9')) {
                hasDigit = true
            } else {
                return false
            }
        }
        return hasDigit
    }
    
    /**
     * Check if a string is a valid integer part (exponent in scientific notation).
     */
    private static func isValidIntegerPart(str: String): Bool {
        if (str.isEmpty()) {
            return false
        }
        let runeArray = str.toRuneArray()
        
        // Check for sign
        var start = 0
        if (runeArray.size > 0 && (runeArray[0] == Rune(b'+') || runeArray[0] == Rune(b'-'))) {
            start = 1
        }
        
        // Must have at least one digit after the sign
        if (start >= runeArray.size) {
            return false
        }
        
        // Check if remaining characters are all digits
        for (i in start..runeArray.size) {
            let c = runeArray[i]
            if (c < Rune(b'0') || c > Rune(b'9')) {
                return false
            }
        }
        return true
    }
} 