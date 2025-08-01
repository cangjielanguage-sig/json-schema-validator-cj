package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaResourceTest(): TestSuite {
    JsonSchemaResourceTest().initTestSuite()
}

public class JsonSchemaResourceTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaResourceTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            [
                TestSuiteParam(
                    "Resources: Draft 4",
                    VersionFlag.V4,
                    "../test/resources/draft4",
                    skipTests: [
                        SkipFile("complex.json", [SkipTestCase("test on complex schema", specs: ["test on complex schema"])]),
                        SkipFile("relativeRefRemote.json", [
                            SkipTestCase("remote ref",
                                specs: ["remote ref valid", "remote ref invalid"]),
                            SkipTestCase("fragment within remote ref",
                                specs: ["remote fragment valid", "remote fragment invalid"]),
                            SkipTestCase("ref within remote ref",
                                specs: ["ref within ref valid", "ref within ref invalid"]),
                            SkipTestCase("change resolution scope",
                                specs: ["changed scope ref valid", "changed scope ref invalid"]),
                            SkipTestCase("sub directory reference with ref",
                                specs: ["remote fragment valid", "remote fragment invalid"]),
                            SkipTestCase("domain reference with ref",
                                specs: ["remote ref valid", "remote ref invalid"])]),
                        SkipFile("extra/classpath/schema.json", [
                            SkipTestCase("Sub schema in classpath",
                                specs: ["an integer is an integer", "a number is not an integer"])])
                    ],
                    skipByFiles: draft4SkipFiles
                ),
                TestSuiteParam(
                    "Resources: Draft 6",
                    VersionFlag.V6,
                    "../test/resources/draft6",
                    skipByFiles: draft6SkipFiles
                ),
                TestSuiteParam(
                    "Resources: Draft 7",
                    VersionFlag.V7,
                    "../test/resources/draft7",
                    skipTests: [
                        SkipFile("issue386.json", [SkipTestCase("issue386", specs: [
                            "address5",
                            "invalid through first then"])])
                    ],
                    skipByFiles: draft7SkipFiles
                ),
                TestSuiteParam(
                    "Resources: Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/draft2019-09",
                    skipTests: [
                        SkipFile("invalid-min-max-contains.json", [
                            SkipTestCase("minContains is not a number", specs: ["should fail"]),
                            SkipTestCase("minContains is not an integer", specs: ["should fail"]),
                            SkipTestCase("minContains is a negative number", specs: ["should fail"])])
                    ],
                    skipByFiles: draft201909SkipFiles
                ),
                TestSuiteParam(
                    "Resources: Draft 2020-12",
                    VersionFlag.V202012,
                    "../test/resources/draft2020-12",
                    skipTests: [
                        SkipFile("invalid-min-max-contains.json", [
                            SkipTestCase("minContains is not a number", specs: ["should fail"]),
                            SkipTestCase("minContains is not an integer", specs: ["should fail"]),
                            SkipTestCase("minContains is a negative number", specs: ["should fail"])]),
                        SkipFile("issue495.json", [
                            SkipTestCase("issue495 using ECMA-262", specs: [
                                "embedded newline",
                                "leading newline"]),
                            SkipTestCase("issue495 using Java Pattern", specs: [
                                "embedded newline",
                                "leading newline"])]),
                        SkipFile("issue656.json", [
                            SkipTestCase("issue656 - Should be valid to one and only one of schema, but more than one are valid error",
                                specs: ["Sample 2"])]),
                        SkipFile("prefixItemsException/prefixItemsException.json", [
                            SkipTestCase("no prefix items, exception testing",
                                specs: ["zero elements"])])
                    ],
                    skipByFiles: draft202012SkipFiles
                )
            ]
        }
    }

    private let draft4SkipFiles: Array<String> = [
        "test/resources/draft4/extra/classpath/sub-schema.json",
        "test/resources/draft4/extra/cyclic/Element.json",
        "test/resources/draft4/extra/cyclic/Extension.json",
        "test/resources/draft4/extra/cyclic/Master.json",
        "test/resources/draft4/extra/folder/folderInteger.json",
        "test/resources/draft4/extra/product/product-all-errors-data.json",
        "test/resources/draft4/extra/product/product-no-errors-data.json",
        "test/resources/draft4/extra/product/product-one-error-data.json",
        "test/resources/draft4/extra/product/product-two-errors-data.json",
        "test/resources/draft4/extra/product/product.schema.json",
        "test/resources/draft4/extra/uri_mapping/example-schema.json",
        "test/resources/draft4/extra/uri_mapping/invalid-schema-uri.json",
        "test/resources/draft4/extra/uri_mapping/schema-with-ref-mapping.json",
        "test/resources/draft4/extra/uri_mapping/schema-with-ref.json",
        "test/resources/draft4/extra/uri_mapping/uri-mapping.json",
        "test/resources/draft4/extra/uri_mapping/uri-mapping.schema.json",
        "test/resources/draft4/issue258/Element.json",
        "test/resources/draft4/issue258/Extension.json",
        "test/resources/draft4/issue258/Master.json",
        "test/resources/draft4/integer.json",
        "test/resources/draft4/refRemoteSchema.json",
        "test/resources/draft4/schemaTag.json",
        "test/resources/draft4/subSchemas.json"
    ]
    private let draft6SkipFiles: Array<String> = [
        "test/resources/draft6/schemaTag.json"
    ]
    private let draft7SkipFiles: Array<String> = [
        "test/resources/draft7/urn/account.schema.json",
        "test/resources/draft7/urn/issue665_external_urn_ref.json",
        "test/resources/draft7/urn/issue665_external_urn_subschema.json",
        "test/resources/draft7/urn/issue665.json",
        "test/resources/draft7/urn/test.json",
        "test/resources/draft7/urn/urn.schema.json",
        "test/resources/draft7/issue650.json",
        "test/resources/draft7/schemaTag.json"
    ]
    private let draft201909SkipFiles: Array<String> = [
        "test/resources/draft2019-09/issue255.json",
        "test/resources/draft2019-09/issue375.json",
        "test/resources/draft2019-09/schemaTag.json"
    ]
    private let draft202012SkipFiles: Array<String> = [
        "test/resources/draft2020-12/schemaTag.json"
    ]
}
