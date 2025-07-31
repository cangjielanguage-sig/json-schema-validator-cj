package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildPropertiesTest(): TestSuite {
    PropertiesTest().initTestSuite()
}

public class PropertiesTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "PropertiesTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            [
                TestSuiteParam(
                    "Properties - Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/resources/draft2019-09/properties.json"
                )
            ]
        }
    }
}
