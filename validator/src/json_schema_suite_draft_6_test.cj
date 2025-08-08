package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaSuiteDraft6Test(): TestSuite {
    JsonSchemaSuiteDraft6Test().initTestSuite()
}

public class JsonSchemaSuiteDraft6Test <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaSuiteDraft6Test"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            var testSuiteParams = Array<TestSuiteParam>()
            testSuiteParams = [
                TestSuiteParam(
                    "Test Suite: Draft 6",
                    VersionFlag.V6,
                    "../test/suite/tests/draft6",
                    skipTests: ArrayList<SkipFile>([
                        SkipFile("optional/format/date-time.json", [
                            SkipTestCase("validation of date-time strings",
                                specs: [
                                    "a valid date-time with a leap second, UTC", // No support for leap second in Cangjie datetime parser
                                    "a valid date-time with a leap second, with minus offset", // No support for leap second in Cangjie datetime parser
                                    // "an invalid offset in date-time string", // Cangjie datetime parser supports wider range of offsets, the test spec "date-time.json" was modified to reflect this
                                    "case-insensitive T and Z"])]) // Cangjie datetime parser has no support for lower-case T and Z
                    ])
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
