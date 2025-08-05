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
                        SkipFile("vocabulary.json", [
                            SkipTestCase("schema that uses custom metaschema with with no validation vocabulary",
                                specs: [
                                    "no validation: invalid number, but it still validates"])]),
                        SkipFile("optional/format/idn-hostname.json", [
                            SkipTestCase("validation of internationalized host names",
                                specs: ["illegal first char U+302E Hangul single dot tone mark",
                                       "contains illegal char U+302E Hangul single dot tone mark",
                                       "invalid Punycode",
                                       "U-label contains \"--\" in the 3rd and 4th position",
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
                                       "ZERO WIDTH JOINER not preceded by anything",
                                       "single label starting with digit"])]),
                        SkipFile("optional/format/duration.json", [
                            SkipTestCase("validation of duration strings",
                                specs: ["no elements present",
                                       "no time elements present",
                                       "no date or time elements present"])]),
                        SkipFile("optional/format/time.json", [
                            SkipTestCase("validation of time strings",
                                specs: ["a valid time string",
                                       "a valid time string with leap second, Zulu",
                                       "valid leap second, zero time-offset",
                                       "valid leap second, positive time-offset",
                                       "valid leap second, large positive time-offset",
                                       "valid leap second, negative time-offset",
                                       "valid leap second, large negative time-offset",
                                       "a valid time string with second fraction",
                                       "a valid time string with precise second fraction",
                                       "a valid time string with plus offset",
                                       "a valid time string with minus offset",
                                       "a valid time string with case-insensitive Z"])]),
                        SkipFile("optional/format/idn-email.json", [
                            SkipTestCase("validation of an internationalized e-mail addresses",
                                specs: ["a valid idn e-mail (example@example.test in Hangul)"])]),
                        SkipFile("optional/format/date-time.json", [
                            SkipTestCase("validation of date-time strings",
                                specs: ["a valid date-time with a leap second, UTC",
                                       "a valid date-time with a leap second, with minus offset",
                                       "an invalid offset in date-time string",
                                       "case-insensitive T and Z"])]),
                        SkipFile("optional/format/iri.json", [
                            SkipTestCase("validation of IRIs",
                                specs: ["a valid IRI based on IPv6"])]),
                        SkipFile("optional/format-assertion.json", [
                            SkipTestCase("schema that uses custom metaschema with format-assertion: false",
                                specs: ["format-assertion: false: invalid string"]),
                            SkipTestCase("schema that uses custom metaschema with format-assertion: true",
                                specs: ["format-assertion: true: invalid string"])]),
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: [
                                    "property order of array of objects is ignored",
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
