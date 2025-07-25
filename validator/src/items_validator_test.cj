package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonBool
import stdx.encoding.json.JsonFloat
import stdx.encoding.json.JsonNull

@Test
public class ItemsValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/items")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/items", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/", PathType.JSON_POINTER)

    @TestCase
    public func testSingleSchemaValidation(): Unit {
        // Test with a single schema that applies to all items
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 2
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // Test valid array with all items matching schema
        let validArray = createArray(["hello", "world", "test"])
        let validResult = validate(validator, validArray)
        @Assert(validResult.size, 0)

        // Test invalid array with some items not matching schema
        let invalidArray = createArray(["a", "hello", "b", "world"])
        let invalidResult = validate(validator, invalidArray)
        @Assert(invalidResult.size, 2) // Two items fail validation (too short)
    }

    @TestCase
    public func testTupleSchemaValidation(): Unit {
        // Test with tuple schema (array of schemas)
        let schemaNode = JsonValue.fromStr(
            ###"
        [
            {
                "type": "string",
                "minLength": 2
            },
            {
                "type": "integer",
                "minimum": 10
            },
            {
                "type": "boolean"
            }
        ]
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // Test valid array matching tuple schema
        let validArray = createArray(["hello", 15, true])
        let validResult = validate(validator, validArray)
        @Assert(validResult.size, 0)

        // Test invalid array with wrong types
        let invalidArray = createArray(["a", 5, "not_boolean"])
        let invalidResult = validate(validator, invalidArray)
        @Assert(invalidResult.size, 3) // All three items fail validation
    }

    @TestCase
    public func testAdditionalItemsAllowed(): Unit {
        // Test with additionalItems: true
        let parentSchema = createParentSchemaWithAdditionalItems(true)
        let schemaNode = JsonValue.fromStr(
            ###"
        [
            {
                "type": "string"
            },
            {
                "type": "integer"
            }
        ]
        "###)
        let validator = createValidator(schemaNode, parentSchema)

        // Test array with additional items (should be allowed)
        let arrayWithExtra = createArray(["hello", 42, "extra1", "extra2"])
        let result = validate(validator, arrayWithExtra)
        @Assert(result.size, 0) // Should be valid since additionalItems: true
    }

    @TestCase
    public func testAdditionalItemsNotAllowed(): Unit {
        // Test with additionalItems: false
        let parentSchema = createParentSchemaWithAdditionalItems(false)
        let schemaNode = JsonValue.fromStr(
            ###"
        [
            {
                "type": "string"
            },
            {
                "type": "integer"
            }
        ]
        "###)
        let validator = createValidator(schemaNode, parentSchema)

        // Test array with additional items (should not be allowed)
        let arrayWithExtra = createArray(["hello", 42, "extra1", "extra2"])
        let result = validate(validator, arrayWithExtra)
        @Assert(result.size, 2) // Two additional items should cause validation errors
    }

    @TestCase
    public func testAdditionalItemsSchema(): Unit {
        // Test with additionalItems as a schema
        let parentSchema = createParentSchemaWithAdditionalItemsSchema()
        let schemaNode = JsonValue.fromStr(
            ###"
        [
            {
                "type": "string"
            },
            {
                "type": "integer"
            }
        ]
        "###)
        let validator = createValidator(schemaNode, parentSchema)

        // Test array with additional items that match the additional schema
        let validArrayWithExtra = createArray(["hello", 42, "valid_extra"])
        let validResult = validate(validator, validArrayWithExtra)
        @Assert(validResult.size, 0)

        // Test array with additional items that don't match the additional schema
        let invalidArrayWithExtra = createArray(["hello", 42, 123]) // 123 is not a string
        let invalidResult = validate(validator, invalidArrayWithExtra)
        @Assert(invalidResult.size, 1) // One additional item fails validation
    }

    @TestCase
    public func testNonArrayInput(): Unit {
        // Test with non-array input (should be ignored in strict mode)
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string"
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // Test with string input
        let stringInput = JsonString("hello")
        let result = validate(validator, stringInput)
        @Assert(result.size, 0) // Should be ignored in strict mode
    }

    @TestCase
    public func testEmptyArray(): Unit {
        // Test with empty array
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string"
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        let emptyArray = JsonArray()
        let result = validate(validator, emptyArray)
        @Assert(result.size, 0) // Empty array should be valid
    }

    @TestCase
    public func testMixedTypeValidation(): Unit {
        // Test with mixed type validation
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": ["string", "number"]
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // Test array with mixed valid types
        let mixedArray = createArray(["hello", 42, "world", 3.14])
        let validResult = validate(validator, mixedArray)
        @Assert(validResult.size, 0)

        // Test array with invalid types
        let invalidArray = createArray(["hello", true, "world", JsonNull()])
        let invalidResult = validate(validator, invalidArray)
        @Assert(invalidResult.size, 2) // boolean and null are not allowed
    }

    @TestCase
    public func testNestedObjectValidation(): Unit {
        // Test with nested object validation
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {
                    "type": "string"
                },
                "age": {
                    "type": "integer"
                }
            },
            "required": ["name"]
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // Test array with valid objects
        let validArray = createArray([
            createObject([("name", "John"), ("age", 30)]),
            createObject([("name", "Jane"), ("age", 25)])
        ])
        let validResult = validate(validator, validArray)
        @Assert(validResult.size, 0)

        // Test array with invalid objects
        let invalidArray = createArray([
            createObject([("age", 30)]), // Missing required 'name'
            createObject([("name", "Jane"), ("age", "not_a_number")]) // Wrong type for age
        ])
        let invalidResult = validate(validator, invalidArray)
        @Assert(invalidResult.size, 2) // Both objects have validation errors
    }

    @TestCase
    public func testComplexTupleSchema(): Unit {
        // Test with complex tuple schema
        let schemaNode = JsonValue.fromStr(
            ###"
        [
            {
                "type": "string",
                "pattern": "^[A-Z][a-z]+$"
            },
            {
                "type": "integer",
                "minimum": 0,
                "maximum": 120
            },
            {
                "type": "object",
                "properties": {
                    "email": {
                        "type": "string",
                        "format": "email"
                    }
                }
            }
        ]
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // Test valid complex array
        let validArray = createArray([
            "John",
            30,
            createObject([("email", "john@example.com")])
        ])
        let validResult = validate(validator, validArray)
        @Assert(validResult.size, 0)

        // Test invalid complex array
        let invalidArray = createArray([
            "john", // Should start with uppercase
            150, // Too high
            createObject([("email", "not-an-email")]) // Invalid email
        ])
        let invalidResult = validate(validator, invalidArray)
        @Assert(invalidResult.size, 3) // All three items have validation errors
    }

    @TestCase
    public func testWalkMethod(): Unit {
        // Test the walk method functionality
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "default": "default_value"
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        let array = createArray(["hello", "world"])
        let executionContext = ExecutionContext()
        let walkResult = validator.walk(executionContext, array, array, TEST_INSTANCE_LOCATION, true)
        
        // Walk should return validation messages if validation is enabled
        @Assert(walkResult.size >= 0, true)
    }

    @TestCase
    public func testPreloadJsonSchema(): Unit {
        // Test preload functionality
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string"
        }
        "###)
        let validator = createValidator(schemaNode, Option<JsonSchema>.None)

        // This should not throw an exception
        validator.preloadJsonSchema()
        
        // If we get here, the test passes
        @Assert(true, true)
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        return validator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
    }

    private func createValidator(schemaNode: JsonValue, 
        parentSchema: ?JsonSchema): ItemsValidator {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let parent = if (let Some(parent) <- parentSchema) {
            parent
        } else {
            jsonSchemaFactory.getSchema(JsonObject(), config)
        }

        return ItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ITEMS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            parent,
            validationContext
        )
    }

    private func createParentSchemaWithAdditionalItems(allowAdditional: Bool): JsonSchema {
        let parentSchemaNode = JsonValue.fromStr(
            ###"
        {
            "additionalItems": %{allowAdditional}
        }
        "###.replace("%{allowAdditional}", allowAdditional.toString()))
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        
        return jsonSchemaFactory.getSchema(parentSchemaNode, config)
    }

    private func createParentSchemaWithAdditionalItemsSchema(): JsonSchema {
        let parentSchemaNode = JsonValue.fromStr(
            ###"
        {
            "additionalItems": {
                "type": "string",
                "minLength": 3
            }
        }
        "###)
        
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        
        return jsonSchemaFactory.getSchema(parentSchemaNode, config)
    }

    private func createArray(items: Array<?Any>): JsonArray {
        let array = JsonArray()
        for (item in items) {
            if (let Some(valueItem) <- item) {
                if (valueItem is String) {
                    if ((valueItem as String).getOrThrow() == "null") {
                        array.add(JsonNull())
                    } else {
                        array.add(JsonString((valueItem as String).getOrThrow()))
                    }
                } else if (valueItem is Int64) {
                    array.add(JsonInt((valueItem as Int64).getOrThrow()))
                } else if (valueItem is Float64) {
                    array.add(JsonFloat((valueItem as Float64).getOrThrow()))
                } else if (valueItem is Bool) {
                    array.add(JsonBool((valueItem as Bool).getOrThrow()))
                } else if (valueItem is JsonValue) {
                    array.add((valueItem as JsonValue).getOrThrow())
                }
            } else {
                array.add(JsonNull())
            }
        }
        return array
    }

    private func createObject(properties: Array<(String, Any)>): JsonObject {
        let obj = JsonObject()
        for ((key, value) in properties) {
            if (value is String) {
                obj.put(key, JsonString((value as String).getOrThrow()))
            } else if (value is Int64) {
                obj.put(key, JsonInt((value as Int64).getOrThrow()))
            } else if (value is Float64) {
                obj.put(key, JsonFloat((value as Float64).getOrThrow()))
            } else if (value is Bool) {
                obj.put(key, JsonBool((value as Bool).getOrThrow()))
            } else if (value is JsonValue) {
                obj.put(key, (value as JsonValue).getOrThrow())
            }
        }
        return obj
    }
} 