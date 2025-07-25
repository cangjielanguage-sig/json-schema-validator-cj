package jsonschemavalidator

import std.unittest.TestSuite
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildUnevaluatedPropertiesTest(): TestSuite {
    UnevaluatedPropertiesTest().initTestSuite()
}

public class UnevaluatedPropertiesTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "UnevaluatedPropertiesTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            [
                TestSuiteParam(
                    "Unevaluated Properties - Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/schema/unevaluatedTests/unevaluated-tests.json",
                    skipByDescriptions: [
                        // Failed tests
                        "base case: both properties present",
                        "in place applicator siblings, bar is missing"
                    ]
                )
            ]
        }
    }
}
