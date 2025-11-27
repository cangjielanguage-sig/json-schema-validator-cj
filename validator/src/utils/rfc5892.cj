package jsonschemavalidator.utils

import std.regex.Regex
import std.regex.MatchData

/**
 * RFC 5892 compliant validation for internationalized domain names (IDNs).
 * This class provides validation for both hostnames and email addresses
 * according to the RFC 5892 specification.
 */
public class RFC5892 {

    // RFC 5892 constants
    private static const MAX_DOMAIN_LENGTH = 253
    private static const MAX_LABEL_LENGTH = 63
    private static const MIN_LABEL_LENGTH = 1

    // Email validation regex pattern
    // private static let EMAIL_PATTERN = Regex(
    //     "^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$")

    // Hostname validation regex pattern (for ASCII-only hostnames)
    // private static let HOSTNAME_PATTERN = Regex(
    //     "^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$")

    /**
     * Validates if the given value is a valid RFC 5892 compliant hostname or email.
     * This method automatically detects whether the input is an email or hostname.
     *
     * @param value The string to validate
     * @return true if the value is valid according to RFC 5892, false otherwise
     */
    public static func isValid(value: String): Bool {
        if (value.isEmpty()) {
            return false
        }

        // Check if it's an email (contains @)
        if (value.contains("@")) {
            return isValidEmail(value)
        } else {
            return isValidHostname(value)
        }
    }

    /**
     * Validates if the given value is a valid RFC 5892 compliant email address.
     *
     * @param email The email address to validate
     * @return true if the email is valid according to RFC 5892, false otherwise
     */
    public static func isValidEmail(email: String): Bool {
        if (email.isEmpty()) {
            return false
        }

        // Split email into local part and domain part
        let parts = email.split("@")
        if (parts.size != 2) {
            return false
        }

        let localPart = parts[0]
        let domainPart = parts[1]

        // Validate local part
        if (!isValidLocalPart(localPart)) {
            return false
        }

        // Validate domain part
        return isValidHostname(domainPart)
    }

    /**
     * Validates if the given value is a valid RFC 5892 compliant hostname.
     *
     * @param hostname The hostname to validate
     * @return true if the hostname is valid according to RFC 5892, false otherwise
     */
    public static func isValidHostname(hostname: String): Bool {
        if (hostname.isEmpty()) {
            return false
        }

        // Check total length
        if (hostname.size > MAX_DOMAIN_LENGTH) {
            return false
        }

        // Handle root domain
        if (hostname == ".") {
            return true
        }

        // Remove trailing dot if present
        let normalizedHostname = if (hostname.endsWith(".")) {
            hostname[0..hostname.size - 1]
        } else {
            hostname
        }

        // Split into labels
        let labels = normalizedHostname.split(".")

        // Check if we have at least one label
        if (labels.size == 0) {
            return false
        }

        // Validate each label
        for (label in labels) {
            if (!isValidLabel(label)) {
                return false
            }
        }

        // Check if the last label (TLD) is valid
        let tld = labels[labels.size - 1]
        if (!isValidTLD(tld)) {
            return false
        }

        return true
    }

    /**
     * Validates if the given local part of an email is valid.
     *
     * @param localPart The local part of the email
     * @return true if the local part is valid, false otherwise
     */
    private static func isValidLocalPart(localPart: String): Bool {
        if (localPart.isEmpty()) {
            return false
        }

        // Check length (RFC 5321 allows up to 64 characters)
        if (localPart.size > 64) {
            return false
        }

        // Check for valid characters in local part
        for (rune in localPart.runes()) {
            if (!isValidLocalPartChar(rune)) {
                return false
            }
        }

        // Check that it doesn't start or end with a dot
        if (localPart.startsWith(".") || localPart.endsWith(".")) {
            return false
        }

        // Check for consecutive dots
        if (localPart.contains("..")) {
            return false
        }

        return true
    }

    /**
     * Validates if the given label is valid according to RFC 5892.
     *
     * @param label The domain label to validate
     * @return true if the label is valid, false otherwise
     */
    private static func isValidLabel(label: String): Bool {
        if (label.isEmpty()) {
            return false
        }

        // Check label length
        if (label.size > MAX_LABEL_LENGTH || label.size < MIN_LABEL_LENGTH) {
            return false
        }

        // If the label is ASCII-only, use simple validation
        if (IDN.isAllASCII(label)) {
            return isValidASCIILabel(label)
        } else {
            // For internationalized labels, use IDN validation
            return isValidIDNLabel(label)
        }
    }

    /**
     * Validates if the given ASCII label is valid.
     *
     * @param label The ASCII label to validate
     * @return true if the label is valid, false otherwise
     */
    private static func isValidASCIILabel(label: String): Bool {
        // Check for valid characters (LDH: Letters, Digits, Hyphens)
        let runesIter = label.runes()

        // First and last character cannot be hyphen
        match (runesIter.first()) {
            case Option<Rune>.Some(firstChar) =>
                if (firstChar == Rune(45)) {
                    return false
                }
            case Option<Rune>.None => return false
        }
        match (runesIter.last()) {
            case Option<Rune>.Some(lastChar) =>
                if (lastChar == Rune(45)) {
                    return false
                }
            case Option<Rune>.None => return false
        }

        // Check all characters are valid
        for (rune in label.runes()) {
            if (!isValidLDHChar(rune)) {
                return false
            }
        }

        return true
    }

    /**
     * Validates if the given internationalized label is valid.
     *
     * @param label The internationalized label to validate
     * @return true if the label is valid, false otherwise
     */
    private static func isValidIDNLabel(label: String): Bool {
        try {
            // Use IDN.toASCII to validate the label
            // If it throws an exception, the label is invalid
            let asciiLabel = IDN.toASCII(label)

            // The ASCII label should also be valid
            return isValidASCIILabel(asciiLabel)
        } catch (_: Exception) {
            return false
        }
    }

    /**
     * Validates if the given TLD (Top Level Domain) is valid.
     *
     * @param tld The TLD to validate
     * @return true if the TLD is valid, false otherwise
     */
    private static func isValidTLD(tld: String): Bool {
        if (tld.isEmpty()) {
            return false
        }

        // TLD must be at least 2 characters long
        if (tld.size < 2) {
            return false
        }

        // TLD cannot start with a digit (RFC 1123)
        match (tld.runes().first()) {
            case Option<Rune>.Some(firstChar) =>
                if (!(firstChar < Rune(b'0') || firstChar > Rune(b'9'))) {
                    return false
                }
            case Option<Rune>.None => return false
        }

        // Validate the TLD as a label
        return isValidLabel(tld)
    }

    /**
     * Checks if the given character is valid in the local part of an email.
     *
     * @param rune The character to check
     * @return true if the character is valid, false otherwise
     */
    private static func isValidLocalPartChar(rune: Rune): Bool {
        let code = UInt32(rune)

        // Allow letters, digits, and common special characters
        return (0x0041 <= code && code <= 0x005A) || // A-Z
            (0x0061 <= code && code <= 0x007A) || // a-z
            (0x0030 <= code && code <=
            0x0039) || // 0-9
                (0x0021 <= code && code <= 0x0027) || // !#$%&'
                (0x002A <= code && code <= 0x002F) || // *+,-./
                (0x003A <= code &&
            code <= 0x003F) || // :;<=>?
                (0x0040 <= code && code <= 0x0040) || // @
                (0x005B <= code && code <= 0x0060) || // [\]^_`
                (0x007B <=
            code && code <= 0x007E) // {|}~
    }

    /**
     * Checks if the given character is a valid LDH (Letters, Digits, Hyphens) character.
     *
     * @param rune The character to check
     * @return true if the character is valid, false otherwise
     */
    private static func isValidLDHChar(rune: Rune): Bool {
        let code = UInt32(rune)

        return (0x0041 <= code && code <= 0x005A) || // A-Z
            (0x0061 <= code && code <= 0x007A) || // a-z
            (0x0030 <= code && code <=
            0x0039) || // 0-9
                (0x002D <= code && code <= 0x002D) // -
    }
}
