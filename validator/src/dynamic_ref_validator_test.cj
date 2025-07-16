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
        let validator = createValidator(refValue, JsonObject())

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
            factory.getSchema(parentNode, SchemaValidatorsConfig.builder().build()),
            validationContext
        )
    }

    private func createFactoryWithSchemas(schemas: HashMap<String, String>): JsonSchemaFactory {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let schemaLoaders = SchemaLoaders.builder().schemas(schemas)
        return JsonSchemaFactory.builder(jsonSchemaFactory).schemaLoaders(schemaLoaders).build()
    }
}
