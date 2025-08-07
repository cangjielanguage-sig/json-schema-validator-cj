package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaSuiteExtrasTest(): TestSuite {
    JsonSchemaSuiteExtrasTest().initTestSuite()
}

public class JsonSchemaSuiteExtrasTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaSuiteExtrasTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        // cjlint-ignore -start !G.FUN.01
        get() {
            var testSuiteParams = Array<TestSuiteParam>()
            testSuiteParams = [
                TestSuiteParam(
                    "Test Suite Extras - Draft 4",
                    VersionFlag.V4,
                    "../test/resources/draft4",
                    skipTests: ArrayList<SkipFile>([
                        SkipFile("complex.json", [SkipTestCase("test on complex schema", specs: ["test on complex schema"])]),
                        SkipFile("relativeRefRemote.json", [
                            SkipTestCase("remote ref",
                                specs: [
                                    "remote ref valid",
                                    "remote ref invalid"]),
                            SkipTestCase("fragment within remote ref",
                                specs: [
                                    "remote fragment valid",
                                    "remote fragment invalid"]),
                            SkipTestCase("ref within remote ref",
                                specs: [
                                    "ref within ref valid",
                                    "ref within ref invalid"]),
                            SkipTestCase("change resolution scope",
                                specs: [
                                    "changed scope ref valid",
                                    "changed scope ref invalid"]),
                            SkipTestCase("sub directory reference with ref",
                                specs: [
                                    "remote fragment valid",
                                    "remote fragment invalid"]),
                            SkipTestCase("domain reference with ref",
                                specs: [
                                    "remote ref valid",
                                    "remote ref invalid"])])
                    ]),
                    skipByFiles: ArrayList<String>([
                        "test/resources/draft4/extra/classpath/schema.json", // No support for JAVA classpath in Cangjie
                        "test/resources/draft4/extra/classpath/sub-schema.json" // No support for JAVA classpath in Cangjie
                    ])
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 6",
                    VersionFlag.V6,
                    "../test/resources/draft6"
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 7",
                    VersionFlag.V7,
                    "../test/resources/draft7",
                    skipTests: ArrayList<SkipFile>([
                        SkipFile("issue386.json", [SkipTestCase("issue386", specs: [
                            "address5",
                            "invalid through first then"])])
                    ])
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/draft2019-09"
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 2020-12",
                    VersionFlag.V202012,
                    "../test/resources/draft2020-12",
                    skipTests: ArrayList<SkipFile>([
                        SkipFile("issue495.json", [
                            SkipTestCase("issue495 using ECMA-262", specs: [ // No support in Cangjie regex engine
                                "embedded newline",
                                "leading newline"]),
                            SkipTestCase("issue495 using Java Pattern", specs: [ // No support in Cangjie regex engine
                                "embedded newline",
                                "leading newline"])]),
                        SkipFile("issue656.json", [
                            SkipTestCase("issue656 - Should be valid to one and only one of schema, but more than one are valid error",
                                specs: ["Sample 2"])]),
                        SkipFile("prefixItemsException/prefixItemsException.json", [
                            SkipTestCase("no prefix items, exception testing",
                                specs: ["zero elements"])])
                    ]),
                    skipByFiles: ArrayList<String>([])

                )
            ]

            // TODO: Uncomment this to enable all tests
            // for (i in 0..testSuiteParams.size) {
            //     testSuiteParams[i].skipTests.clear()
            // }

            return testSuiteParams

        }
        // cjlint-ignore -end !G.FUN.01
    }
}
