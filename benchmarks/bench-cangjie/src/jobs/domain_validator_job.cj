package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.DomainValidator

public class DomainValidatorJob <: BenchmarkJob {
    private let internetValidator = DomainValidator.getInstance(false)
    private let localValidator = DomainValidator.getInstance(true)

    public override func runIteration(): Unit {
        validateInternetDomains()
        validateLocalDomains()
        validateTopLevelDomains()
    }

    private func validateInternetDomains(): Unit {
        for ((domain, expected) in INTERNET_CASES) {
            let actual = internetValidator.isValid(domain)
            if (actual != expected) {
                throw IllegalStateException(
                    "Unexpected domain validation result for ${domain}: expected ${expected}, got ${actual}")
            }
        }
    }

    private func validateLocalDomains(): Unit {
        for ((domain, expected) in LOCAL_CASES) {
            let actual = localValidator.isValid(domain)
            if (actual != expected) {
                throw IllegalStateException(
                    "Unexpected local domain validation result for ${domain}: expected ${expected}, got ${actual}")
            }
        }
    }

    private func validateTopLevelDomains(): Unit {
        for ((tld, expected) in GENERIC_TLDS) {
            let actual = internetValidator.isValidGenericTld(tld)
            if (actual != expected) {
                throw IllegalStateException(
                    "Generic TLD check for ${tld} mismatch: expected ${expected}, got ${actual}")
            }
        }
        for ((tld, expected) in COUNTRY_TLDS) {
            let actual = internetValidator.isValidCountryCodeTld(tld)
            if (actual != expected) {
                throw IllegalStateException(
                    "Country code TLD check for ${tld} mismatch: expected ${expected}, got ${actual}")
            }
        }
        for ((tld, expected) in INFRASTRUCTURE_TLDS) {
            let actual = internetValidator.isValidInfrastructureTld(tld)
            if (actual != expected) {
                throw IllegalStateException(
                    "Infrastructure TLD check for ${tld} mismatch: expected ${expected}, got ${actual}")
            }
        }
        for ((tld, expected) in LOCAL_TLDS) {
            let actual = localValidator.isValidLocalTld(tld)
            if (actual != expected) {
                throw IllegalStateException("Local TLD check for ${tld} mismatch: expected ${expected}, got ${actual}")
            }
        }
    }

    private static let INTERNET_CASES: Array<(?String, Bool)> = [
        ("example.com", true),
        ("президент.рф", true),
        ("xn--d1abbgf6aiiy.xn--p1ai", true),
        ("www.xn--bcher-kva.ch", true),
        ("apache.org ", false),
        ("http://www.apache.org", false),
        ("-testdomain.name", false),
        ("91-.ch", false),
        (" ", false),
        (Option.None, false)
    ]

    private static let LOCAL_CASES: Array<(?String, Bool)> = [
        ("localhost", true),
        ("localhost.localdomain", true),
        ("machinename", true),
        ("apache.org", true),
        (" apache.org ", false)
    ]

    private static let GENERIC_TLDS: Array<(String, Bool)> = [
        (".com", true),
        (".name", true),
        (".us", false),
        (".internal", false)
    ]

    private static let COUNTRY_TLDS: Array<(String, Bool)> = [
        (".uk", true),
        (".de", true),
        (".org", false),
        (".zz", false)
    ]

    private static let INFRASTRUCTURE_TLDS: Array<(String, Bool)> = [
        (".arpa", true),
        (".ARPA", true),
        (".com", false)
    ]

    private static let LOCAL_TLDS: Array<(String, Bool)> = [
        (".localhost", true),
        (".localdomain", true),
        (".local", false),
        (".example", false)
    ]
}
