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
                // Quick length and structure checks（长度按 rune 计，对齐 Java String.length 语义）
                if (eml.toRuneArray().size > MAX_EMAIL_LEN) {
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
        // 长度按 rune 计，对齐 Java String.length 语义；首字符判定用 startsWith 避免多字节切片
        let runeCount = user.toRuneArray().size
        if (runeCount == 0 || runeCount > MAX_LOCAL_PART_LEN) {
            return false
        }
        if (user.startsWith("\"")) {
            return validateQuotedLocal(user)
        }
        validateDotAtomLocal(user)
    }

    // 上游 fork EmailValidator 的 VALID_CHARS 为否定字符类（[^\s\p{Cntrl}()<>@,;:'\".\[\]]），
    // 但 WORD 交替式 ((VALID_CHARS|')+|QUOTED_USER) 将撇号显式加回允许集，故有效禁止集不含撇号；
    // 0x20 空白为 \s 中唯一非控制字符
    private static func isSpecialUserRune(v: UInt32): Bool {
        match (v) {
            case 0x20 | 0x28 | 0x29 | 0x3C | 0x3E | 0x40 | 0x2C | 0x3B | 0x3A | 0x5C | 0x22 | 0x2E | 0x5B | 0x5D =>
                true
            case _ => false
        }
    }

    private static func isAllowedUserRune(r: Rune): Bool {
        let v = UInt32(r)
        if (v < 0x20 || v == 0x7F) { // \p{Cntrl}（同时覆盖 \t\n\r\f\x0B）
            return false
        }
        return !isSpecialUserRune(v)
    }

    // Reads one dot-atom token (no dots) allowing atext or backslash-escaped rune
    // （逐 rune 处理，对齐上游否定字符类语义：转义后任意字符合法）
    private static func readAtextToken(s: Array<Rune>, offset: Int): Int {
        var i = offset
        var hasChar = false
        while (i < s.size) {
            let r = s[i]
            if (r == Rune(0x2E)) { // '.'
                break
            }
            if (r == Rune(0x5C)) { // '\\'
                // accept escaped next char（上游 \\ 允许任意字符，不限于 ASCII）
                i += 1
                if (i >= s.size) {
                    return -1
                }
                i += 1
                hasChar = true
                continue
            }
            if (!isAllowedUserRune(r)) {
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
        let runes = s.toRuneArray()
        var index = 0
        while (index < runes.size) {
            let end = readAtextToken(runes, index)
            if (index >= end) {
                return false
            }
            index = end
            if (index == runes.size) {
                return true
            }
            if (runes[index] != Rune(0x2E)) { // '.'
                return false
            }
            index += 1
            if (index >= runes.size) {
                return false
            }
        }
        false
    }

    private static func validateQuotedLocal(s: String): Bool {
        let runes = s.toRuneArray()
        if (runes.size < 2 || runes[0] != Rune(0x22) || runes[runes.size - 1] != Rune(0x22)) { // '"'
            return false
        }
        var i = 1
        while (i < runes.size - 1) {
            if (runes[i] == Rune(0x5C)) { // '\\'
                // escaped char must be within bounds（上游允许任意字符）
                i += 1
                if (i >= runes.size - 1) {
                    return false
                }
                i += 1
                continue
            }
            if (runes[i] == Rune(0x22)) { // '"' 提前闭引号
                return false
            }
            i += 1
        }
        true
    }
}
