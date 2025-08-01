package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaSuiteDraft4Test(): TestSuite {
    JsonSchemaSuiteDraft4Test().initTestSuite()
}

public class JsonSchemaSuiteDraft4Test <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaSuiteDraft4Test"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            var testSuiteParams = Array<TestSuiteParam>()
            testSuiteParams = [
                TestSuiteParam(
                    "Test Suite: Draft 4",
                    VersionFlag.V4,
                    "../test/suite/tests/draft4",
                    skipTests: ArrayList<SkipFile>([
                        SkipFile("optional/format/email.json",
                            [SkipTestCase("validation of e-mail addresses",
                                specs: ["an invalid e-mail address", "dot before local part is not valid",
                                    "dot after local part is not valid",
                                    "two subsequent dots inside local part are not valid"])]),
                        SkipFile("optional/format/ipv4.json",
                            [SkipTestCase("validation of IP addresses",
                                specs: ["an IP address with too many components",
                                    "an IP address with out-of-range values", "an IP address without 4 components",
                                    "an IP address as an integer", "an IP address as an integer (decimal)",
                                    "invalid leading zeroes, as they are treated as octals",
                                    "invalid non-ASCII '২' (a Bengali 2)", "netmask is not a part of ipv4 address"])]),
                        SkipFile("optional/format/date-time.json",
                            [SkipTestCase("validation of date-time strings",
                                specs: ["an invalid date-time past leap second, UTC",
                                    "an invalid date-time with leap second on a wrong minute, UTC",
                                    "an invalid date-time with leap second on a wrong hour, UTC",
                                    "an invalid day in date-time string", "an invalid offset in date-time string",
                                    "an invalid closing Z after time-zone offset", "an invalid date-time string",
                                    "only RFC3339 not all of ISO 8601 are valid", "invalid non-padded month dates",
                                    "invalid non-padded day dates",
                                    "invalid non-ASCII '৪' (a Bengali 4) in date portion",
                                    "invalid non-ASCII '৪' (a Bengali 4) in time portion"])]),
                        SkipFile("optional/format/hostname.json",
                            [SkipTestCase("validation of host names",
                                specs: ["a host name starting with an illegal character",
                                    "a host name containing illegal characters", "a host name with a component too long",
                                    "starts with hyphen", "ends with hyphen", "starts with underscore",
                                    "ends with underscore", "contains underscore", "exceeds maximum label length"])]),
                        SkipFile("optional/format/uri.json",
                            [SkipTestCase("validation of URIs",
                                specs: ["an invalid protocol-relative URI Reference",
                                    "an invalid relative URI Reference", "an invalid URI",
                                    "an invalid URI though valid URI reference", "an invalid URI with spaces",
                                    "an invalid URI with spaces and missing scheme",
                                    "an invalid URI with comma in scheme"])]),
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
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: ["property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])])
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
