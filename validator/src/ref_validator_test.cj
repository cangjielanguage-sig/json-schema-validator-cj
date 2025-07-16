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
public class RefValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/properties/name")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/properties/name", PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/name", PathType.JSON_POINTER)

    @TestCase
    public func testInternalReference(): Unit {
        // Test internal reference to a definition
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
    public func testExternalReference(): Unit {
        // Test external reference to another schema
        let refValue = JsonString("http://example.com/schema.json")

        // Mock external schema with address definition using fromStr
        let addressSchema = JsonValue.fromStr(
            ###"
        {
            "type": "object",
            "properties": {
                "street": {
                    "type": "string"
                },
                "city": {
                    "type": "string"
                }
            },
            "required": ["street", "city"]
        }
        "###)
        let schemas = HashMap<String, String>()
        schemas.add("http://example.com/schema.json", addressSchema.toJsonString())
        let validator = createValidator(refValue, addressSchema, schemas: schemas)

        // Test valid address object using fromStr
        let validAddress = JsonValue.fromStr(
            ###"
        {
            "street": "123 Main St",
            "city": "Anytown"
        }
        "###)
        let validResult = validate(validator, validAddress)
        @Assert(validResult.size, 0)

        // Test invalid address object (missing required fields) using fromStr
        let invalidAddress = JsonValue.fromStr(
            ###"
        {
            "street": "123 Main St"
        }
        "###)
        // Missing city field
        let invalidResult = validate(validator, invalidAddress)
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
        let refValue = JsonString("#/definitions/User")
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
        let refValue = JsonString("#/definitions/User")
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
        let refValue = JsonString("#/definitions/User")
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

        let schemaRef = validator.getSchemaRef()
        @Assert(schemaRef.getSchema().isSome(), true)
    }

    @TestCase
    public func testReferenceWithFragment(): Unit {
        // Test reference with fragment that needs to be resolved
        let refValue = JsonString("http://example.com/schema.json#/definitions/User")
        let schemas = HashMap<String, String>()
        let stringSchema = ###"
        {
            "definitions": {
                "User": {
                    "type": "string"
                }
            },
            "type": "string"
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
        let refValue = JsonString("other-schema.json#/definitions/User")
        let stringSchema = ###"
        {
            "definitions": {
                "User": {
                    "type": "string"
                }
            },
            "type": "string"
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
        let refValue = JsonString("#/definitions/User")
        let schemaNode = refValue
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = RefValidator.newInstance(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )

        @Assert(validator is RefValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = RefValidator.validatorKeyword
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.REF)
    }

    @TestCase
    public func testResolveSamePathDotSlash(): Unit {
        let mainSchema = ###"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$ref": "./integer.json"
        }
        "###
        let otherSchema = ###"
        {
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
            "$ref": "integer.json"
        }
        "###
        let otherSchema = ###"
        {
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
            "$ref": "../integer.json"
        }
        "###
        let otherSchema = ###"
        {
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
            "$ref": "./hello/././world/../integer.json"
        }
        "###
        let otherSchema = ###"
        {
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
        return validator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
    }

    private func createValidator(refValue: JsonValue, parentNode: JsonValue,
        schemas!: HashMap<String, String> = HashMap<String, String>()): RefValidator {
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
        return RefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REF),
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
