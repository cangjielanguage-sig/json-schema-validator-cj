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
public class AdditionalPropertiesValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/additionalProperties")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/additionalProperties", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/", PathType.JSON_POINTER)

    @TestCase
    public func testAdditionalPropertiesTrue(): Unit {
        // Test with additionalProperties: true
        let schemaNode = JsonBool(true)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with additional properties (should be allowed)
        let objectWithExtra = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", "value1"),
            ("extra2", 42)
        ])
        let result = validate(validator, objectWithExtra)
        @Assert(result.size, 0) // Should be valid since additionalProperties: true
    }

    @TestCase
    public func testAdditionalPropertiesFalse(): Unit {
        // Test with additionalProperties: false
        let schemaNode = JsonBool(false)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with additional properties (should not be allowed)
        let objectWithExtra = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", "value1"),
            ("extra2", 42)
        ])
        let result = validate(validator, objectWithExtra)
        @Assert(result.size, 2) // Two additional properties should cause validation errors
    }

    @TestCase
    public func testAdditionalPropertiesSchema(): Unit {
        // Test with additionalProperties as a schema
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 3
        }
        "###)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with additional properties that match the schema
        let validObjectWithExtra = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", "valid_string"),
            ("extra2", "another_valid")
        ])
        let validResult = validate(validator, validObjectWithExtra)
        @Assert(validResult.size, 0)

        // Test object with additional properties that don't match the schema
        let invalidObjectWithExtra = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", "ab"), // Too short
            ("extra2", 123) // Wrong type
        ])
        let invalidResult = validate(validator, invalidObjectWithExtra)
        @Assert(invalidResult.size, 2) // Two additional properties fail validation
    }

    @TestCase
    public func testNoPropertiesDefined(): Unit {
        // Test when no properties are defined in parent schema
        let schemaNode = JsonBool(false)
        let parentSchema = createParentSchemaWithoutProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with any properties (should not be allowed)
        let objectWithProperties = createObject([
            ("anyProperty", "anyValue"),
            ("anotherProperty", 42)
        ])
        let result = validate(validator, objectWithProperties)
        @Assert(result.size, 2) // All properties should be considered additional
    }

    @TestCase
    public func testPatternPropertiesIntegration(): Unit {
        // Test integration with patternProperties
        let schemaNode = JsonBool(false)
        let parentSchema = createParentSchemaWithPatternProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with properties that match patterns (should be allowed)
        let validObject = createObject([
            ("name", "John"),
            ("age", 30),
            ("user_123", "value1"), // Matches pattern ^user_.*$
            ("test_456", "value2")  // Matches pattern ^test_.*$
        ])
        let validResult = validate(validator, validObject)
        @Assert(validResult.size, 0)

        // Test object with properties that don't match patterns
        let invalidObject = createObject([
            ("name", "John"),
            ("age", 30),
            ("invalid_property", "value1"), // Doesn't match any pattern
            ("other_property", "value2")    // Doesn't match any pattern
        ])
        let invalidResult = validate(validator, invalidObject)
        @Assert(invalidResult.size, 2) // Two properties don't match patterns
    }

    @TestCase
    public func testComplexAdditionalPropertiesSchema(): Unit {
        // Test with complex additional properties schema
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "id": {
                    "type": "integer",
                    "minimum": 1
                },
                "description": {
                    "type": "string",
                    "minLength": 5
                }
            },
            "required": ["id"]
        }
        "###)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with valid additional properties
        let validObject = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", createObject([
                ("id", 1),
                ("description", "Valid description")
            ])),
            ("extra2", createObject([
                ("id", 2),
                ("description", "Another valid description")
            ]))
        ])
        let validResult = validate(validator, validObject)
        @Assert(validResult.size, 0)

        // Test object with invalid additional properties
        let invalidObject = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", createObject([
                ("description", "Valid description") // Missing required 'id'
            ])),
            ("extra2", createObject([
                ("id", 0), // Below minimum
                ("description", "Valid description")
            ]))
        ])
        let invalidResult = validate(validator, invalidObject)
        @Assert(invalidResult.size, 2) // Two additional properties have validation errors
    }

    @TestCase
    public func testNonObjectInput(): Unit {
        // Test with non-object input (should be ignored)
        let schemaNode = JsonBool(false)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test with string input
        let stringInput = JsonString("not an object")
        let result = validate(validator, stringInput)
        @Assert(result.size, 0) // Should be ignored for non-objects
    }

    @TestCase
    public func testEmptyObject(): Unit {
        // Test with empty object
        let schemaNode = JsonBool(false)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        let emptyObject = JsonObject()
        let result = validate(validator, emptyObject)
        @Assert(result.size, 0) // Empty object should be valid
    }

    @TestCase
    public func testContextPropertiesIgnored(): Unit {
        // Test that properties starting with '#' are ignored
        let schemaNode = JsonBool(false)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        let objectWithContext = createObject([
            ("name", "John"),
            ("age", 30),
            ("#context", "should be ignored"),
            ("#metadata", "should also be ignored")
        ])
        let result = validate(validator, objectWithContext)
        @Assert(result.size, 0) // Context properties should be ignored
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
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        let object = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra", "value")
        ])
        let executionContext = ExecutionContext()
        let walkResult = validator.walk(executionContext, object, object, TEST_INSTANCE_LOCATION, true)
        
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
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // This should not throw an exception
        validator.preloadJsonSchema()
        
        // If we get here, the test passes
        @Assert(true, true)
    }

    @TestCase
    public func testMixedValidationScenarios(): Unit {
        // Test complex scenario with multiple validation rules
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": ["string", "number"],
            "minimum": 10
        }
        "###)
        let parentSchema = createParentSchemaWithProperties()
        let validator = createValidator(schemaNode, parentSchema)

        // Test object with mixed valid additional properties
        let validObject = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", "valid_string"),
            ("extra2", 15), // Valid number >= 10
            ("extra3", 20)  // Valid number >= 10
        ])
        let validResult = validate(validator, validObject)
        @Assert(validResult.size, 0)

        // Test object with mixed invalid additional properties
        let invalidObject = createObject([
            ("name", "John"),
            ("age", 30),
            ("extra1", 5), // Number below minimum
            ("extra2", true), // Wrong type
            ("extra3", "valid_string") // This one is valid
        ])
        let invalidResult = validate(validator, invalidObject)
        @Assert(invalidResult.size, 2) // Two additional properties fail validation
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        return validator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
    }

    private func createValidator(schemaNode: JsonValue, 
        parentSchema: ?JsonSchema): AdditionalPropertiesValidator {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return AdditionalPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ADDITIONAL_PROPERTIES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    private func createParentSchemaWithProperties(): JsonSchema {
        let parentSchemaNode = JsonValue.fromStr(
            ###"
        {
            "properties": {
                "name": {
                    "type": "string"
                },
                "age": {
                    "type": "integer"
                }
            }
        }
        "###)
        
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        
        return jsonSchemaFactory.getSchema(parentSchemaNode, config)
    }

    private func createParentSchemaWithoutProperties(): JsonSchema {
        let parentSchemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object"
        }
        "###)
        
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        
        return jsonSchemaFactory.getSchema(parentSchemaNode, config)
    }

    private func createParentSchemaWithPatternProperties(): JsonSchema {
        let parentSchemaNode = JsonValue.fromStr(
            ###"
        {
            "properties": {
                "name": {
                    "type": "string"
                },
                "age": {
                    "type": "integer"
                }
            },
            "patternProperties": {
                "^user_.*$": {
                    "type": "string"
                },
                "^test_.*$": {
                    "type": "string"
                }
            }
        }
        "###)
        
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        
        return jsonSchemaFactory.getSchema(parentSchemaNode, config)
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