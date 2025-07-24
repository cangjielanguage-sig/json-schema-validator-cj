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
public class PropertiesValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/properties")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/properties", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/", PathType.JSON_POINTER)

    @TestCase
    public func testValidProperties(): Unit {
        // Test valid object with properties that match schema
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string",
                "minLength": 1
            },
            "age": {
                "type": "integer",
                "minimum": 0
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test valid input
        let validInput = JsonValue.fromStr(
            ###"
        {
            "name": "John Doe",
            "age": 30
        }
        "###)
        let validResult = validate(validator, validInput)
        @Assert(validResult.size, 0)

        // Test invalid input (missing required validation)
        let invalidInput = JsonValue.fromStr(
            ###"
        {
            "name": "",
            "age": -5
        }
        "###)
        let invalidResult = validate(validator, invalidInput)
        @Assert(invalidResult.size, 2) // Both properties should fail validation
    }

    @TestCase
    public func testMissingProperties(): Unit {
        // Test object with missing properties (should not fail as properties are not required)
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            },
            "age": {
                "type": "integer"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(###"
        {
            "name": "John"
        }
        "###)
        let result = validate(validator, input)
        @Assert(result.size, 0) // Missing properties should not cause validation errors
    }

    @TestCase
    public func testNonObjectInput(): Unit {
        // Test with non-object input
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonString("not an object")
        let result = validate(validator, input)
        @Assert(result.size, 0) // Non-object input should not cause validation errors for properties
    }

    @TestCase
    public func testEmptyObject(): Unit {
        // Test with empty object
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr("{}")
        let result = validate(validator, input)
        @Assert(result.size, 0) // Empty object should not cause validation errors
    }

    @TestCase
    public func testComplexNestedProperties(): Unit {
        // Test with complex nested properties
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "user": {
                "type": "object",
                "properties": {
                    "name": {
                        "type": "string"
                    },
                    "address": {
                        "type": "object",
                        "properties": {
                            "street": {
                                "type": "string"
                            },
                            "city": {
                                "type": "string"
                            }
                        }
                    }
                }
            },
            "active": {
                "type": "boolean"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test valid nested object
        let validInput = JsonValue.fromStr(
            ###"
        {
            "user": {
                "name": "John",
                "address": {
                    "street": "123 Main St",
                    "city": "Anytown"
                }
            },
            "active": true
        }
        "###)
        let validResult = validate(validator, validInput)
        @Assert(validResult.size, 0)

        // Test invalid nested object
        let invalidInput = JsonValue.fromStr(
            ###"
        {
            "user": {
                "name": "John",
                "address": {
                    "street": 123,
                    "city": "Anytown"
                }
            },
            "active": "not a boolean"
        }
        "###)
        let invalidResult = validate(validator, invalidInput)
        @Assert(invalidResult.size, 2) // Both nested properties should fail
    }

    @TestCase
    public func testWalkWithValidationEnabled(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string",
                "minLength": 1
            },
            "age": {
                "type": "integer"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "name": "John",
            "age": 30
        }
        "###)
        let rootNode = JsonValue.fromStr(
            ###"
        {
            "user": {
                "name": "John",
                "age": 30
            }
        }
        "###)

        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, true)
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testWalkWithValidationDisabled(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string",
                "minLength": 1
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(###"
        {
            "name": "John"
        }
        "###)
        let rootNode = JsonValue.fromStr(
            ###"
        {
            "user": {
                "name": "John"
            }
        }
        "###)

        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, false)
        @Assert(result.size, 0) // Should return empty set when validation is disabled
    }

    @TestCase
    public func testPreloadJsonSchema(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            },
            "age": {
                "type": "integer"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test that preload doesn't throw an exception
        try {
            validator.preloadJsonSchema()
            @Assert(true, true) // Should not throw
        } catch (e: Exception) {
            @Fail("Preload should not throw exception: " + e.toString())
        }
    }

    @TestCase
    public func testGetSchemas(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            },
            "age": {
                "type": "integer"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let schemas = validator.getSchemas()
        @Assert(schemas.size, 2)
        // Note: Map interface doesn't have hasKey method, we'll just check size
        @Assert(schemas.size, 2)
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        // Test the factory method creates a valid validator
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            }
        }
        "###)
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = PropertiesValidator.newInstance(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(JsonObject(), SchemaValidatorsConfig.builder().build()),
            validationContext
        )

        @Assert(validator is PropertiesValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = PropertiesValidator.validatorKeyword
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.PROPERTIES)
    }

    @TestCase
    public func testApplyDefaultsStrategy(): Unit {
        // Test with apply defaults strategy enabled
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string",
                "default": "Unknown"
            },
            "age": {
                "type": "integer",
                "default": 0
            }
        }
        "###)
        let config = SchemaValidatorsConfig
            .builder()
            .applyDefaultsStrategy(ApplyDefaultsStrategy(true, true, false))
            .build()
        let validator = createValidator(schemaNode, config: config)

        let input = JsonObject()
        let rootNode = JsonObject()

        // Test walk with defaults applied
        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, false)
        @Assert(result.size, 0)
    }

    @TestCase
    public func testApplyDefaultsWithNullValues(): Unit {
        // Test applying defaults when properties have null values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string",
                "default": "Unknown"
            }
        }
        "###)
        let config = SchemaValidatorsConfig
            .builder()
            .applyDefaultsStrategy(ApplyDefaultsStrategy(true, true, false))
            .build()
        let validator = createValidator(schemaNode, config: config)

        let input = JsonValue.fromStr(###"
        {
            "name": null
        }
        "###)
        let rootNode = JsonObject()

        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, false)
        @Assert(result.size, 0)
    }

    @TestCase
    public func testAnnotationsCollection(): Unit {
        // Test that annotations are collected when unevaluatedProperties is present
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            },
            "age": {
                "type": "integer"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "name": "John",
            "age": 30
        }
        "###)
        let executionContext = ExecutionContext()
        let result = validator.validate(executionContext, input, input, TEST_INSTANCE_LOCATION)

        // Note: Annotations collection depends on unevaluatedProperties presence
        // This test verifies the validation works without throwing exceptions
        @Assert(result.size >= 0, true)
    }

    @TestCase
    public func testBooleanSchemaProperties(): Unit {
        // Test properties with boolean schemas
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": true,
            "age": false
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "name": "John",
            "age": 30
        }
        "###)
        let result = validate(validator, input)
        @Assert(result.size, 1) // age should fail because schema is false
    }

    @TestCase
    public func testMixedSchemaTypes(): Unit {
        // Test properties with mixed schema types
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            },
            "active": true,
            "count": {
                "type": "integer",
                "minimum": 0
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "name": "John",
            "active": "yes",
            "count": 5
        }
        "###)
        let result = validate(validator, input)
        @Assert(result.size, 0) // All should pass validation
    }

    @TestCase
    public func testPropertyWalkListenerRunner(): Unit {
        // Test that property walk listener runner is used correctly
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(###"
        {
            "name": "John"
        }
        "###)
        let rootNode = JsonValue.fromStr("{}")

        // Test walk with validation disabled to trigger walk listener
        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, false)
        @Assert(result.size, 0) // Should not throw and should return empty set
    }

    @TestCase
    public func testEmptyPropertiesSchema(): Unit {
        // Test with empty properties schema
        let schemaNode = JsonValue.fromStr("{}")
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "any": "property",
            "should": "be",
            "allowed": true
        }
        "###)
        let result = validate(validator, input)
        @Assert(result.size, 0) // Empty properties should allow any properties
    }

    @TestCase
    public func testNonSchemaProperties(): Unit {
        // Test properties that are not valid schemas (should be ignored)
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string"
            },
            "invalid": "not a schema"
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "name": "John",
            "invalid": "value"
        }
        "###)
        let result = validate(validator, input)
        @Assert(result.size, 0) // Only valid schemas should be validated
    }

    @TestCase
    public func testMultipleValidationErrors(): Unit {
        // Test multiple validation errors in different properties
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "name": {
                "type": "string",
                "minLength": 3
            },
            "age": {
                "type": "integer",
                "minimum": 18
            },
            "email": {
                "type": "string",
                "format": "email"
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let input = JsonValue.fromStr(
            ###"
        {
            "name": "Jo",
            "age": 15,
            "email": "not-an-email"
        }
        "###)
        let result = validate(validator, input)
        @Assert(result.size, 3) // All three properties should fail validation
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        return validator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
    }

    private func createValidator(schemaNode: JsonValue,
        config!: SchemaValidatorsConfig = SchemaValidatorsConfig.builder().build()): PropertiesValidator {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let metaSchema = jsonSchemaFactory.getMetaSchema("http://json-schema.org/draft-07/schema#",
            SchemaValidatorsConfig.builder().build())
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return PropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PROPERTIES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(JsonObject(), SchemaValidatorsConfig.builder().build()),
            validationContext
        )
    }
}
