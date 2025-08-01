package jsonschemavalidator

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.map
import std.fs.File
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject

class TestSourceJsonFactory {
    public static func load(fileName: String): TestSourceJson {
        let jsonText = File.readAllText(fileName).getOrThrow()
        try {
            let jsonValue = JsonValue.fromStr(jsonText)
            create(jsonValue, fileName)
        } catch (e: Exception) {
            // We use println, for some strange reasons, logger is not output this message
            println("ERROR: Failed to parse JSON file ${fileName}. ${e.message}")
            throw e
        }
    }

    public static func create(jsonValue: JsonValue, fileName: String): TestSourceJson {
        match (jsonValue.kind()) {
            case JsonKind.JsArray =>
                let testCases = jsonValue.asArray().getItems() |> map {
                    jv: JsonValue => createTestCase(fileName, jv)
                } |> collectArray
                TestSourceJson(testCases, fileName)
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

        let testSpecs = testSpecValues |> map {
            jv: JsonValue => createTestSpec(jv)
        } |> collectArray

        TestCaseJson(fileName, description, schema, disabled, testSpecs)
    }

    private static func createTestSpec(jsonValue: JsonValue): TestSpecJson {
        let jsonObject = jsonValue.asObject()

        var description = jsonObject.get("description").getOrThrow().asString().getValue()
        let data = jsonObject.get("data").getOrThrow()
        let config = jsonObject.get("config")
        let disabled = jsonObject.get("disabled")?.asBool().getValue() ?? false
        let valid = jsonObject.get("valid").getOrThrow().asBool().getValue()

        TestSpecJson(description, data, config, disabled, valid)
    }
}
