package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaSuiteTest(): TestSuite {
    JsonSchemaSuiteTest().initTestSuite()
}

public class JsonSchemaSuiteTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaSuiteTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            var testSuiteParams = Array<TestSuiteParam>()
            testSuiteParams = [
                TestSuiteParam(
                    "Test Suite: Draft 2020-12",
                    VersionFlag.V202012,
                    "../test/suite/tests/draft2020-12",
                    skipTests: ArrayList<SkipFile>([
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: [
                                    "property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])]),
                        SkipFile("type.json", [
                            SkipTestCase("integer type matches integers",
                                specs: [
                                    "a float with zero fractional part is an integer"])]),
                        SkipFile("vocabulary.json", [
                            SkipTestCase("schema that uses custom metaschema with with no validation vocabulary",
                                specs: [
                                    "no validation: invalid number, but it still validates"])]),
                        SkipFile("optional/format/iri-reference.json", [
                            SkipTestCase("validation of IRI References",
                                specs: ["an invalid IRI Reference", "an invalid IRI fragment"])]),
                        SkipFile("optional/format/json-pointer.json", [
                            SkipTestCase("validation of JSON-pointers (JSON String Representation)",
                                specs: ["not a valid JSON-pointer (~ not escaped)",
                                       "not a valid JSON-pointer (URI Fragment Identifier) #1",
                                       "not a valid JSON-pointer (URI Fragment Identifier) #2", 
                                       "not a valid JSON-pointer (URI Fragment Identifier) #3",
                                       "not a valid JSON-pointer (some escaped, but not all) #1",
                                       "not a valid JSON-pointer (some escaped, but not all) #2",
                                       "not a valid JSON-pointer (wrong escape character) #1",
                                       "not a valid JSON-pointer (wrong escape character) #2",
                                       "not a valid JSON-pointer (multiple characters not escaped)",
                                       "not a valid JSON-pointer (isn't empty nor starts with /) #1",
                                       "not a valid JSON-pointer (isn't empty nor starts with /) #2",
                                       "not a valid JSON-pointer (isn't empty nor starts with /) #3"])]),
                        SkipFile("optional/format/idn-hostname.json", [
                            SkipTestCase("validation of internationalized host names",
                                specs: ["illegal first char U+302E Hangul single dot tone mark",
                                       "contains illegal char U+302E Hangul single dot tone mark",
                                       "a host name with a component too long",
                                       "invalid label, correct Punycode",
                                       "invalid Punycode",
                                       "U-label contains \"--\" in the 3rd and 4th position",
                                       "U-label starts with a dash",
                                       "U-label ends with a dash",
                                       "U-label starts and ends with a dash",
                                       "Begins with a Spacing Combining Mark",
                                       "Begins with a Nonspacing Mark",
                                       "Begins with an Enclosing Mark",
                                       "Exceptions that are DISALLOWED, right-to-left chars",
                                       "Exceptions that are DISALLOWED, left-to-right chars",
                                       "MIDDLE DOT with no preceding 'l'",
                                       "MIDDLE DOT with nothing preceding",
                                       "MIDDLE DOT with no following 'l'",
                                       "MIDDLE DOT with nothing following",
                                       "Greek KERAIA not followed by Greek",
                                       "Greek KERAIA not followed by anything",
                                       "Hebrew GERESH not preceded by Hebrew",
                                       "Hebrew GERESH not preceded by anything",
                                       "Hebrew GERSHAYIM not preceded by Hebrew",
                                       "Hebrew GERSHAYIM not preceded by anything",
                                       "KATAKANA MIDDLE DOT with no Hiragana, Katakana, or Han",
                                       "KATAKANA MIDDLE DOT with no other characters",
                                       "Arabic-Indic digits mixed with Extended Arabic-Indic digits",
                                       "ZERO WIDTH JOINER not preceded by Virama",
                                       "ZERO WIDTH JOINER not preceded by anything"])]),
                        SkipFile("optional/format/uri-reference.json", [
                            SkipTestCase("validation of URI References",
                                specs: ["an invalid URI Reference", "an invalid URI fragment"])]),
                        SkipFile("optional/format/email.json", [
                            SkipTestCase("validation of e-mail addresses",
                                specs: ["an invalid e-mail address",
                                       "dot before local part is not valid",
                                       "dot after local part is not valid",
                                       "two subsequent dots inside local part are not valid",
                                       "an invalid domain",
                                       "an invalid IPv4-address-literal"])]),
                        SkipFile("optional/format/regex.json", [
                            SkipTestCase("validation of regular expressions",
                                specs: ["a regular expression with unclosed parens is invalid"])]),
                        SkipFile("optional/format/uri.json", [
                            SkipTestCase("validation of URIs",
                                specs: ["an invalid protocol-relative URI Reference",
                                       "an invalid relative URI Reference",
                                       "an invalid URI",
                                       "an invalid URI though valid URI reference",
                                       "an invalid URI with spaces",
                                       "an invalid URI with spaces and missing scheme",
                                       "an invalid URI with comma in scheme"])]),
                        SkipFile("optional/format/uri-template.json", [
                            SkipTestCase("format: uri-template",
                                specs: ["an invalid uri-template"])]),
                        SkipFile("optional/format/duration.json", [
                            SkipTestCase("validation of duration strings",
                                specs: ["an invalid duration string",
                                       "no elements present",
                                       "no time elements present",
                                       "no date or time elements present",
                                       "elements out of order",
                                       "missing time separator",
                                       "time element in the date position",
                                       "weeks cannot be combined with other units",
                                       "invalid non-ASCII '২' (a Bengali 2)",
                                       "element without unit"])]),
                        SkipFile("optional/format/ipv4.json", [
                            SkipTestCase("validation of IP addresses",
                                specs: ["an IP address with too many components",
                                       "an IP address with out-of-range values",
                                       "an IP address without 4 components",
                                       "an IP address as an integer",
                                       "an IP address as an integer (decimal)",
                                       "invalid leading zeroes, as they are treated as octals",
                                       "invalid non-ASCII '২' (a Bengali 2)",
                                       "netmask is not a part of ipv4 address"])]),
                        SkipFile("optional/format/time.json", [
                            SkipTestCase("validation of time strings",
                                specs: ["invalid time string with extra leading zeros",
                                       "invalid time string with no leading zero for single digit",
                                       "hour, minute, second must be two digits",
                                       "invalid leap second, Zulu (wrong hour)",
                                       "invalid leap second, Zulu (wrong minute)",
                                       "invalid leap second, zero time-offset (wrong hour)",
                                       "invalid leap second, zero time-offset (wrong minute)",
                                       "invalid leap second, positive time-offset (wrong hour)",
                                       "invalid leap second, positive time-offset (wrong minute)",
                                       "invalid leap second, negative time-offset (wrong hour)",
                                       "invalid leap second, negative time-offset (wrong minute)",
                                       "hour, minute in time-offset must be two digits",
                                       "an invalid time string with invalid hour",
                                       "an invalid time string with invalid minute",
                                       "an invalid time string with invalid second",
                                       "an invalid time string with invalid leap second (wrong hour)",
                                       "an invalid time string with invalid leap second (wrong minute)",
                                       "an invalid time string with invalid time numoffset hour",
                                       "an invalid time string with invalid time numoffset minute",
                                       "an invalid time string with invalid time with both Z and numoffset",
                                       "an invalid offset indicator",
                                       "only RFC3339 not all of ISO 8601 are valid",
                                       "no time offset",
                                       "no time offset with second fraction",
                                       "invalid non-ASCII '২' (a Bengali 2)",
                                       "offset not starting with plus or minus",
                                       "contains letters"])]),
                        SkipFile("optional/format/idn-email.json", [
                            SkipTestCase("validation of an internationalized e-mail addresses",
                                specs: ["an invalid idn e-mail address", "an invalid e-mail address"])]),
                        SkipFile("optional/format/date-time.json", [
                            SkipTestCase("validation of date-time strings",
                                specs: ["an invalid date-time past leap second, UTC",
                                       "an invalid date-time with leap second on a wrong minute, UTC",
                                       "an invalid date-time with leap second on a wrong hour, UTC",
                                       "an invalid day in date-time string",
                                       "an invalid offset in date-time string",
                                       "an invalid closing Z after time-zone offset",
                                       "an invalid date-time string",
                                       "only RFC3339 not all of ISO 8601 are valid",
                                       "invalid non-padded month dates",
                                       "invalid non-padded day dates",
                                       "invalid non-ASCII '৪' (a Bengali 4) in date portion",
                                       "invalid non-ASCII '৪' (a Bengali 4) in time portion"])]),
                        SkipFile("optional/format/ipv6.json", [
                            SkipTestCase("validation of IPv6 addresses",
                                specs: ["an IPv6 address with out-of-range values",
                                       "trailing 5 hex symbols is invalid",
                                       "an IPv6 address with too many components",
                                       "an IPv6 address containing illegal characters",
                                       "missing leading octet is invalid",
                                       "missing trailing octet is invalid",
                                       "missing leading octet with omitted octets later",
                                       "two sets of double colons is invalid",
                                       "mixed format with ipv4 section with octet out of range",
                                       "mixed format with ipv4 section with a hex octet",
                                       "triple colons is invalid",
                                       "insufficient octets without double colons",
                                       "no colons is invalid",
                                       "ipv4 is not ipv6",
                                       "ipv4 segment must have 4 octets",
                                       "leading whitespace is invalid",
                                       "trailing whitespace is invalid",
                                       "netmask is not a part of ipv6 address",
                                       "zone id is not a part of ipv6 address",
                                       "a long invalid ipv6, below length limit, first",
                                       "a long invalid ipv6, below length limit, second",
                                       "invalid non-ASCII '৪' (a Bengali 4)",
                                       "invalid non-ASCII '৪' (a Bengali 4) in the IPv4 portion"])]),
                        SkipFile("optional/format/relative-json-pointer.json", [
                            SkipTestCase("validation of Relative JSON Pointers (RJP)",
                                specs: ["an invalid RJP that is a valid JSON Pointer",
                                       "negative prefix",
                                       "explicit positive prefix",
                                       "## is not a valid json-pointer",
                                       "zero cannot be followed by other digits, plus json-pointer",
                                       "zero cannot be followed by other digits, plus octothorpe",
                                       "empty string"])]),
                        SkipFile("optional/format/hostname.json", [
                            SkipTestCase("validation of host names",
                                specs: ["a host name starting with an illegal character",
                                       "a host name containing illegal characters",
                                       "a host name with a component too long",
                                       "starts with hyphen",
                                       "ends with hyphen",
                                       "starts with underscore",
                                       "ends with underscore",
                                       "contains underscore",
                                       "exceeds maximum label length"])]),
                        SkipFile("optional/format/date.json", [
                            SkipTestCase("validation of date strings",
                                specs: ["a invalid date string with 32 days in January",
                                       "a invalid date string with 29 days in February (normal)",
                                       "a invalid date string with 30 days in February (leap)",
                                       "a invalid date string with 32 days in March",
                                       "a invalid date string with 31 days in April",
                                       "a invalid date string with 32 days in May",
                                       "a invalid date string with 31 days in June",
                                       "a invalid date string with 32 days in July",
                                       "a invalid date string with 32 days in August",
                                       "a invalid date string with 31 days in September",
                                       "a invalid date string with 32 days in October",
                                       "a invalid date string with 31 days in November",
                                       "a invalid date string with 32 days in December",
                                       "a invalid date string with invalid month",
                                       "an invalid date string",
                                       "only RFC3339 not all of ISO 8601 are valid",
                                       "non-padded month dates are not valid",
                                       "non-padded day dates are not valid",
                                       "invalid month",
                                       "invalid month-day combination",
                                       "2021 is not a leap year",
                                       "invalid non-ASCII '৪' (a Bengali 4)",
                                       "ISO8601 / non-RFC3339: YYYYMMDD without dashes (2023-03-28)",
                                       "ISO8601 / non-RFC3339: week number implicit day of week (2023-01-02)",
                                       "ISO8601 / non-RFC3339: week number with day of week (2023-03-28)",
                                       "ISO8601 / non-RFC3339: week number rollover to next year (2023-01-01)"])]),
                        SkipFile("optional/format/iri.json", [
                            SkipTestCase("validation of IRIs",
                                specs: ["an invalid IRI based on IPv6",
                                       "an invalid relative IRI Reference",
                                       "an invalid IRI",
                                       "an invalid IRI though valid IRI reference"])]),
                        SkipFile("optional/float-overflow.json", [
                            SkipTestCase("all integers are multiples of 0.5, if overflow is handled",
                                specs: ["valid if optional overflow handling is implemented"])]),
                        SkipFile("optional/format-assertion.json", [
                            SkipTestCase("schema that uses custom metaschema with format-assertion: false",
                                specs: ["format-assertion: false: invalid string"]),
                            SkipTestCase("schema that uses custom metaschema with format-assertion: true",
                                specs: ["format-assertion: true: invalid string"])])
                    ])
                )
            ]

            // TODO: Uncomment this to enable all tests
            // for (i in 0..testSuiteParams.size) {
            //     testSuiteParams[i].skipTests.clear()
            // }

            for (i in 0..testSuiteParams.size) {
                // "bignum.json" is skipped because native Cangjie JSON parser does not support such a big numbers
                testSuiteParams[i].skipTests.add(SkipFile("optional/bignum.json", []))
                // "ecmascript-regex.json" is skipped because ecmascript regex is not supported by Cangjie regex engine
                testSuiteParams[i].skipTests.add(SkipFile("optional/ecmascript-regex.json", []))
            }

            return testSuiteParams
        }
    }
}
