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
                                    "invalid non-ASCII '৪' (a Bengali 4) in time portion",
                                    "a valid date-time with a leap second, UTC",
                                    "a valid date-time with a leap second, with minus offset",
                                    "case-insensitive T and Z"])]),
                        SkipFile("optional/format/uri.json",
                            [SkipTestCase("validation of URIs",
                                specs: ["an invalid protocol-relative URI Reference",
                                    "an invalid relative URI Reference", "an invalid URI",
                                    "an invalid URI though valid URI reference", "an invalid URI with spaces",
                                    "an invalid URI with spaces and missing scheme",
                                    "an invalid URI with comma in scheme"])]),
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
