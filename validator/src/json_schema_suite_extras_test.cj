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
                    "Test Suite Extras - Draft 2020-12",
                    VersionFlag.V202012,
                    "../test/resources/draft2020-12",
                    skipByFiles: ArrayList<String>([
                        // Failed tests
                        "draft2020-12/issue495.json",
                        "draft2020-12/issue656.json",
                        "draft2020-12/invalid-min-max-contains.json",
                        "prefixItemsException/prefixItemsException.json"
                    ])
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/draft2019-09",
                    skipByFiles: ArrayList<String>([
                        // Failed tests
                        "draft2019-09/invalid-min-max-contains.json"
                    ])
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 7",
                    VersionFlag.V7,
                    "../test/resources/draft7",
                    skipByFiles: ArrayList<String>([
                        // Failed tests
                        "draft7/issue386.json"
                    ])
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 6",
                    VersionFlag.V6,
                    "../test/resources/draft6"
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 4",
                    VersionFlag.V4,
                    "../test/resources/draft4",
                    skipByFiles: ArrayList<String>([
                        "draft4/relativeRefRemote.json",
                        // Failed tests
                        "draft4/complex.json",
                        "classpath/schema.json"
                    ])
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
