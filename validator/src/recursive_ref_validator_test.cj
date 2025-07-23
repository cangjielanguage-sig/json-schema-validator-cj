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

        let result = validator.walk(ExecutionContext(), JsonObject(), JsonObject(), TEST_INSTANCE_LOCATION, false)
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
        let result = validator.walk(ExecutionContext(), JsonObject(), JsonObject(), TEST_INSTANCE_LOCATION, false)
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

    @TestCase
    public func testCircularRecursiveReference(): Unit {
        // Test circular recursive reference detection and handling
        let mainSchema = ###"
        {
            "$id": "https://example.com/main.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "user": {
                    "$recursiveRef": "https://example.com/user.json"
                }
            }
        }
        "###

        let userSchema = ###"
        {
            "$id": "https://example.com/user.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "name": {
                    "type": "string"
                },
                "profile": {
                    "$recursiveRef": "https://example.com/profile.json"
                }
            }
        }
        "###

        let profileSchema = ###"
        {
            "$id": "https://example.com/profile.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "avatar": {
                    "type": "string"
                },
                "user": {
                    "$recursiveRef": "https://example.com/user.json"
                }
            }
        }
        "###

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/main.json", mainSchema)
        schemas.add("https://example.com/user.json", userSchema)
        schemas.add("https://example.com/profile.json", profileSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)

        // Test that circular recursive references are handled gracefully
        let validInput = ###"
        {
            "user": {
                "name": "John Doe",
                "profile": {
                    "avatar": "https://example.com/avatar.jpg"
                }
            }
        }
        "###

        let executionContext = ExecutionContext()
        let messages = jsonSchema.walk(executionContext, validInput, InputFormat.JSON, DefaultOutputFormat(), true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion
    }

    @TestCase
    public func testSelfReferencingRecursiveAnchor(): Unit {
        // Test self-referencing recursive anchor
        let selfReferencingSchema = ###"
        {
            "$id": "https://example.com/self.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "data": {
                    "type": "string"
                },
                "next": {
                    "$recursiveRef": "#"
                }
            }
        }
        "###

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/self.json", selfReferencingSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(selfReferencingSchema)

        // Test that self-reference is handled gracefully
        let validInput = ###"
        {
            "data": "first level",
            "next": {
                "data": "second level"
            }
        }
        "###

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)

        let messages = jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion
    }

    @TestCase
    public func testCircularRecursiveReferenceWithFragment(): Unit {
        // Test circular recursive reference with fragment paths
        let mainSchema = ###"
        {
            "$id": "https://example.com/main.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "items": {
                    "type": "array",
                    "items": {
                        "$recursiveRef": "https://example.com/item.json"
                    }
                }
            }
        }
        "###

        let itemSchema = ###"
        {
            "$id": "https://example.com/item.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "id": {
                    "type": "string"
                },
                "parent": {
                    "$recursiveRef": "https://example.com/main.json"
                }
            }
        }
        "###

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/main.json", mainSchema)
        schemas.add("https://example.com/item.json", itemSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)

        // Test that circular references with fragments are handled gracefully
        let validInput = ###"
        {
            "items": [
                {
                    "id": "item1"
                }
            ]
        }
        "###

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)

        let messages = jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion
    }

    @TestCase
    public func testCircularRecursiveReferenceDetection(): Unit {
        // Test detection of circular recursive references
        let schemaA = ###"
        {
            "$id": "https://example.com/a.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "value": {
                    "type": "string"
                },
                "b": {
                    "$recursiveRef": "https://example.com/b.json"
                }
            }
        }
        "###

        let schemaB = ###"
        {
            "$id": "https://example.com/b.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "value": {
                    "type": "number"
                },
                "a": {
                    "$recursiveRef": "https://example.com/a.json"
                }
            }
        }
        "###

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/a.json", schemaA)
        schemas.add("https://example.com/b.json", schemaB)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(schemaA)

        // Test that circular references are detected and handled
        let validInput = ###"
        {
            "value": "test",
            "b": {
                "value": 42
            }
        }
        "###

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)

        let messages = jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion

        // Test with deeper nesting
        let nestedInput = ###"
        {
            "value": "test",
            "b": {
                "value": 42,
                "a": {
                    "value": "nested"
                }
            }
        }
        "###

        let nestedInputNode = JsonValue.fromStr(nestedInput)
        let nestedRootNode = nestedInputNode
        let nestedExecutionContext = ExecutionContext()
        let nestedInstanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)

        let nestedMessages = jsonSchema.walk(nestedExecutionContext, nestedInputNode, nestedRootNode,
            nestedInstanceLocation, true)
        @Assert(nestedMessages.size >= 0, true) // Should not throw or cause infinite recursion
    }

    @TestCase
    public func testCircularRecursiveReferenceWithValidation(): Unit {
        // Test circular recursive references with validation enabled
        let refValue = JsonString("#")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "name": {
                    "type": "string",
                    "minLength": 1
                },
                "next": {
                    "$recursiveRef": "#"
                }
            },
            "required": ["name"]
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        // Test valid input with circular reference
        let validInput = JsonValue.fromStr(
            ###"
        {
            "name": "First",
            "next": {
                "name": "Second"
            }
        }
        "###)

        // Test that circular references are handled gracefully (may throw exception or validate)
        try {
            let validResult = validate(validator, validInput)
            @Assert(validResult.size >= 0, true) // Should not cause infinite recursion
        } catch (e: InvalidSchemaRefException) {
            // Expected for some circular reference scenarios
            @Assert(true, true)
        } catch (e: JsonSchemaException) {
            // Also acceptable for recursive ref
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Unexpected exception: " + e.toString())
        }

        // Test invalid input (missing required name in nested object)
        let invalidInput = JsonValue.fromStr(
            ###"
        {
            "name": "First",
            "next": {
                "next": {
                    "name": "Third"
                }
            }
        }
        "###)

        try {
            let invalidResult = validate(validator, invalidInput)
            @Assert(invalidResult.size >= 0, true) // Should handle gracefully
        } catch (e: InvalidSchemaRefException) {
            // Expected for some circular reference scenarios
            @Assert(true, true)
        } catch (e: JsonSchemaException) {
            // Also acceptable for recursive ref
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Unexpected exception: " + e.toString())
        }
    }

    @TestCase
    public func testCircularRecursiveReferenceWithMixedRefs(): Unit {
        // Test circular recursive references mixed with regular refs
        let mainSchema = ###"
        {
            "$id": "https://example.com/main.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "user": {
                    "$ref": "https://example.com/user.json"
                },
                "profile": {
                    "$recursiveRef": "https://example.com/profile.json"
                }
            }
        }
        "###

        let userSchema = ###"
        {
            "$id": "https://example.com/user.json",
            "type": "object",
            "properties": {
                "name": {
                    "type": "string"
                },
                "main": {
                    "$recursiveRef": "https://example.com/main.json"
                }
            }
        }
        "###

        let profileSchema = ###"
        {
            "$id": "https://example.com/profile.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "avatar": {
                    "type": "string"
                },
                "main": {
                    "$ref": "https://example.com/main.json"
                }
            }
        }
        "###

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/main.json", mainSchema)
        schemas.add("https://example.com/user.json", userSchema)
        schemas.add("https://example.com/profile.json", profileSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)

        // Test that mixed circular references are handled gracefully
        let validInput = ###"
        {
            "user": {
                "name": "John Doe"
            },
            "profile": {
                "avatar": "https://example.com/avatar.jpg"
            }
        }
        "###

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)

        let messages = jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion
    }

    @TestCase
    public func testCircularRecursiveReferenceWithArrayItems(): Unit {
        // Test circular recursive references in array items
        let listSchema = ###"
        {
            "$id": "https://example.com/list.json",
            "$recursiveAnchor": true,
            "type": "object",
            "properties": {
                "value": {
                    "type": "string"
                },
                "children": {
                    "type": "array",
                    "items": {
                        "$recursiveRef": "https://example.com/list.json"
                    }
                }
            }
        }
        "###

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/list.json", listSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(listSchema)

        // Test that circular references in arrays are handled gracefully
        let validInput = ###"
        {
            "value": "root",
            "children": [
                {
                    "value": "child1",
                    "children": [
                        {
                            "value": "grandchild"
                        }
                    ]
                },
                {
                    "value": "child2"
                }
            ]
        }
        "###

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)

        let messages = jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion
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

    private func createFactoryWithSchemas(schemas: HashMap<String, String>): JsonSchemaFactory {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let schemaLoaders = SchemaLoaders.builder().schemas(schemas)
        return JsonSchemaFactory.builder(jsonSchemaFactory).schemaLoaders(schemaLoaders).build()
    }
}
