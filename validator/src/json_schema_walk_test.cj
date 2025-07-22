package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonBool

@Test
public class JsonSchemaWalkTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/test")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/test", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/test", PathType.JSON_POINTER)

    private func createJsonSchema(schemaNode: JsonValue): JsonSchema {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema(SchemaId.V202012, config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return JsonSchema(
            validationContext,
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            false
        )
    }

    private func createObject(properties: Array<(String, JsonValue)>): JsonObject {
        let object = JsonObject()
        for ((name, value) in properties) {
            object.put(name, value)
        }
        return object
    }

    private func createArray(elements: Array<JsonValue>): JsonArray {
        let array = JsonArray()
        for (element in elements) {
            array.add(element)
        }
        return array
    }

    @TestCase
    public func testWalkWithJsonValueAndValidation(): Unit {
        // Test walk method with JsonValue and validation enabled
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "age": {"type": "integer"}
            },
            "required": ["name"]
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid object
        let validObject = createObject(
            [
                ("name", JsonString("John")),
                ("age", JsonInt(30))
            ]
        )

        let result = jsonSchema.walk(validObject, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid object - missing required property
        let invalidObject = createObject([("age", JsonInt(30))])

        let invalidResult = jsonSchema.walk(invalidObject, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
        @Assert(invalidResult.getValidationMessages().size, 1)
    }

    @TestCase
    public func testWalkWithJsonValueAndNoValidation(): Unit {
        // Test walk method with JsonValue and validation disabled
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "age": {"type": "integer"}
            },
            "required": ["name"]
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Object with missing required property - should not validate when validation is disabled
        let invalidObject = createObject([("age", JsonInt(30))])

        let result = jsonSchema.walk(invalidObject, false)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithExecutionContextAndJsonValue(): Unit {
        // Test walk method with ExecutionContext and JsonValue
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string", "minLength": 2},
                "age": {"type": "integer", "minimum": 18}
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)
        let executionContext = ExecutionContext(ExecutionConfig(), CollectorContext())

        // Valid object
        let validObject = createObject(
            [
                ("name", JsonString("John")),
                ("age", JsonInt(25))
            ]
        )

        let result = jsonSchema.walk(executionContext, validObject, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid object - name too short and age too young
        let invalidObject = createObject(
            [
                ("name", JsonString("J")),
                ("age", JsonInt(16))
            ]
        )

        let invalidResult = jsonSchema.walk(executionContext, invalidObject, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
        @Assert(invalidResult.getValidationMessages().size, 2)
    }

    @TestCase
    public func testWalkWithStringInputAndJsonFormat(): Unit {
        // Test walk method with string input and JSON format
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "age": {"type": "integer"}
            },
            "required": ["name"]
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid JSON string
        let validJsonString = "{\"name\": \"John\", \"age\": 30}"
        let result = jsonSchema.walk(validJsonString, InputFormat.JSON, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid JSON string - missing required property
        let invalidJsonString = "{\"age\": 30}"
        let invalidResult = jsonSchema.walk(invalidJsonString, InputFormat.JSON, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
        @Assert(invalidResult.getValidationMessages().size, 1)
    }

    @TestCase
    public func testWalkAtNode(): Unit {
        // Test walkAtNode method
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "user": {
                    "type": "object",
                    "properties": {
                        "name": {"type": "string"},
                        "age": {"type": "integer"}
                    }
                }
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)
        let executionContext = ExecutionContext(ExecutionConfig(), CollectorContext())

        let rootObject = createObject([("user", createObject(
                [
                    ("name", JsonString("John")),
                    ("age", JsonInt(30))
                ]
            ))])

        let userNode = rootObject.get("user").getOrThrow()
        let userPath = JsonNodePath.fromString("/user", PathType.JSON_POINTER)

        let result = jsonSchema.walkAtNode(executionContext, userNode, rootObject, userPath, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithArraySchema(): Unit {
        // Test walk method with array schema
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "array",
            "items": {"type": "string"},
            "minItems": 2,
            "maxItems": 4
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid array
        let validArray = createArray(
            [
                JsonString("item1"),
                JsonString("item2"),
                JsonString("item3")
            ]
        )

        let result = jsonSchema.walk(validArray, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid array - too few items
        let invalidArray = createArray([JsonString("item1")])

        let invalidResult = jsonSchema.walk(invalidArray, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
        @Assert(invalidResult.getValidationMessages().size, 1)
    }

    @TestCase
    public func testWalkWithNestedObjectSchema(): Unit {
        // Test walk method with nested object schema
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "address": {
                    "type": "object",
                    "properties": {
                        "street": {"type": "string"},
                        "city": {"type": "string"},
                        "zipCode": {"type": "string", "pattern": "^[0-9]{5}$"}
                    },
                    "required": ["street", "city"]
                }
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid nested object
        let validObject = createObject(
            [("address", createObject(
                    [
                        ("street", JsonString("123 Main St")),
                        ("city", JsonString("New York")),
                        ("zipCode", JsonString("12345"))
                    ]
                ))])

        let result = jsonSchema.walk(validObject, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid nested object - invalid zip code pattern
        let invalidObject = createObject(
            [("address", createObject(
                    [
                        ("street", JsonString("123 Main St")),
                        ("city", JsonString("New York")),
                        ("zipCode", JsonString("1234")) // Invalid: not 5 digits
                    ]
                ))])

        let invalidResult = jsonSchema.walk(invalidObject, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
    }

    @TestCase
    public func testWalkWithComplexSchema(): Unit {
        // Test walk method with complex schema containing multiple validators
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string", "minLength": 2, "maxLength": 50},
                "uuid": {"type": "string", "format": "uuid"},
                "age": {"type": "integer", "minimum": 18, "maximum": 120},
                "hobbies": {
                    "type": "array",
                    "items": {"type": "string"},
                    "minItems": 1,
                    "maxItems": 10
                }
            },
            "required": ["name", "uuid", "age"],
            "additionalProperties": false
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid complex object
        let validObject = createObject(
            [
                ("name", JsonString("John Doe")),
                ("uuid", JsonString("a81bc81b-dead-4e5d-abff-90865d1e13b1")),
                ("age", JsonInt(30)),
                ("hobbies", createArray(
                        [
                            JsonString("reading"),
                            JsonString("swimming")
                        ]
                    ))
            ]
        )

        let result = jsonSchema.walk(validObject, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid complex object - multiple validation errors
        let invalidObject = createObject(
            [
                ("name", JsonString("J")), // Too short
                ("uuid", JsonString("1qwerty")), // Invalid uuid format
                ("age", JsonInt(150)), // Too old
                ("hobbies", createArray([])), // Empty array (minItems: 1)
                ("extraProperty", JsonString("should not be allowed")) // Additional property not allowed
            ]
        )

        let invalidResult = jsonSchema.walk(invalidObject, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
        @Assert(invalidResult.getValidationMessages().size >= 4) // Multiple validation errors
    }

    @TestCase
    public func testWalkWithNullValues(): Unit {
        // Test walk method with null values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "description": {"type": ["string", "null"]}
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Object with null value
        let objectWithNull = createObject(
            [
                ("name", JsonString("John")),
                ("description", JsonValue.fromStr("null"))
            ]
        )

        let result = jsonSchema.walk(objectWithNull, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithBooleanValues(): Unit {
        // Test walk method with boolean values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "enabled": {"type": "boolean"},
                "active": {"type": "boolean"}
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Object with boolean values
        let objectWithBooleans = createObject(
            [
                ("enabled", JsonBool(true)),
                ("active", JsonBool(false))
            ]
        )

        let result = jsonSchema.walk(objectWithBooleans, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithNumericValues(): Unit {
        // Test walk method with numeric values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "count": {"type": "integer", "minimum": 0},
                "price": {"type": "number", "minimum": 0.0}
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Object with numeric values
        let objectWithNumbers = createObject(
            [
                ("count", JsonInt(10)),
                ("price", JsonValue.fromStr("19.99"))
            ]
        )
        let result = jsonSchema.walk(objectWithNumbers, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithEmptyObject(): Unit {
        // Test walk method with empty object
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {"type": "string"}
            }
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        let emptyObject = createObject([])
        let result = jsonSchema.walk(emptyObject, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithEmptyArray(): Unit {
        // Test walk method with empty array
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "array",
            "items": {"type": "string"}
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        let emptyArray = createArray([])
        let result = jsonSchema.walk(emptyArray, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }

    @TestCase
    public func testWalkWithPrimitiveValues(): Unit {
        // Test walk method with primitive values (string, number, boolean)
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 3
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid string
        let validString = JsonString("Hello")
        let result = jsonSchema.walk(validString, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid string - too short
        let invalidString = JsonString("Hi")
        let invalidResult = jsonSchema.walk(invalidString, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
    }

    @TestCase
    public func testWalkWithAllOfValidator(): Unit {
        // Test walk method with allOf validator
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "allOf": [
                {"type": "object"},
                {"properties": {"name": {"type": "string"}}},
                {"required": ["name"]}
            ]
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid object - satisfies all constraints
        let validObject = createObject([("name", JsonString("John"))])

        let result = jsonSchema.walk(validObject, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid object - missing required property
        let invalidObject = createObject([("age", JsonInt(30))])

        let invalidResult = jsonSchema.walk(invalidObject, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
    }

    @TestCase
    public func testWalkWithAnyOfValidator(): Unit {
        // Test walk method with anyOf validator
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "anyOf": [
                {"type": "string"},
                {"type": "integer"}
            ]
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid string
        let validString = JsonString("Hello")
        let result1 = jsonSchema.walk(validString, true)
        @Assert(result1.getValidationMessages().isEmpty(), true)

        // Valid integer
        let validInteger = JsonInt(42)
        let result2 = jsonSchema.walk(validInteger, true)
        @Assert(result2.getValidationMessages().isEmpty(), true)

        // Invalid - neither string nor integer
        let invalidValue = JsonBool(true)
        let invalidResult = jsonSchema.walk(invalidValue, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
    }

    @TestCase
    public func testWalkWithOneOfValidator(): Unit {
        // Test walk method with oneOf validator
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "oneOf": [
                {"type": "string"},
                {"type": "integer"}
            ]
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid string
        let validString = JsonString("Hello")
        let result1 = jsonSchema.walk(validString, true)
        @Assert(result1.getValidationMessages().isEmpty(), true)

        // Valid integer
        let validInteger = JsonInt(42)
        let result2 = jsonSchema.walk(validInteger, true)
        @Assert(result2.getValidationMessages().isEmpty(), true)

        // Invalid - neither string nor integer
        let invalidValue = JsonBool(true)
        let invalidResult = jsonSchema.walk(invalidValue, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
    }

    @TestCase
    public func testWalkWithNotValidator(): Unit {
        // Test walk method with not validator
        let schemaNode = JsonValue.fromStr(###"
        {
            "not": {"type": "string"}
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid - not a string
        let validInteger = JsonInt(42)
        let result = jsonSchema.walk(validInteger, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        // Invalid - is a string
        let invalidString = JsonString("Hello")
        let invalidResult = jsonSchema.walk(invalidString, true)
        @Assert(invalidResult.getValidationMessages().isEmpty(), false)
    }

    @TestCase
    public func testWalkWithIfThenElseValidator(): Unit {
        // Test walk method with if-then-else validator
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "if": {"properties": {"type": {"const": "user"}}},
            "then": {"required": ["name"]},
            "else": {"required": ["id"]}
        }
        "###)
        let jsonSchema = createJsonSchema(schemaNode)

        // Valid - type is "user" and has name
        let validUser = createObject(
            [
                ("type", JsonString("user")),
                ("name", JsonString("John"))
            ]
        )
        let result1 = jsonSchema.walk(validUser, true)
        @Assert(result1.getValidationMessages().isEmpty(), true)

        // Valid - type is not "user" and has id
        let validOther = createObject(
            [
                ("type", JsonString("admin")),
                ("id", JsonString("123"))
            ]
        )
        let result2 = jsonSchema.walk(validOther, true)
        @Assert(result2.getValidationMessages().isEmpty(), true)

        // Invalid - type is "user" but missing name
        let invalidUser = createObject([("type", JsonString("user"))])
        let invalidResult1 = jsonSchema.walk(invalidUser, true)
        @Assert(invalidResult1.getValidationMessages().isEmpty(), false)

        // Invalid - type is not "user" but missing id
        let invalidOther = createObject([("type", JsonString("admin"))])
        let invalidResult2 = jsonSchema.walk(invalidOther, true)
        @Assert(invalidResult2.getValidationMessages().isEmpty(), false)
    }
}
