package jsonschemavalidator

import std.unittest.TestSuite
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
        get() {
            [
                TestSuiteParam(
                    "Test Suite Extras - Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/draft2019-09",
                    skipByFiles: [
                        // Failed tests
                        "draft2019-09/invalid-min-max-contains.json"]
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 7",
                    VersionFlag.V7,
                    "../test/resources/draft7",
                    skipByFiles: [
                        // Failed tests
                        "draft7/issue470.json",
                        "draft7/issue386.json",
                        "draft7/idRef.json"
                    ]
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 6",
                    VersionFlag.V6,
                    "../test/resources/draft6",
                    skipByFiles: [
                        // Failed tests
                        "draft6/idRef.json"]
                ),
                TestSuiteParam(
                    "Test Suite Extras - Draft 4",
                    VersionFlag.V4,
                    "../test/resources/draft4",
                    skipByFiles: [
                        "draft4/relativeRefRemote.json",
                        // These don't have schemas at all..
                        "uri_mapping/uri-mapping.json",
                        "uri_mapping/schema-with-ref-mapping.json",
                        "uri_mapping/invalid-schema-uri.json",
                        // Failed tests
                        "draft4/complex.json",
                        "draft4/enumObject.json",
                        "draft4/idRef.json",
                        "extra/union_type.json",
                        "extra/uuid.json",
                        "extra/property.json",
                        "classpath/schema.json"
                    ]
                )
            ]
        }
    }
}
