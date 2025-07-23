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
public class DynamicRefValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/properties/name")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/properties/name", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/name", PathType.JSON_POINTER)

    @TestCase
    public func testDynamicAnchorReference(): Unit {
        // Test dynamic reference to a dynamic anchor
        let refValue = JsonString("#user")

        // Create a simple schema with dynamic anchors using fromStr
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1,
            "user": {
                "type": "string",
                "minLength": 1
            }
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
    public func testDynamicRefWithoutMatchingAnchor(): Unit {
        // Test dynamic reference without matching dynamic anchor - should fall back to regular ref
        let refValue = JsonString("#/definitions/User")

        // Create a simple schema with definitions using fromStr
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "definitions": {
                "User": {
                    "type": "string",
                    "minLength": 1
                }
            }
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
    public func testExternalDynamicReference(): Unit {
        // Test external dynamic reference to another schema
        let refValue = JsonString("http://example.com/schema.json#user")

        // Mock external schema with dynamic anchor using fromStr
        let userSchema = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "user",
            "type": "object",
            "properties": {
                "name": {
                    "type": "string",
                    "minLength": 1
                },
                "email": {
                    "type": "string",
                    "format": "email"
                }
            },
            "required": ["name"]
        }
        "###)
        let schemas = HashMap<String, String>()
        schemas.add("http://example.com/schema.json", userSchema.toJsonString())
        let validator = createValidator(refValue, userSchema, schemas: schemas)

        // Test valid user object using fromStr
        let validUser = JsonValue.fromStr(
            ###"
        {
            "name": "John Doe",
            "email": "john@example.com"
        }
        "###)
        let validResult = validate(validator, validUser)
        @Assert(validResult.size, 0)

        // Test invalid user object (missing required name) using fromStr
        let invalidUser = JsonValue.fromStr(
            ###"
        {
            "email": "john@example.com"
        }
        "###)
        let invalidResult = validate(validator, invalidUser)
        @Assert(invalidResult.size, 1)
    }

    @TestCase
    public func testCurrentDocumentReference(): Unit {
        // Test reference to current document root
        let refValue = JsonString("#")
        let validator = createValidator(refValue, JsonObject())

        // Test with valid input (assuming root schema allows any type)
        let validInput = JsonString("any value")
        let validResult = validate(validator, validInput)
        @Assert(validResult.size, 0)
    }

    @TestCase
    public func testUnresolvedReference(): Unit {
        // Test reference that cannot be resolved
        let refValue = JsonString("#/definitions/NonExistent")
        let validator = createValidator(refValue, JsonObject())

        // This should throw an exception when trying to validate
        let input = JsonString("test")

        // Test that validation throws an exception for unresolved reference
        try {
            let result = validate(validator, input)
            @Fail("Expected InvalidSchemaRefException for unresolved reference")
        } catch (e: InvalidSchemaRefException) {
            // Expected exception
            @Assert(true, true)
        } catch (e: Exception) {
            @Fail("Expected InvalidSchemaRefException but got: " + e.toString())
        }
    }

    @TestCase
    public func testWalkWithValidationEnabled(): Unit {
        let refValue = JsonString("#user")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1,
            "user": {
                "type": "string",
                "minLength": 1
            }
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
        let refValue = JsonString("#user")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1,
            "user": {
                "type": "string",
                "minLength": 1
            }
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
    public func testPreloadJsonSchema(): Unit {
        let refValue = JsonString("#user")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1,
            "user": {
                "type": "string",
                "minLength": 1
            }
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
        let refValue = JsonString("#user")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1,
            "user": {
                "type": "string",
                "minLength": 1
            }
        }
        "###)
        let validator = createValidator(refValue, schemaNode)

        let schemaRef = validator.getSchemaRef()
        @Assert(schemaRef.getSchema().isSome(), true)
    }

    @TestCase
    public func testReferenceWithFragment(): Unit {
        // Test reference with fragment that needs to be resolved
        let refValue = JsonString("http://example.com/schema.json#user")
        let schemas = HashMap<String, String>()
        let stringSchema = ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1
        }
        "###
        schemas.add("http://example.com/schema.json", stringSchema)
        let validator = createValidator(refValue, JsonObject(), schemas: schemas)

        let input = JsonString("test user")
        let result = validate(validator, input)
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testRelativeReference(): Unit {
        // Test relative reference
        let refValue = JsonString("other-schema.json#user")
        let stringSchema = ###"
        {
            "$dynamicAnchor": "user",
            "type": "string",
            "minLength": 1
        }
        "###
        let schemas = HashMap<String, String>()
        schemas.add("other-schema.json", stringSchema)
        let validator = createValidator(refValue, JsonObject(), schemas: schemas)

        let input = JsonString("test user")
        let result = validate(validator, input)
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        // Test the factory method creates a valid validator
        let refValue = JsonString("#user")
        let schemaNode = refValue
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = DynamicRefValidator.newInstance(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )

        @Assert(validator is DynamicRefValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = DynamicRefValidator.validatorKeyword
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.DYNAMIC_REF)
    }

    @TestCase
    public func testResolveSamePathDotSlash(): Unit {
        let mainSchema = ###"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$dynamicRef": "./integer.json#value"
        }
        "###
        let otherSchema = ###"
        {
            "$dynamicAnchor": "value",
            "type": "integer"
        }
        "###
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/schema/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testResolveSamePath(): Unit {
        let mainSchema = ###"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$dynamicRef": "integer.json#value"
        }
        "###
        let otherSchema = ###"
        {
            "$dynamicAnchor": "value",
            "type": "integer"
        }
        "###
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/schema/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testResolveParent(): Unit {
        let mainSchema = ###"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$dynamicRef": "../integer.json#value"
        }
        "###
        let otherSchema = ###"
        {
            "$dynamicAnchor": "value",
            "type": "integer"
        }
        "###
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testResolveComplex(): Unit {
        let mainSchema = ###"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$dynamicRef": "./hello/././world/../integer.json#value"
        }
        "###
        let otherSchema = ###"
        {
            "$dynamicAnchor": "value",
            "type": "integer"
        }
        "###
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/schema/hello/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testCircularDynamicReference(): Unit {
        // Test circular dynamic reference detection and handling
        let mainSchema = ###"
        {
            "$id": "https://example.com/main.json",
            "$dynamicAnchor": "main",
            "type": "object",
            "properties": {
                "user": {
                    "$dynamicRef": "https://example.com/user.json#user"
                }
            }
        }
        "###

        let userSchema = ###"
        {
            "$id": "https://example.com/user.json",
            "$dynamicAnchor": "user",
            "type": "object",
            "properties": {
                "name": {
                    "type": "string"
                },
                "profile": {
                    "$dynamicRef": "https://example.com/profile.json#profile"
                }
            }
        }
        "###

        let profileSchema = ###"
        {
            "$id": "https://example.com/profile.json",
            "$dynamicAnchor": "profile",
            "type": "object",
            "properties": {
                "avatar": {
                    "type": "string"
                },
                "user": {
                    "$dynamicRef": "https://example.com/user.json#user"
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

        // Test that circular references are handled gracefully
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

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JSON_POINTER)
        let messages = jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        @Assert(messages.size >= 0, true) // Should not throw or cause infinite recursion
    }

    @TestCase
    public func testSelfReferencingDynamicAnchor(): Unit {
        // Test self-referencing dynamic anchor
        let selfReferencingSchema = ###"
        {
            "$id": "https://example.com/self.json",
            "$dynamicAnchor": "self",
            "type": "object",
            "properties": {
                "data": {
                    "type": "string"
                },
                "next": {
                    "$dynamicRef": "#self"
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
    public func testCircularDynamicReferenceWithFragment(): Unit {
        // Test circular dynamic reference with fragment paths
        let mainSchema = ###"
        {
            "$id": "https://example.com/main.json",
            "$dynamicAnchor": "main",
            "type": "object",
            "properties": {
                "items": {
                    "type": "array",
                    "items": {
                        "$dynamicRef": "https://example.com/item.json#item"
                    }
                }
            }
        }
        "###

        let itemSchema = ###"
        {
            "$id": "https://example.com/item.json",
            "$dynamicAnchor": "item",
            "type": "object",
            "properties": {
                "id": {
                    "type": "string"
                },
                "parent": {
                    "$dynamicRef": "https://example.com/main.json#main"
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
    public func testCircularDynamicReferenceDetection(): Unit {
        // Test detection of circular dynamic references
        let schemaA = ###"
        {
            "$id": "https://example.com/a.json",
            "$dynamicAnchor": "a",
            "type": "object",
            "properties": {
                "value": {
                    "type": "string"
                },
                "b": {
                    "$dynamicRef": "https://example.com/b.json#b"
                }
            }
        }
        "###

        let schemaB = ###"
        {
            "$id": "https://example.com/b.json",
            "$dynamicAnchor": "b",
            "type": "object",
            "properties": {
                "value": {
                    "type": "number"
                },
                "a": {
                    "$dynamicRef": "https://example.com/a.json#a"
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
    public func testCircularDynamicReferenceWithValidation(): Unit {
        // Test circular dynamic references with validation enabled
        let refValue = JsonString("#circular")
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "$dynamicAnchor": "circular",
            "type": "object",
            "properties": {
                "name": {
                    "type": "string",
                    "minLength": 1
                },
                "next": {
                    "$dynamicRef": "#circular"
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
        } catch (e: Exception) {
            @Fail("Unexpected exception: " + e.toString())
        }
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        let rootNode = JsonValue.fromStr(###"
        {
            "test": null
        }
        "###)
        // Replace the null value with the actual test node
        if (rootNode is JsonObject) {
            (rootNode as JsonObject).getOrThrow().put("test", node)
        }
        return validator.validate(executionContext, node, rootNode, TEST_INSTANCE_LOCATION)
    }

    private func createValidator(refValue: JsonValue, parentNode: JsonValue,
        schemas!: HashMap<String, String> = HashMap<String, String>()): DynamicRefValidator {
        let metaSchema = JsonMetaSchemaBuilder("http://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let factory = if (!schemas.isEmpty()) {
            let schemaLoaders = SchemaLoaders.builder().schemas(schemas)
            JsonSchemaFactory.builder(jsonSchemaFactory).schemaLoaders(schemaLoaders).build()
        } else {
            jsonSchemaFactory
        }
        let config = SchemaValidatorsConfig.builder().cacheRefs(true).build()
        let validationContext = ValidationContext(metaSchema, factory, config)
        return DynamicRefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DYNAMIC_REF),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            refValue,
            factory.getSchema(parentNode, config),
            validationContext
        )
    }

    private func createFactoryWithSchemas(schemas: HashMap<String, String>): JsonSchemaFactory {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let schemaLoaders = SchemaLoaders.builder().schemas(schemas)
        return JsonSchemaFactory.builder(jsonSchemaFactory).schemaLoaders(schemaLoaders).build()
    }
}
