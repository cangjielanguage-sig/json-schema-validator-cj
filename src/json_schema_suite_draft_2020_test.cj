package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaSuiteDraft2020Test(): TestSuite {
    JsonSchemaSuiteDraft2020Test().initTestSuite()
}

public class JsonSchemaSuiteDraft2020Test <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaSuiteDraft2020Test"
        }
    }

    // cjlint-ignore -start !G.FUN.01
    protected prop testParams: Array<TestSuiteParam> {
        get() {
            var testSuiteParams = Array<TestSuiteParam>()
            testSuiteParams = [
                TestSuiteParam(
                    "Test Suite: Draft 2020-12",
                    VersionFlag.V202012,
                    "test/suite/tests/draft2020-12",
                    skipTests: ArrayList<SkipFile>(
                        [
                            SkipFile("optional/format/idn-hostname.json",
                                [SkipTestCase("validation of internationalized host names",
                                    specs: [
                                        // There is no full Unicode support in Cangjie
                                        "illegal first char U+302E Hangul single dot tone mark",
                                        "contains illegal char U+302E Hangul single dot tone mark", "invalid Punycode",
                                        "U-label contains \"--\" in the 3rd and 4th position",
                                        "Begins with a Spacing Combining Mark", "Begins with a Nonspacing Mark",
                                        "Begins with an Enclosing Mark",
                                        "Exceptions that are DISALLOWED, right-to-left chars",
                                        "Exceptions that are DISALLOWED, left-to-right chars",
                                        "MIDDLE DOT with no preceding 'l'", "MIDDLE DOT with nothing preceding",
                                        "MIDDLE DOT with no following 'l'", "MIDDLE DOT with nothing following",
                                        "Greek KERAIA not followed by Greek", "Greek KERAIA not followed by anything",
                                        "Hebrew GERESH not preceded by Hebrew", "Hebrew GERESH not preceded by anything",
                                        "Hebrew GERSHAYIM not preceded by Hebrew",
                                        "Hebrew GERSHAYIM not preceded by anything",
                                        "KATAKANA MIDDLE DOT with no Hiragana, Katakana, or Han",
                                        "KATAKANA MIDDLE DOT with no other characters",
                                        "Arabic-Indic digits mixed with Extended Arabic-Indic digits",
                                        "ZERO WIDTH JOINER not preceded by Virama",
                                        "ZERO WIDTH JOINER not preceded by anything", "single label starting with digit"])]),
                            SkipFile(
                                "optional/format/time.json",
                                [
                                    SkipTestCase(
                                        "validation of time strings",
                                        specs: [
                                            "a valid time string with leap second, Zulu", // No support for leap second in Cangjie datetime parser
                                            "valid leap second, zero time-offset", // No support for leap second in Cangjie datetime parser
                                            "valid leap second, positive time-offset", // No support for leap second in Cangjie datetime parser
                                            "valid leap second, large positive time-offset", // No support for leap second in Cangjie datetime parser
                                            "valid leap second, negative time-offset", // No support for leap second in Cangjie datetime parser
                                            "valid leap second, large negative time-offset", // No support for leap second in Cangjie datetime parser
                                            "a valid time string with case-insensitive Z" // Cangjie datetime parser has no support for lower-case T and Z
                                            // "an invalid time string with invalid time numoffset hour" // Cangjie datetime parser supports wider range of offsets, the test spec "date-time.json" was modified to reflect this
                                        ]
                                    )
                                ]
                            ),
                            SkipFile("optional/format/idn-email.json",
                                [SkipTestCase("validation of an internationalized e-mail addresses",
                                    specs: ["a valid idn e-mail (example@example.test in Hangul)"])]), // There is no full Unicode support in Cangjie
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
                                        see the known-upstream-issue note in benchmarks docs */])]),
                            SkipFile("optional/format/iri.json",
                                [SkipTestCase("validation of IRIs",
                                    specs: ["a valid IRI with many special characters" /* Same stdx.encoding.url.URL.parse
                                        userinfo issue as uri.json above */])]),
                            SkipFile("optional/format-assertion.json",
                                [SkipTestCase("schema that uses custom metaschema with format-assertion: false",
                                    specs: ["format-assertion: false: invalid string"]),
                                    SkipTestCase("schema that uses custom metaschema with format-assertion: true",
                                    specs: ["format-assertion: true: invalid string"])])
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
    // cjlint-ignore -end !G.FUN.01
}
