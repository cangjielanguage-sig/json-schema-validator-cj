package jsonschemavalidator

import std.collection.ArrayList
import std.collection.forEach
import stdx.encoding.json.JsonValue

class TestSourceJsonFactory {
    public static func create(jsonValue: JsonValue, path: String): TestSourceJson {
        let testCaseValues = jsonValue.asArray().getItems()

        let testCases = ArrayList<TestCaseJson>()
        for (testCaseValue in testCaseValues) {
            let testCase = createTestCase(testCaseValue)
            testCases.add(testCase)
        }

        return TestSourceJson(testCases.toArray(), path)
    }

    private static func createTestCase(jsonValue: JsonValue): TestCaseJson {
        let jsonObject = jsonValue.asObject()

        var description = jsonObject.get("description").getOrThrow().asString().getValue()
        let schema = jsonObject.get("schema").getOrThrow()
        let testSpecValues = jsonObject.get("tests").getOrThrow().asArray().getItems()

        let testSpecs = ArrayList<TestSpecJson>()
        for (testSpecValue in testSpecValues) {
            let testSpec = createTestSpec(testSpecValue)
            testSpecs.add(testSpec)
        }

        TestCaseJson(description, schema, testSpecs.toArray())
    }

    private static func createTestSpec(jsonValue: JsonValue): TestSpecJson {
        let jsonObject = jsonValue.asObject()

        var description = jsonObject.get("description").getOrThrow().asString().getValue()
        let data = jsonObject.get("data").getOrThrow()
        let valid = jsonObject.get("valid").getOrThrow().asBool().getValue()
        let config = jsonObject.get("config") // For validators configuration

        return TestSpecJson(description, data, config, valid)
    }
}
