package jsonschemavalidator.testing

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.map
import std.fs.File
import std.fs.Path
import std.fs.OpenMode
import stdxlocal.encoding.json.JsonKind
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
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
        var description = jsonObject.get(StringCacheManager.intern("description"))?.asString().getValue() ?? String
            .empty
        let schema = jsonObject.get(StringCacheManager.intern("schema")) ?? JsonObject()
        let disabled = jsonObject.get(StringCacheManager.intern("disabled"))?.asBool().getValue() ?? false
        let testSpecValues = if (let Some(tests) <- jsonObject.get(StringCacheManager.intern("tests"))) {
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
            .get(StringCacheManager.intern("description"))
            .getOrDefault({=> throw Exception("Description is required")})
            .asString()
            .getValue()
        let data = jsonObject
            .get(StringCacheManager.intern("data"))
            .getOrDefault({=> throw Exception("Data is required")})
        let config = jsonObject.get(StringCacheManager.intern("config"))
        let disabled = jsonObject.get(StringCacheManager.intern("disabled"))?.asBool().getValue() ?? false
        let valid = jsonObject
            .get(StringCacheManager.intern("valid"))
            .getOrDefault({=> throw Exception("Valid is required")})
            .asBool()
            .getValue()

        TestSpecJson(description, data, config, disabled, valid)
    }
}
