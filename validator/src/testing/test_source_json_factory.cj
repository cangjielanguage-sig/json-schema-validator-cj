package jsonschemavalidator.testing

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.map
import std.fs.File
import std.fs.Path
import std.fs.OpenMode
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import jsonschemavalidator.utils.FileUtil

public class TestSourceJsonFactory {
    /**
     * @throws Exception when reading or parsing the test JSON fails
     */
    public static func load(fileName: String): TestSourceJson {
        let jsonText = FileUtil
            .readAllText(fileName)
            .getOrDefault({=> throw Exception("Failed to read file ${fileName}")})
        try {
            let jsonValue = JsonValue.fromStr(jsonText)
            create(jsonValue, fileName)
        } catch (e: Exception) {
            // We use println, for some strange reasons, logger is not output this message while running tests
            println("ERROR: Failed to parse JSON file ${fileName}: ${e.message}")
            throw e
        }
    }

    public static func create(jsonValue: JsonValue, fileName: String): TestSourceJson {
        match (jsonValue.kind()) {
            case JsonKind.JsArray =>
                let items = jsonValue.asArray().getItems()
                let jsonTestCases = ArrayList<TestCaseJson>()
                if (!items.isEmpty()) {
                    for (jv in items) {
                        jsonTestCases.add(createTestCase(fileName, jv))
                    }
                }
                TestSourceJson(jsonTestCases.toArray(), fileName)
            case _ => TestSourceJson([], fileName)
        }
    }

    private static func createTestCase(fileName: String, jsonValue: JsonValue): TestCaseJson {
        let jsonObject = jsonValue.asObject()
        var description = jsonObject.get("description")?.asString().getValue() ?? String.empty
        let schema = jsonObject.get("schema") ?? JsonObject()
        let disabled = jsonObject.get("disabled")?.asBool().getValue() ?? false
        let testSpecValues = if (let Some(tests) <- jsonObject.get("tests")) {
            tests.asArray().getItems()
        } else {
            ArrayList<JsonValue>()
        }

        let testSpecs = ArrayList<TestSpecJson>()
        if (!testSpecValues.isEmpty()) {
            for (jv in testSpecValues) {
                testSpecs.add(createTestSpec(jv))
            }
        }
        TestCaseJson(fileName, description, schema, disabled, testSpecs.toArray())
    }

    /**
     * @throws Exception when required fields are invalid
     */
    private static func createTestSpec(jsonValue: JsonValue): TestSpecJson {
        let jsonObject = jsonValue.asObject()

        var description = jsonObject
            .get("description")
            .getOrDefault({=> throw Exception("Description is required")})
            .asString()
            .getValue()
        let data = jsonObject.get("data").getOrDefault({=> throw Exception("Data is required")})
        let config = jsonObject.get("config")
        let disabled = jsonObject.get("disabled")?.asBool().getValue() ?? false
        let valid = jsonObject.get("valid").getOrDefault({=> throw Exception("Valid is required")}).asBool().getValue()

        TestSpecJson(description, data, config, disabled, valid)
    }
}
