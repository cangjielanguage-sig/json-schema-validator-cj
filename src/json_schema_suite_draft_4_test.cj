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
                    "test/suite/tests/draft4",
                    skipTests: ArrayList<SkipFile>(
                        [
                            SkipFile("optional/format/date-time.json",
                                [SkipTestCase("validation of date-time strings",
                                    specs: ["a valid date-time with a leap second, UTC", // No support for leap second in Cangjie datetime parser
                                        "a valid date-time with a leap second, with minus offset", // No support for leap second in Cangjie datetime parser
                                        // "an invalid offset in date-time string", // Cangjie datetime parser supports wider range of offsets, the test spec "date-time.json" was modified to reflect this
                                        "case-insensitive T and Z"])]), // Cangjie datetime parser has no support for lower-case T and Z
                            SkipFile("optional/format/uri.json",
                                [SkipTestCase("validation of URIs",
                                    specs: ["a valid URL with many special characters" /* stdx.encoding.url.URL.parse rejects the
                                        RFC 3986-valid userinfo of this input ("userinfo contains an invalid encoding sequence");
                                        see the known-upstream-issue note in benchmarks docs */])])
                                ]
                    )
                )
            ]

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
