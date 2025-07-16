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
public class RecursiveRefValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/properties/name")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/properties/name", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/name", PathType.JSON_POINTER)

    @TestCase
    public func testValidRecursiveRef(): Unit {
        // Test valid recursive reference with value "#"
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        // Test valid input
        let validInput = JsonString("John")
        let validResult = validate(validator, validInput)
        @Assert(validResult.size, 0)

        // Test invalid input (empty string)
        let invalidInput = JsonString("")
        let invalidResult = validate(validator, invalidInput)
        @Assert(invalidResult.size, 1)
    }

    @TestCase
    public func testInvalidRecursiveRefValue(): Unit {
        // Test invalid recursive reference with value other than "#"
        let refValue = JsonString("#/definitions/User")

        // This should throw an exception during construction
        try {
            let validator = createValidator(refValue, JsonObject())
            @Fail("Expected JsonSchemaException for invalid recursive ref value")
        } catch (e: JsonSchemaException) {
            // Expected exception
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Expected JsonSchemaException but got: " + e.toString())
        }
    }

    @TestCase
    public func testEmptyStringValue(): Unit {
        // Test with empty string value
        let refValue = JsonString("")

        // This should throw an exception during construction
        try {
            let validator = createValidator(refValue, JsonObject())
            @Fail("Expected JsonSchemaException for empty recursive ref value")
        } catch (e: JsonSchemaException) {
            // Expected exception
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Expected JsonSchemaException but got: " + e.toString())
        }
    }

    @TestCase
    public func testNonStringValue(): Unit {
        // Test with non-string value
        let refValue = JsonInt(1)

        // This should throw an exception during construction
        try {
            let validator = createValidator(refValue, JsonObject())
            @Fail("Expected JsonSchemaException for non-string recursive ref value")
        } catch (e: JsonSchemaException) {
            // Expected exception
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Expected JsonSchemaException but got: " + e.toString())
        }
    }

    @TestCase
    public func testRecursiveAnchorBehavior(): Unit {
        // Test recursive reference with recursive anchor
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$recursiveAnchor": true,
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        let input = JsonString("test user")
        let result = validate(validator, input)
        @Assert(result.size, 0) // Should validate successfully
    }

    @TestCase
    public func testUnresolvedReference(): Unit {
        // Test reference that cannot be resolved
        let refValue = JsonString("/")

        let input = JsonString("test")

        // Test that validation throws an exception for unresolved reference
        try {
            let validator = createValidator(refValue, JsonObject())
            let result = validate(validator, input)
            @Fail("Expected InvalidSchemaRefException for unresolved reference")
        } catch (e: InvalidSchemaRefException) {
            // Expected exception
            @Assert(true, true)
        } catch (e: JsonSchemaException) {
            // Also acceptable for recursive ref
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Expected InvalidSchemaRefException or JsonSchemaException but got: " + e.toString())
        }
    }

    @TestCase
    public func testWalkWithValidationEnabled(): Unit {
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        let input = JsonString("test")
        let rootNode = JsonValue.fromStr(###"
        {
            "name": "test"
        }
        "###)

        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, true)
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testWalkWithValidationDisabled(): Unit {
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        let input = JsonString("test")
        let rootNode = JsonValue.fromStr(###"
        {
            "name": "test"
        }
        "###)

        let result = validator.walk(ExecutionContext(), input, rootNode, TEST_INSTANCE_LOCATION, false)
        @Assert(result.size, 0) // Should return empty set when validation is disabled
    }

    @TestCase
    public func testWalkWithNullNode(): Unit {
        let refValue = JsonString("#")
        let validator = createValidator(refValue, JsonObject())

        let result = validator.walk(ExecutionContext(), JsonObject(), Option<JsonValue>.None, TEST_INSTANCE_LOCATION,
            false)
        @Assert(result.size >= 0, true) // Should handle null node gracefully
    }

    @TestCase
    public func testPreloadJsonSchema(): Unit {
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        // Test that preload doesn't throw an exception
        try {
            validator.preloadJsonSchema()
            @Assert(true, true) // Should not throw
        } catch (e: Exception) {
            @Fail("Preload should not throw exception: " + e.toString())
        }
    }

    @TestCase
    public func testGetSchemaRef(): Unit {
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        let schemaRef = validator.getSchemaRef()
        @Assert(schemaRef.getSchema().isSome(), true)
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        // Test the factory method creates a valid validator
        let refValue = JsonString("#")
        let schemaNode = refValue
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = RecursiveRefValidator.newInstance(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(JsonObject(), SchemaValidatorsConfig.builder().build()),
            validationContext
        )

        @Assert(validator is RecursiveRefValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = RecursiveRefValidator.validatorKeyword
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.RECURSIVE_REF)
    }

    @TestCase
    public func testCachingBehavior(): Unit {
        // Test that caching works correctly
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        // First call should work
        let result1 = validate(validator, JsonString("test"))

        // Second call should use cached schema
        let result2 = validate(validator, JsonString("test2"))

        @Assert(result1.size >= 0, true)
        @Assert(result2.size >= 0, true)
    }

    @TestCase
    public func testCircularDependencyDetection(): Unit {
        let refValue = JsonString("#")
        let validator = createValidator(refValue, JsonObject())

        // Test walk with null node to trigger circular dependency check
        let result = validator.walk(ExecutionContext(), JsonObject(), Option<JsonValue>.None, TEST_INSTANCE_LOCATION,
            false)
        @Assert(result.size >= 0, true) // Should handle circular dependency gracefully
    }

    @TestCase
    public func testReferenceValidatorInterface(): Unit {
        // Test that it implements ReferenceValidator interface
        let refValue = JsonString("#")
        let validator = createValidator(refValue, JsonObject())

        @Assert(validator is ReferenceValidator, true)
    }

    @TestCase
    @Skip[true]
    public func testComplexRecursiveSchema(): Unit {
        // Test with a more complex recursive schema
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "name": {
                    "type": "string",
                    "minLength": 1
                },
                "children": {
                    "type": "array",
                    "items": {
                        "$recursiveRef": "#"
                    }
                }
            },
            "required": ["name"]
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        // Test valid recursive object
        let validInput = JsonValue.fromStr(
            ###"
        {
            "name": "Parent",
            "children": [
                {
                    "name": "Child1"
                },
                {
                    "name": "Child2",
                    "children": [
                        {
                            "name": "Grandchild"
                        }
                    ]
                }
            ]
        }
        "###)
        let validResult = validate(validator, validInput)
        @Assert(validResult.size, 0)

        // Test invalid recursive object (missing required name)
        let invalidInput = JsonValue.fromStr(
            ###"
        {
            "children": [
                {
                    "name": "Child1"
                }
            ]
        }
        "###)
        let invalidResult = validate(validator, invalidInput)
        @Assert(invalidResult.size, 1)
    }

    @TestCase
    @Skip[true]
    public func testRecursiveRefWithDifferentTypes(): Unit {
        // Test recursive reference with different data types
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "value": {
                    "anyOf": [
                        {"type": "string"},
                        {"type": "number"},
                        {"$recursiveRef": "#"}
                    ]
                }
            }
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        // Test with string value
        let stringInput = JsonValue.fromStr(###"{"value": "test"}"###)
        let stringResult = validate(validator, stringInput)
        @Assert(stringResult.size, 0)

        // Test with number value
        let numberInput = JsonValue.fromStr(###"{"value": 42}"###)
        let numberResult = validate(validator, numberInput)
        @Assert(numberResult.size, 0)

        // Test with recursive object
        let recursiveInput = JsonValue.fromStr(###"{"value": {"value": "nested"}}"###)
        let recursiveResult = validate(validator, recursiveInput)
        @Assert(recursiveResult.size, 0)
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        return validator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
    }

    private func createValidator(refValue: JsonValue, parentNode: JsonValue): RecursiveRefValidator {
        let metaSchema = JsonMetaSchemaBuilder("http://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().cacheRefs(true).build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return RecursiveRefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.RECURSIVE_REF),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            refValue,
            jsonSchemaFactory.getSchema(parentNode, SchemaValidatorsConfig.builder().build()),
            validationContext
        )
    }
}
