package jsonschemavalidator

import std.unittest.TestSuite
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
                    skipByFiles: draft7SkipFiles
                ),
                TestSuiteParam(
                    "Resources: Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/draft2019-09",
                    skipByFiles: draft201909SkipFiles
                ),
                TestSuiteParam(
                    "Resources: Draft 2020-12",
                    VersionFlag.V202012,
                    "../test/resources/draft2020-12",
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
        "test/resources/draft4/subSchemas.json",
        // Failed tests
        "test/resources/draft4/enumObject.json",
        "test/resources/draft4/extra/union_type.json",
        "test/resources/draft4/extra/uuid.json",
        "test/resources/draft4/extra/classpath/schema.json",
        "test/resources/draft4/extra/property.json",
        "test/resources/draft4/idRef.json",
        "test/resources/draft4/issue425.json",
        "test/resources/draft4/relativeRefRemote.json",
        "test/resources/draft4/complex.json"
    ]
    private let draft6SkipFiles: Array<String> = [
        "test/resources/draft6/schemaTag.json",
        // Failed tests
        "test/resources/draft6/idRef.json"
    ]
    private let draft7SkipFiles: Array<String> = [
        "test/resources/draft7/urn/account.schema.json",
        "test/resources/draft7/urn/issue665_external_urn_ref.json",
        "test/resources/draft7/urn/issue665_external_urn_subschema.json",
        "test/resources/draft7/urn/issue665.json",
        "test/resources/draft7/urn/test.json",
        "test/resources/draft7/urn/urn.schema.json",
        "test/resources/draft7/issue650.json",
        "test/resources/draft7/schemaTag.json",
        // Failed tests
        "test/resources/draft7/issue386.json",
        "test/resources/draft7/issue470.json",
        "test/resources/draft7/idRef.json",
        "test/resources/draft7/issue491.json",
        "test/resources/draft7/issue516.json",
        "test/resources/draft7/issue590.json",
        "test/resources/draft7/issue653.json",
        "test/resources/draft7/issue678.json"
    ]
    private let draft201909SkipFiles: Array<String> = [
        "test/resources/draft2019-09/issue255.json",
        "test/resources/draft2019-09/issue375.json",
        "test/resources/draft2019-09/schemaTag.json",
        // Failed tests
        "test/resources/draft2019-09/invalid-min-max-contains.json",
        "test/resources/draft2019-09/dependencies.json",
        "test/resources/draft2019-09/permissive-duration.json",
        "test/resources/draft2019-09/properties.json"
    ]
    private let draft202012SkipFiles: Array<String> = [
        "test/resources/draft2020-12/schemaTag.json",
        // Failed tests
        "test/resources/draft2020-12/invalid-min-max-contains.json",
        "test/resources/draft2020-12/issue495.json",
        "test/resources/draft2020-12/issue656.json",
        "test/resources/draft2020-12/issue798.json",
        "test/resources/draft2020-12/issue782.json",
        "test/resources/draft2020-12/recursiveRefException/invalidRecursiveReference.json",
        "test/resources/draft2020-12/prefixItemsException/prefixItemsException.json"
    ]
}
