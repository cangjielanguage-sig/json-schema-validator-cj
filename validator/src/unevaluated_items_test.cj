package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildUnevaluatedItemsTest(): TestSuite {
    UnevaluatedItemsTest().initTestSuite()
}

public class UnevaluatedItemsTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "UnevaluatedItemsTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            [
                TestSuiteParam(
                    "Unevaluated Items - Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/schema/unevaluatedTests/unevaluated-items-tests.json"
                )
            ]
        }
    }
}
