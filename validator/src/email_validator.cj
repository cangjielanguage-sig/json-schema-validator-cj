package jsonschemavalidator

import std.regex.MatchData
import std.regex.Regex


public open class EmailValidator {
    
    // Reference: https://www.regular-expressions.info/email.html
    static const USER_PATTERN = "^(\\\"(?:[^\\\"\\\\]|\\\\[\\x00-\\x7F])*\\\"|(?:[a-zA-Z0-9!#\\$%&'*+\\-/=?^_`{|}~]|\\\\[\\x00-\\x7F])+(?:\\.(?:[a-zA-Z0-9!#\\$%&'*+\\-/=?^_`{|}~]|\\\\[\\x00-\\x7F])+)*)$"
    static const MAX_USERNAME_LEN = 64

    static const EMAIL_PATTERN = "^(.+)@(\\S+)$"
    static const IP_DOMAIN_PATTERN = "^\\[(.*)\\]$"
    static let EMAIL_REGEX = Regex(EMAIL_PATTERN)
    static let IP_DOMAIN_REGEX = Regex(IP_DOMAIN_PATTERN)
    
    // cjlint-ignore -start !G.CHK.04
    static let USER_REGEX = Regex(USER_PATTERN)
    // cjlint-ignore -end !G.CHK.04

    /**
     * Singleton instance of this class, which
     *  doesn't consider local addresses as valid.
     */
    static private let EMAIL_VALIDATOR = EmailValidator(false, false)

    /**
     * Singleton instance of this class, which
     *  doesn't consider local addresses as valid.
     */
    static private let EMAIL_VALIDATOR_WITH_TLD = EmailValidator(false, true)

    /**
     * Singleton instance of this class, which does
     *  consider local addresses valid.
     */
    static private let EMAIL_VALIDATOR_WITH_LOCAL = EmailValidator(true, false)

    /**
     * Singleton instance of this class, which does
     *  consider local addresses valid.
     */
    static private let EMAIL_VALIDATOR_WITH_LOCAL_WITH_TLD = EmailValidator(true, true)

    /**
     * Returns the Singleton instance of this validator.
     *
     * @return singleton instance of this validator.
     */
    static public func getInstance(): EmailValidator {
        return EMAIL_VALIDATOR
    }

    /**
     * Returns the Singleton instance of this validator,
     *  with local validation as required.
     *
     * @param allowLocal Should local addresses be considered valid?
     * @return singleton instance of this validator
     */
    static public func getInstance(allowLocal: Bool): EmailValidator {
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
    static public func getInstance(allowLocal: Bool, allowTld: Bool): EmailValidator {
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
                if (eml.endsWith(".")) {
                    return false
                }
                // Check the whole email address structure
                if (!EMAIL_REGEX.matches(eml)) {
                    return false
                }

                let emailMatchData: Array<MatchData> = EMAIL_REGEX.findAll(eml, group: true)

                if (emailMatchData.size != 1) {
                    return false
                }

                let matchData = emailMatchData.get(0).getOrThrow()

                if (matchData.groupCount() != 2) {
                    return false
                }
                
                if (!isValidUser(matchData.matchString(1))) {
                    return false;
                }

                return isValidDomain(matchData.matchString(2));
        }
    }

    /**
     * Returns true if the domain component of an email address is valid.
     *
     * @param domain being validated, may be in IDN format
     * @return true if the email address's domain is valid.
     */
    open protected func isValidDomain(domain: String): Bool {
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
        if (user.size > MAX_USERNAME_LEN) {
            return false
        }
        return USER_REGEX.matches(user)
    }

}

// Singleton instances
let EMAIL_VALIDATOR = EmailValidator(false, false)
let EMAIL_VALIDATOR_WITH_TLD = EmailValidator(false, true)
let EMAIL_VALIDATOR_WITH_LOCAL = EmailValidator(true, false)
let EMAIL_VALIDATOR_WITH_LOCAL_WITH_TLD = EmailValidator(true, true) 