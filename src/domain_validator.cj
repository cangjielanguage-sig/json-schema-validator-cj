package jsonschemavalidator

import std.collection.HashSet
import std.collection.List
import std.deriving.Derive
import jsonschemavalidator.utils.reversedRunes
import std.sort.sort
import std.sync.Mutex
import jsonschemavalidator.utils.IDN
import jsonschemavalidator.utils.toLowerCase

// cjlint-ignore -start !G.VAR.02
private const EMPTY_STRING_ARRAY = Array<String>()
private var COUNTRY_CODE_TLDS_PLUS: Array<String> = EMPTY_STRING_ARRAY
private var GENERIC_TLDS_PLUS: Array<String> = EMPTY_STRING_ARRAY
private var COUNTRY_CODE_TLDS_MINUS: Array<String> = EMPTY_STRING_ARRAY
private var GENERIC_TLDS_MINUS: Array<String> = EMPTY_STRING_ARRAY
private var LOCAL_TLDS_MINUS: Array<String> = EMPTY_STRING_ARRAY
private var LOCAL_TLDS_PLUS: Array<String> = EMPTY_STRING_ARRAY
// cjlint-ignore -end !G.VAR.02

public class DomainValidator {
    private static let DOMAIN_VALIDATOR_INSTANCE = DomainValidator(false)
    private static let DOMAIN_VALIDATOR_WITH_LOCAL_INSTANCE = DomainValidator(true)

    private static const MAX_DOMAIN_LENGTH = 253

    private let DOMAIN_LABEL_REGEX = "[[:alnum:]](?:[[:alnum:]-]{0,61}[[:alnum:]])?"
    private let TOP_LABEL_REGEX = "[[:alpha:]][[:alnum:]-]{0,61}[[:alnum:]]"
    private let DOMAIN_NAME_REGEX = "^(?:" + DOMAIN_LABEL_REGEX + "\\.)+" + "(" + TOP_LABEL_REGEX + ")\\.?$"

    private static const UNEXPECTED_ENUM_VALUE = "Unexpected enum value: "

    private static let IDN_TOASCII_PRESERVES_TRAILING_DOTS: Bool = keepsTrailingDot()

    private static func keepsTrailingDot(): Bool {
        let input: String = "a."
        return input == IDN.toASCII(input)
    }

    private static var IN_USE = false

    // Lazy caches for read-only IANA tables
    private static var GENERIC_TLDS_SET: ?HashSet<String> = None
    private static var COUNTRY_CODE_TLDS_SET: ?HashSet<String> = None
    private static let TLD_SETS_LOCK = Mutex()

    /**
     * Returns the singleton instance of this validator. It
     * will not consider local addresses as valid.
     * @return the singleton instance of this validator
     */
    public static func getInstance(): DomainValidator {
        IN_USE = true
        return DOMAIN_VALIDATOR_INSTANCE
    }

    /**
     * Returns the singleton instance of this validator,
     *  with local validation as required.
     * @param allowLocal Should local addresses be considered valid?
     * @return the singleton instance of this validator
     */
    public static func getInstance(allowLocal: Bool): DomainValidator {
        IN_USE = true
        return if (allowLocal) {
            DOMAIN_VALIDATOR_WITH_LOCAL_INSTANCE
        } else {
            DOMAIN_VALIDATOR_INSTANCE
        }
    }

    /**
     * Returns a new instance of this validator.
     * The user can provide a list of {@link DomainValidatorItem} entries which can
     * be used to override the generic and country code lists.
     * Note that any such entries override values provided by the
     * {@link #updateTLDOverride(ArrayType, String[])} method
     * If an entry for a particular type is not provided, then
     * the class override (if any) is retained.
     *
     * @param allowLocal Should local addresses be considered valid?
     * @param items - array of {@link Item} entries
     * @return an instance of this validator
     * @throws IllegalArgumentException
     */
    public static func getInstance(allowLocal: Bool, items: List<DomainValidatorItem>): DomainValidator {
        IN_USE = true
        return DomainValidator(allowLocal, items)
    }

    public static func getTLDEntries(table: DomainValidatorArrayType): Array<String> {
        return match (table) {
            case DomainValidatorArrayType.CountryCodeMinus => COUNTRY_CODE_TLDS_MINUS.clone()
            case DomainValidatorArrayType.CountryCodePlus => COUNTRY_CODE_TLDS_PLUS.clone()
            case DomainValidatorArrayType.GenericMinus => GENERIC_TLDS_MINUS.clone()
            case DomainValidatorArrayType.GenericPlus => GENERIC_TLDS_PLUS.clone()
            case DomainValidatorArrayType.LocalMinus => LOCAL_TLDS_MINUS.clone()
            case DomainValidatorArrayType.LocalPlus => LOCAL_TLDS_PLUS.clone()
            case DomainValidatorArrayType.GenericRo => DomainValidatorData.GENERIC_TLDS.clone()
            case DomainValidatorArrayType.CountryCodeRo => DomainValidatorData.COUNTRY_CODE_TLDS.clone()
            case DomainValidatorArrayType.InfrastructureRo => DomainValidatorData.INFRASTRUCTURE_TLDS.clone()
            case DomainValidatorArrayType.LocalRo => DomainValidatorData.LOCAL_TLDS.clone()
        }
    }

    /*
     * Check if input contains only ASCII
     * Treats null as all ASCII
     */
    private static func isOnlyASCII(input: Option<String>): Bool {
        match (input) {
            case Option<String>.None => return true
            case Option<String>.Some(str: String) => return str.isAscii()
        }
    }

    static func unicodeToASCII(input: Option<String>): Option<String> {
        if (isOnlyASCII(input)) {
            return input
        }

        try {
            match (input) {
                case Option<String>.None => return input
                case Option<String>.Some(str: String) =>
                    let ascii: String = IDN.toASCII(str)
                    if (IDN_TOASCII_PRESERVES_TRAILING_DOTS) {
                        return Option<String>.Some(ascii)
                    }
                    if (str.size == 0) {
                        return input
                    }

                    // RFC3490 3.1. 1)
                    // Whenever dots are used as label separators, the following
                    // characters MUST be recognized as dots: U+002E (full stop), U+3002
                    // (ideographic full stop), U+FF0E (fullwidth full stop), U+FF61
                    // (halfwidth ideographic full stop).
                    let reversed = reversedRunes(str)
                    match (reversed.next()) {
                        case Option<Rune>.Some(lastChar) => match (lastChar) {
                            case r'\u{002E}' | r'\u{3002}' | r'\u{FF0E}' | r'\u{FF61}' => ascii + "." // restore the missing stop
                            case _ => ascii
                        }
                        case Option<Rune>.None => Option<String>.Some(ascii)
                    }
            }
        } catch (_: IllegalArgumentException) {
            return input
        }
    }

    /**
     * @throws IllegalStateException
     * @throws IllegalArgumentException
     */
    public static func updateTLDOverride(table: DomainValidatorArrayType, tlds: Array<String>): Unit {
        if (IN_USE) {
            throw IllegalStateException("Can only invoke this method before calling getInstance");
        }

        let updatedTLDs: Array<String> = tlds.map<String>({tld => toLowerCase(tld)})
        sort(updatedTLDs)

        match (table) {
            case DomainValidatorArrayType.CountryCodeMinus => COUNTRY_CODE_TLDS_MINUS = updatedTLDs
            case DomainValidatorArrayType.CountryCodePlus => COUNTRY_CODE_TLDS_PLUS = updatedTLDs
            case DomainValidatorArrayType.GenericMinus => GENERIC_TLDS_MINUS = updatedTLDs
            case DomainValidatorArrayType.GenericPlus => GENERIC_TLDS_PLUS = updatedTLDs
            case DomainValidatorArrayType.LocalMinus => LOCAL_TLDS_MINUS = updatedTLDs
            case DomainValidatorArrayType.LocalPlus => LOCAL_TLDS_PLUS = updatedTLDs

            case DomainValidatorArrayType.GenericRo | DomainValidatorArrayType.CountryCodeRo
                | DomainValidatorArrayType.InfrastructureRo | DomainValidatorArrayType.LocalRo => throw IllegalArgumentException(
                "Cannot update the table: ${table}")
        }
    }

    private let allowLocal: Bool

    // ---------------------------------------------
    // ----- TLDs defined by IANA
    // ----- Authoritative and comprehensive list at:
    // ----- https://data.iana.org/TLD/tlds-alpha-by-domain.txt // cjlint-ignore !G.OTH.03 IANA TLD list link

    // Notice that IANA provides the list of top level domains in UPPERCASE.
    // The code currently converts strings to lower case (as per the tables below)

    // IANA also provide an HTML list at http://www.iana.org/domains/root/db // cjlint-ignore !G.OTH.03 IANA TLD list link
    // Note that this contains several country code entries which are NOT in
    // the text file. These all have the "Not assigned" in the "Sponsoring Organisation" column
    // For example (as of 2015-01-02):
    // .bl  country-code    Not assigned
    // .um  country-code    Not assigned

    /**
     * RegexValidator for matching domains.
     */
    private let domainRegex: RegexValidator

    /**
     * RegexValidator for matching a local hostname
     */
    // RFC1123 sec 2.1 allows hostnames to start with a digit
    private let hostnameRegex = RegexValidator("^" + DOMAIN_LABEL_REGEX + "$")

    /** Local override. */
    let countryCodeTLDsMinus: Array<String>

    /** Local override. */
    let countryCodeTLDsPlus: Array<String>

    // Additional arrays to supplement or override the built in ones.
    // The PLUS arrays are valid keys, the MINUS arrays are invalid keys

    /** Local override. */
    let genericTLDsPlus: Array<String>

    /** Local override. */
    let genericTLDsMinus: Array<String>

    /** Local override. */
    let localTLDsPlus: Array<String>

    /** Local override. */
    let localTLDsMinus: Array<String>

    private var genericTLDsPlusSet: ?HashSet<String> = None
    private var genericTLDsMinusSet: ?HashSet<String> = None
    private var countryCodeTLDsPlusSet: ?HashSet<String> = None
    private var countryCodeTLDsMinusSet: ?HashSet<String> = None

    private init(allowLocal: Bool) {
        this.allowLocal = allowLocal

        countryCodeTLDsMinus = COUNTRY_CODE_TLDS_MINUS
        countryCodeTLDsPlus = COUNTRY_CODE_TLDS_PLUS
        genericTLDsPlus = GENERIC_TLDS_PLUS
        genericTLDsMinus = GENERIC_TLDS_MINUS
        localTLDsPlus = LOCAL_TLDS_PLUS
        localTLDsMinus = LOCAL_TLDS_MINUS

        domainRegex = RegexValidator(DOMAIN_NAME_REGEX)
    }

    private init(allowLocal: Bool, items: List<DomainValidatorItem>) {
        this.allowLocal = allowLocal

        // default to class overrides
        var ccMinus = COUNTRY_CODE_TLDS_MINUS
        var ccPlus = COUNTRY_CODE_TLDS_PLUS
        var genMinus = GENERIC_TLDS_MINUS
        var genPlus = GENERIC_TLDS_PLUS
        var localMinus = LOCAL_TLDS_MINUS
        var localPlus = LOCAL_TLDS_PLUS

        if (!items.isEmpty()) {
            for (i in 0..items.size) {
                let item = items[i]
                let updatedTLDs: Array<String> = item.values.map<String>({tld => tld.toAsciiLower()})
                sort(updatedTLDs)
                match (item.itemType) {
                    case DomainValidatorArrayType.CountryCodeMinus => ccMinus = updatedTLDs
                    case DomainValidatorArrayType.CountryCodePlus => ccPlus = updatedTLDs
                    case DomainValidatorArrayType.GenericMinus => genMinus = updatedTLDs
                    case DomainValidatorArrayType.GenericPlus => genPlus = updatedTLDs
                    case DomainValidatorArrayType.LocalMinus => localMinus = updatedTLDs
                    case DomainValidatorArrayType.LocalPlus => localPlus = updatedTLDs
                    case _ => ()
                }
            }
        }

        // init the instance overrides
        countryCodeTLDsMinus = ccMinus
        countryCodeTLDsPlus = ccPlus
        genericTLDsMinus = genMinus
        genericTLDsPlus = genPlus
        localTLDsMinus = localMinus
        localTLDsPlus = localPlus

        domainRegex = RegexValidator(DOMAIN_NAME_REGEX)
    }

    private static func ensureGenericSet(): HashSet<String> {
        if (let Some(s) <- GENERIC_TLDS_SET) {
            return s
        }
        synchronized(TLD_SETS_LOCK) {
            if (let Some(s2) <- GENERIC_TLDS_SET) {
                return s2
            }
            let s = HashSet<String>(DomainValidatorData.GENERIC_TLDS)
            GENERIC_TLDS_SET = Some(s)
            s
        }
    }

    private static func ensureCountrySet(): HashSet<String> {
        if (let Some(s) <- COUNTRY_CODE_TLDS_SET) {
            return s
        }
        synchronized(TLD_SETS_LOCK) {
            if (let Some(s2) <- COUNTRY_CODE_TLDS_SET) {
                return s2
            }
            let s = HashSet<String>(DomainValidatorData.COUNTRY_CODE_TLDS)
            COUNTRY_CODE_TLDS_SET = Some(s)
            s
        }
    }

    private func ensureGenericPlusSet(): HashSet<String> {
        if (let Some(s) <- genericTLDsPlusSet) {
            return s
        }
        let s = HashSet<String>(genericTLDsPlus)
        genericTLDsPlusSet = Some(s)
        s
    }

    private func ensureGenericMinusSet(): HashSet<String> {
        if (let Some(s) <- genericTLDsMinusSet) {
            return s
        }
        let s = HashSet<String>(genericTLDsMinus)
        genericTLDsMinusSet = Some(s)
        s
    }

    private func ensureCountryPlusSet(): HashSet<String> {
        if (let Some(s) <- countryCodeTLDsPlusSet) {
            return s
        }
        let s = HashSet<String>(countryCodeTLDsPlus)
        countryCodeTLDsPlusSet = Some(s)
        s
    }

    private func ensureCountryMinusSet(): HashSet<String> {
        if (let Some(s) <- countryCodeTLDsMinusSet) {
            return s
        }
        let s = HashSet<String>(countryCodeTLDsMinus)
        countryCodeTLDsMinusSet = Some(s)
        s
    }

    private func containsInfrastructure(key: String): Bool {
        DomainValidatorData.INFRASTRUCTURE_TLDS.contains(key)
    }

    private func containsLocal(key: String): Bool {
        (DomainValidatorData.LOCAL_TLDS.contains(key) || localTLDsPlus.contains(key)) && !localTLDsMinus.contains(key)
    }

    private func containsCountry(key: String): Bool {
        let setContains = ensureCountrySet().contains(key)
        let plusSetContains = ensureCountryPlusSet().contains(key)
        let minusSetContains = ensureCountryMinusSet().contains(key)
        (setContains || plusSetContains) && !minusSetContains
    }

    private func containsGeneric(key: String): Bool {
        let setContains = ensureGenericSet().contains(key)
        let plusSetContains = ensureGenericPlusSet().contains(key)
        let minusSetContains = ensureGenericMinusSet().contains(key)
        (setContains || plusSetContains) && !minusSetContains
    }

    private func normalizeTldKey(tld: String): String {
        let ascii = DomainValidator.unicodeToASCII(Option<String>.Some(tld)) ?? tld
        chompLeadingDot(ascii).toAsciiLower()
    }

    private func chompLeadingDot(str: String): String {
        return str.removePrefix(".")
    }

    /**
     * Gets a copy of an instance level internal array.
     * @param table the array type (any of the enum values)
     * @return a copy of the array
     * @throws IllegalArgumentException if the table type is unexpected, e.g. GENERIC_RO
     */
    public func getOverrides(table: DomainValidatorArrayType): Array<String> {
        let copy = match (table) {
            case DomainValidatorArrayType.CountryCodeMinus => countryCodeTLDsMinus

            case DomainValidatorArrayType.CountryCodePlus => countryCodeTLDsPlus

            case DomainValidatorArrayType.GenericMinus => genericTLDsMinus

            case DomainValidatorArrayType.GenericPlus => genericTLDsPlus

            case DomainValidatorArrayType.LocalMinus => localTLDsMinus

            case DomainValidatorArrayType.LocalPlus => localTLDsPlus

            case _ => throw IllegalArgumentException(UNEXPECTED_ENUM_VALUE + table.toString())
        }
        return copy.clone()
    }

    /**
     * Does this instance allow local addresses?
     *
     * @return true if local addresses are allowed.
     */
    public func isAllowLocal(): Bool {
        return this.allowLocal
    }

    /**
     * Returns true if the specified <code>String</code> parses
     * as a valid domain name with a recognized top-level domain.
     * The parsing is case-insensitive.
     * @param domain the parameter to check for domain name syntax
     * @return true if the parameter is a valid domain name
     */
    public func isValid(domain: Option<String>): Bool {
        let asciiDomain = unicodeToASCII(domain)

        func defaultAnswer() {
            return allowLocal && hostnameRegex.isValid(asciiDomain)
        }

        var groups: Option<Array<String>> = Option<Array<String>>.None
        match (asciiDomain) {
            case Option<String>.None => return false

            case Option<String>.Some(d: String) =>
                // hosts must be equally reachable via punycode and Unicode
                // Unicode is never shorter than punycode, so check punycode
                // if domain did not convert, then it will be caught by ASCII
                // checks in the regexes below
                if (d.size > MAX_DOMAIN_LENGTH) {
                    return false
                }
                groups = domainRegex.matchCj(asciiDomain)
        }

        match (groups) {
            case Option<Array<String>>.None => return defaultAnswer()

            case Option<Array<String>>.Some(g: Array<String>) =>
                if (g.size > 0) {
                    return isValidTld(g[0])
                } else {
                    return defaultAnswer()
                }
        }
    }

    /**
     * Returns true if the specified <code>String</code> matches any
     * IANA-defined country code top-level domain. Leading dots are
     * ignored if present. The search is case-insensitive.
     * @param ccTld the parameter to check for country code TLD status, not null
     * @return true if the parameter is a country code TLD
     */
    public func isValidCountryCodeTld(ccTld: String): Bool {
        containsCountry(normalizeTldKey(ccTld))
    }

    /**
     * Returns true if the specified <code>String</code> matches any
     * IANA-defined generic top-level domain. Leading dots are ignored
     * if present. The search is case-insensitive.
     * @param gTld the parameter to check for generic TLD status, not null
     * @return true if the parameter is a generic TLD
     */
    public func isValidGenericTld(gTld: String): Bool {
        containsGeneric(normalizeTldKey(gTld))
    }

    /**
     * Returns true if the specified <code>String</code> matches any
     * IANA-defined infrastructure top-level domain. Leading dots are
     * ignored if present. The search is case-insensitive.
     * @param iTld the parameter to check for infrastructure TLD status, not null
     * @return true if the parameter is an infrastructure TLD
     */
    public func isValidInfrastructureTld(iTld: String): Bool {
        containsInfrastructure(normalizeTldKey(iTld))
    }

    /**
     * Returns true if the specified <code>String</code> matches any
     * widely used "local" domains (localhost or localdomain). Leading dots are
     * ignored if present. The search is case-insensitive.
     * @param lTld the parameter to check for local TLD status, not null
     * @return true if the parameter is an local TLD
     */
    public func isValidLocalTld(lTld: String): Bool {
        containsLocal(normalizeTldKey(lTld))
    }

    /**
     * Returns true if the specified <code>String</code> matches any
     * IANA-defined top-level domain. Leading dots are ignored if present.
     * The search is case-insensitive.
     * <p>
     * If allowLocal is true, the TLD is checked using {@link #isValidLocalTld(String)}.
     * The TLD is then checked against {@link #isValidInfrastructureTld(String)},
     * {@link #isValidGenericTld(String)} and {@link #isValidCountryCodeTld(String)}
     * @param tld the parameter to check for TLD status, not null
     * @return true if the parameter is a TLD
     */
    public func isValidTld(tld: String): Bool {
        let key = normalizeTldKey(tld)
        if (key.isEmpty()) {
            return false
        }
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" operations reduces code readability.
        if (allowLocal && containsLocal(key)) { // cjlint-ignore !G.EXP.03
            return true
        }
        if (containsInfrastructure(key)) {
            return true
        }
        if (containsGeneric(key)) {
            return true
        }
        if (containsCountry(key)) {
            return true
        }

        return false
    }
}

@Derive[ToString]
public enum DomainValidatorArrayType {
    /** Update (or get a copy of) the GENERIC_TLDS_PLUS table containing additonal generic TLDs */
    | GenericPlus
    /** Update (or get a copy of) the GENERIC_TLDS_MINUS table containing deleted generic TLDs */
    | GenericMinus
    /** Update (or get a copy of) the COUNTRY_CODE_TLDS_PLUS table containing additonal country code TLDs */
    | CountryCodePlus
    /** Update (or get a copy of) the COUNTRY_CODE_TLDS_MINUS table containing deleted country code TLDs */
    | CountryCodeMinus
    /** Gets a copy of the generic TLDS table */
    | GenericRo
    /** Gets a copy of the country code table */
    | CountryCodeRo
    /** Gets a copy of the infrastructure table */
    | InfrastructureRo
    /** Gets a copy of the local table */
    | LocalRo
    /**
     * Update (or get a copy of) the LOCAL_TLDS_PLUS table containing additional local TLDs
     * @since 1.7
     */
    | LocalPlus
    /**
     * Update (or get a copy of) the LOCAL_TLDS_MINUS table containing deleted local TLDs
     * @since 1.7
     */
    | LocalMinus
}

@Derive[ToString]
public struct DomainValidatorItem {
    DomainValidatorItem(let itemType: DomainValidatorArrayType, let values: Array<String>) {
    }
}
