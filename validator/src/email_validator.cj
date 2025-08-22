package jsonschemavalidator

import std.regex.MatchData
import std.regex.Regex
import std.unicode.UnicodeStringExtension

public open class EmailValidator {

    // RFC-related limits
    static const MAX_LOCAL_PART_LEN = 64
    static const MAX_EMAIL_LEN = 254

    static const EMAIL_PATTERN = "^(.+)@([^\\s@]+)$"
    static const IP_DOMAIN_PATTERN = "^\\[(.*)\\]$"
    static let EMAIL_REGEX = Regex(EMAIL_PATTERN)
    static let IP_DOMAIN_REGEX = Regex(IP_DOMAIN_PATTERN)

    /**
     * Singleton instance of this class, which
     *  doesn't consider local addresses as valid.
     */
    private static let EMAIL_VALIDATOR = EmailValidator(false, false)

    /**
     * Singleton instance of this class, which
     *  doesn't consider local addresses as valid.
     */
    private static let EMAIL_VALIDATOR_WITH_TLD = EmailValidator(false, true)

    /**
     * Singleton instance of this class, which does
     *  consider local addresses valid.
     */
    private static let EMAIL_VALIDATOR_WITH_LOCAL = EmailValidator(true, false)

    /**
     * Singleton instance of this class, which does
     *  consider local addresses valid.
     */
    private static let EMAIL_VALIDATOR_WITH_LOCAL_WITH_TLD = EmailValidator(true, true)

    /**
     * Returns the Singleton instance of this validator.
     *
     * @return singleton instance of this validator.
     */
    public static func getInstance(): EmailValidator {
        return EMAIL_VALIDATOR
    }

    /**
     * Returns the Singleton instance of this validator,
     *  with local validation as required.
     *
     * @param allowLocal Should local addresses be considered valid?
     * @return singleton instance of this validator
     */
    public static func getInstance(allowLocal: Bool): EmailValidator {
        return getInstance(allowLocal, false)
    }

    /**
     * Returns the Singleton instance of this validator,
     *  with local validation as required.
     *
     * @param allowLocal Should local addresses be considered valid?
     * @param allowTld Should TLDs be allowed?
     * @return singleton instance of this validator
     */
    public static func getInstance(allowLocal: Bool, allowTld: Bool): EmailValidator {
        if (allowLocal) {
            if (allowTld) {
                return EMAIL_VALIDATOR_WITH_LOCAL_WITH_TLD
            }
            return EMAIL_VALIDATOR_WITH_LOCAL
        }
        if (allowTld) {
            return EMAIL_VALIDATOR_WITH_TLD
        }
        return EMAIL_VALIDATOR
    }

    let allowTld: Bool
    let domainValidator: DomainValidator

    init(allowLocal: Bool) {
        this.allowTld = false
        this.domainValidator = DomainValidator.getInstance(allowLocal)
    }

    init(allowLocal: Bool, allowTld: Bool) {
        this.allowTld = allowTld
        this.domainValidator = DomainValidator.getInstance(allowLocal)
    }

    /**
     * constructor for creating instances with the specified domainValidator
     *
     * @param allowLocal Should local addresses be considered valid?
     * @param allowTld Should TLDs be allowed?
     * @param domainValidator allow override of the DomainValidator.
     * The instance must have the same allowLocal setting.
     * @throws IllegalArgumentException
     */
    init(allowLocal: Bool, allowTld: Bool, domainValidator: DomainValidator) {
        if (domainValidator.isAllowLocal() != allowLocal) {
            throw IllegalArgumentException("DomainValidator must agree with allowLocal setting")
        }
        this.allowTld = allowTld
        this.domainValidator = domainValidator
    }

    /**
     * <p>Checks if a field has a valid e-mail address.</p>
     *
     * @param email The value validation is being performed on.  A {@code null}
     *              value is considered invalid.
     * @return true if the email address is valid.
     */
    public func isValid(email: Option<String>): Bool {
        match (email) {
            case Option<String>.None => return false
            case Option<String>.Some(eml: String) =>
                // Quick length and structure checks
                if (eml.size > MAX_EMAIL_LEN) {
                    return false
                }
                if (eml.endsWith(".")) {
                    return false
                }
                // Single regex pass to extract local and domain parts
                let md = EMAIL_REGEX.find(eml, group: true) ?? return false
                let localPart = md.matchString(1)
                let domainPart = md.matchString(2)

                if (!isValidUser(localPart)) {
                    return false
                }
                isValidDomain(domainPart)
        }
    }

    /**
     * Returns true if the domain component of an email address is valid.
     *
     * @param domain being validated, may be in IDN format
     * @return true if the email address's domain is valid.
     */
    protected open func isValidDomain(domain: String): Bool {
        // see if domain is an IP address in brackets
        let ipDomainMatcher = IP_DOMAIN_REGEX.find(domain, group: true)
        match (ipDomainMatcher) {
            case Option<MatchData>.None =>
                if (allowTld) {
                    if (domainValidator.isValid(domain)) {
                        return true
                    }
                    return domainValidator.isValidTld(domain) && !domain.startsWith(".")
                }
                return domainValidator.isValid(domain)

            case Option<MatchData>.Some(md: MatchData) =>
                let inetAddressValidator = InetAddressValidator.getInstance()
                return inetAddressValidator.isValid(Option<String>.Some(md.matchString(1)))
        }
    }

    /**
     * Returns true if the user component of an email address is valid.
     *
     * @param user being validated
     * @return true if the user name is valid.
     */
    protected func isValidUser(user: String): Bool {
        if (user.size == 0 || user.size > MAX_LOCAL_PART_LEN) {
            return false
        }
        if (user[0..1] == "\"") {
            return validateQuotedLocal(user)
        }
        validateDotAtomLocal(user)
    }

    private static func isAtextChar(ch: String): Bool {
        // ch is a 1-char string slice
        let cStr = ch
        cStr == "!" || cStr == "#" || cStr == "$" || cStr == "%" || cStr == "&" || cStr == "'" || cStr == "*" || cStr ==
            "+" || cStr == "-" || cStr == "/" || cStr == "=" || cStr == "?" || cStr == "^" || cStr == "_" || cStr == "`" ||
            cStr == "{" || cStr == "|" || cStr == "}" || cStr == "~" || cStr == "." || (cStr >= "0" && cStr <= "9") || (cStr >=
            "A" && cStr <= "Z") || (cStr >= "a" && cStr <= "z")
    }

    // Reads one dot-atom token (no dots) allowing atext or backslash-escaped ASCII
    private static func readAtextToken(s: String, offset: Int64): Int64 {
        var i = offset
        var hasChar = false
        while (i < s.size) {
            let ch = s[i..i + 1]
            if (ch == ".") {
                break
            }
            if (ch == "\\") {
                // accept escaped next char, must be ASCII
                i += 1
                if (i >= s.size) {
                    return -1
                }
                let esc = s[i..i + 1]
                if (!esc.isAscii()) {
                    return -1
                }
                i += 1
                hasChar = true
                continue
            }
            if (!isAtextChar(ch)) {
                break
            }
            hasChar = true
            i += 1
        }
        if (hasChar) {
            return i
        }
        -1
    }

    private static func validateDotAtomLocal(s: String): Bool {
        var index: Int64 = 0
        while (index < s.size) {
            let end = readAtextToken(s, index)
            if (index >= end) {
                return false
            }
            index = end
            if (index == s.size) {
                return true
            }
            if (s[index..index + 1] != ".") {
                return false
            }
            index += 1
            if (index >= s.size) {
                return false
            }
        }
        false
    }

    private static func validateQuotedLocal(s: String): Bool {
        if (s.size < 2 || s[0..1] != "\"" || s[s.size - 1..s.size] != "\"") {
            return false
        }
        var i: Int64 = 1
        while (i < s.size - 1) {
            let ch = s[i..i + 1]
            if (ch == "\\") {
                // escaped char must be ASCII and within bounds
                i += 1
                if (i >= s.size - 1) {
                    return false
                }
                let esc = s[i..i + 1]
                if (!esc.isAscii()) {
                    return false
                }
                i += 1
                continue
            }
            if (ch == "\"") {
                return false
            }
            i += 1
        }
        true
    }
}
