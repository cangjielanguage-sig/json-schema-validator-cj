package jsonschemavalidator

import std.collection.ArrayList
import std.convert.Parsable
import std.convert.RadixConvertible
import std.regex.Regex
import std.unicode.UnicodeStringExtension

/**
 * @brief Utility class for validating IP addresses (IPv4 and IPv6).
 *
 * This class provides methods to validate both IPv4 and IPv6 addresses
 * with comprehensive checking of address formats, ranges, and special cases.
 * It supports zone IDs for IPv6 addresses and handles compressed zero notation.
 *
 * @see JsonSchema
 * @see FormatValidator
 */
public class InetAddressValidator {
    static const MAX_BYTE: UInt8 = 128
    static const BASE_16 = 16
    static const IPV4_REGEX = "^(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})\\.(\\d{1,3})$"
    static const IPV6_MAX_HEX_GROUPS = 8
    static const IPV6_MAX_HEX_DIGITS_PER_GROUP = 4

    static let DIGITS_PATTERN = Regex("\\d{1,3}")

    static let ID_CHECK_PATTERN = Regex("^[^^\\s/%]+$")

    static let IPV4_VALIDATOR = RegexValidator(IPV4_REGEX)

    static let INSTANCE = InetAddressValidator()

    /**
     * @brief Gets the singleton instance of InetAddressValidator.
     *
     * @return the singleton instance
     */
    public static func getInstance(): InetAddressValidator {
        return INSTANCE
    }

    /**
     * @brief Validates if the given address is a valid IP address (IPv4 or IPv6).
     *
     * @param inetAddress the address to validate
     * @return true if the address is valid, false otherwise
     */
    public func isValid(inetAddress: Option<String>): Bool {
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" opeartions reduces code readability.
        return isValidInet4Address(inetAddress) || isValidInet6Address(inetAddress) // cjlint-ignore !G.EXP.03
    }

    /**
     * @brief Validates if the given address is a valid IPv4 address.
     *
     * @param inet4Address the IPv4 address to validate
     * @return true if the address is a valid IPv4 address, false otherwise
     */
    public func isValidInet4Address(inet4Address: Option<String>): Bool {
        let matcher = IPV4_VALIDATOR.matchCj(inet4Address)

        match (matcher) {
            case Option<Array<String>>.None => return false

            case Option<Array<String>>.Some(ipSegments: Array<String>) =>
                if (ipSegments.isEmpty()) {
                    return true
                }
                for (segment in ipSegments) {
                    if (segment.isBlank() || (segment.size > 1 && segment.startsWith("0"))) {
                        return false
                    }

                    let ipSegement = UInt8.tryParse(segment)
                    if (ipSegement.isNone()) {
                        return false
                    }
                }
                return true
        }
    }

    static func removeLastEmptyItems(inputArray: Array<String>): ArrayList<String> {
        var i = inputArray.size - 1
        while (i >= 0 && inputArray[i].isEmpty()) {
            i--
        }

        if (i < 0) {
            return ArrayList<String>()
        }

        let outputArray = inputArray.slice(0, i + 1)
        return ArrayList<String>(outputArray)
    }

    /**
     * @brief Validates if the given address is a valid IPv6 address.
     *
     * @param inet6Address the IPv6 address to validate
     * @return true if the address is a valid IPv6 address, false otherwise
     */
    public func isValidInet6Address(inet6Address: Option<String>): Bool {
        match (inet6Address) {
            case Option<String>.None => return false
            case Option<String>.Some(addr: String) =>
                if (addr.isBlank()) {
                    return false
                }
                let parts: Array<String> = addr.split("/", -1)
                if (parts.size > 2) {
                    return false
                }

                if (parts.size == 2) {
                    if (!DIGITS_PATTERN.matches(parts[1])) {
                        return false
                    }

                    let bits: Option<UInt8> = UInt8.tryParse(parts[1])
                    match (bits) {
                        case Option<UInt8>.None => return false

                        case Option<UInt8>.Some(b: UInt8) =>
                            if (b > MAX_BYTE) {
                                return false
                            }
                    }
                }

                // remove zone-id
                let partsWithoutZoneIds = parts[0].split("%", -1)
                if (partsWithoutZoneIds.size > 2) {
                    return false
                }

                // The id syntax is implementation independent, but it presumably cannot allow:
                // whitespace, '/' or '%'

                if (partsWithoutZoneIds.size == 2 && !ID_CHECK_PATTERN.matches(partsWithoutZoneIds[1])) {
                    // invalid id
                    return false
                }

                return validateOctets(partsWithoutZoneIds[0])
        }
    }

    private func validateOctets(realAddress: String): Bool {
        let containsCompressedZeroes = realAddress.contains("::")

        if (containsCompressedZeroes && realAddress.indexOf("::") != realAddress.lastIndexOf("::")) {
            return false
        }

        if (realAddress.startsWith(":") && !realAddress.startsWith("::") || realAddress.endsWith(":") &&
            !realAddress.endsWith("::")) {
            return false
        }

        var octets: Array<String> = realAddress.split(":", -1)
        let octetList = removeLastEmptyItems(octets)

        if (containsCompressedZeroes) {
            if (realAddress.endsWith("::")) {
                // String.split() drops ending empty segments
                octetList.add(String.empty)
            } else if (realAddress.startsWith("::") && !octetList.isEmpty()) {
                octetList.remove(at: 0)
            }
        }
        octets = octetList.toArray()
        if (octets.size > IPV6_MAX_HEX_GROUPS) {
            return false
        }

        var validOctets = getNumberOfValidOctets(octets)
        if (validOctets < 0) {
            return false
        }
        return /* Less hex groups */ validOctets <= IPV6_MAX_HEX_GROUPS && /* More hex groups */ (validOctets >= IPV6_MAX_HEX_GROUPS || containsCompressedZeroes)
    }

    private func getNumberOfValidOctets(octets: Array<String>): Int64 {
        var validOctets = 0
        // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/85 // cjlint-ignore !G.OTH.03 documentation link
        // Cangjie: cjlint generates misleading warning for the variable before the for loop
        var emptyOctets = 0 // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
        for (index in 0..octets.size) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let octet = octets[index]
            if (octet.isEmpty()) {
                emptyOctets++
                if (emptyOctets > 1) {
                    return -1
                }
            } else {
                emptyOctets = 0
                // Is last chunk an IPv4 address?
                if (index == octets.size - 1 && octet.contains(".")) {
                    let isValidInet4AddressSVP = isValidInet4Address(octet)
                    if (!isValidInet4AddressSVP) {
                        return -1
                    }
                    validOctets += 2
                    continue
                }
                if (octet.size > IPV6_MAX_HEX_DIGITS_PER_GROUP) {
                    return -1
                }
                let octetInt = UInt16.tryParse(octet, radix: BASE_16)
                if (octetInt.isNone()) {
                    return -1
                }
            }
            validOctets++
        }
        return validOctets
    }
}
