package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonBool

@Test
public class RefValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/properties/name")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/properties/name", PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/name", PathType.JsonPointer)

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testInternalReference(): Unit {
        // Test internal reference to a definition
        let refValue = JsonString("#/definitions/User")

        // Create a simple schema with definitions using fromStr
        let schemaNode = JsonValue.fromStr(
            ##"
        {
            "definitions": {
                "User": {
                    "type": "string",
                    "minLength": 1
                }
            }
        }
        "##)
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
            ##"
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
        "##)
        let schemas = HashMap<String, String>()
        schemas.add("http://example.com/schema.json", addressSchema.toJsonString())
        let validator = createValidator(refValue, addressSchema, schemas: schemas)

        // Test valid address object using fromStr
        let validAddress = JsonValue.fromStr(
            ##"
        {
            "street": "123 Main St",
            "city": "Anytown"
        }
        "##)
        let validResult = validate(validator, validAddress)
        @Assert(validResult.size, 0)

        // Test invalid address object (missing required fields) using fromStr
        let invalidAddress = JsonValue.fromStr(##"
        {
            "street": "123 Main St"
        }
        "##)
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
            validate(validator, input)
            @Fail("Expected InvalidSchemaRefException for unresolved reference")
        } catch (_: InvalidSchemaRefException) {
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
            ##"
        {
            "definitions": {
                "User": {
                    "type": "string",
                    "minLength": 1
                }
            }
        }
        "##)
        let validator = createValidator(refValue, schemaNode)

        let input = JsonString("test")
        let rootNode = JsonValue.fromStr(##"
        {
            "name": "test"
        }
        "##)

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, true)
        let result = executionContext.getValidationErrors()
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testPreloadJsonSchema(): Unit {
        let refValue = JsonString("#/definitions/User")
        // Create a simple schema with definitions using fromStr
        let schemaNode = JsonValue.fromStr(
            ##"
        {
            "definitions": {
                "User": {
                    "type": "string",
                    "minLength": 1
                }
            }
        }
        "##)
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
            ##"
        {
            "definitions": {
                "User": {
                    "type": "string",
                    "minLength": 1
                }
            }
        }
        "##)
        let validator = createValidator(refValue, schemaNode)

        let schemaRef = validator.getSchemaRef()
        @Assert(schemaRef.getSchema().isSome(), true)
    }

    @TestCase
    public func testReferenceWithFragment(): Unit {
        // Test reference with fragment that needs to be resolved
        let refValue = JsonString("http://example.com/schema.json#/definitions/User")
        let schemas = HashMap<String, String>()
        let stringSchema = ##"
        {
            "definitions": {
                "User": {
                    "type": "string"
                }
            },
            "type": "string"
        }
        "##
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
        let stringSchema = ##"
        {
            "definitions": {
                "User": {
                    "type": "string"
                }
            },
            "type": "string"
        }
        "##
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

        let validator = RefValidator.NEW_INSTANCE(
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
        let keyword = RefValidator.VALIDATOR_KEYWORD
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.REF)
    }

    @TestCase
    public func testResolveSamePathDotSlash(): Unit {
        let mainSchema = ##"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$ref": "./integer.json"
        }
        "##
        let otherSchema = ##"
        {
            "type": "integer"
        }
        "##
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/schema/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testResolveSamePath(): Unit {
        let mainSchema = ##"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$ref": "integer.json"
        }
        "##
        let otherSchema = ##"
        {
            "type": "integer"
        }
        "##
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/schema/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testResolveParent(): Unit {
        let mainSchema = ##"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$ref": "../integer.json"
        }
        "##
        let otherSchema = ##"
        {
            "type": "integer"
        }
        "##
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testResolveComplex(): Unit {
        let mainSchema = ##"
        {
            "$id": "https://www.example.com/schema/test.json",
            "$ref": "./hello/././world/../integer.json"
        }
        "##
        let otherSchema = ##"
        {
            "type": "integer"
        }
        "##
        let schemas = HashMap<String, String>()
        schemas.add("https://www.example.com/schema/hello/integer.json", otherSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)
        let messages = jsonSchema.validate("\"string\"")
        @Assert(messages.size, 1)
    }

    @TestCase
    public func testCircularDependency(): Unit {
        // Test circular dependency detection and handling
        let mainSchema = ##"{ "$id": "https://example.com/main.json", "type": "object", "properties": { "user": { "$ref": "https://example.com/user.json" } } }"##

        let userSchema = ##"{ "$id": "https://example.com/user.json", "type": "object", "properties": { "name": { "type": "string" }, "profile": { "$ref": "https://example.com/profile.json" } } }"##

        let profileSchema = ##" { "$id": "https://example.com/profile.json", "type": "object", "properties": { "avatar": { "type": "string" }, "user": { "$ref": "https://example.com/user.json" } } }"##

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/main.json", mainSchema)
        schemas.add("https://example.com/user.json", userSchema)
        schemas.add("https://example.com/profile.json", profileSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(mainSchema)

        // Test that circular dependency doesn't cause infinite recursion
        let validInput = ##"{ "user": { "name": "John Doe", "profile": { "avatar": "https://example.com/avatar.jpg" } } }"##

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JsonPointer)

        jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        let messages = executionContext.getValidationErrors()
        // Should not throw exception or cause infinite recursion
        @Assert(messages.size >= 0, true)
    }

    @TestCase
    public func testSelfReferencingSchema(): Unit {
        // Test schema that references itself
        let selfReferencingSchema = ##"
        {
            "$id": "https://example.com/self-ref.json",
            "type": "object",
            "properties": {
                "data": {
                    "type": "string"
                },
                "next": {
                    "$ref": "https://example.com/self-ref.json"
                }
            }
        }
        "##

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/self-ref.json", selfReferencingSchema)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(selfReferencingSchema)

        // Test that self-reference doesn't cause infinite recursion
        let validInput = ##"
        {
            "data": "first level",
            "next": {
                "data": "second level"
            }
        }
        "##

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JsonPointer)

        jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        let messages = executionContext.getValidationErrors()
        // Should not throw exception or cause infinite recursion
        @Assert(messages.size >= 0, true)
    }

    @TestCase
    public func testCircularDependencyWithFragment(): Unit {
        // Test circular dependency with fragment references
        let schemaWithCircularFragment = ##"
        {
            "$id": "https://example.com/circular.json",
            "definitions": {
                "Node": {
                    "type": "object",
                    "properties": {
                        "value": {
                            "type": "string"
                        },
                        "children": {
                            "type": "array",
                            "items": {
                                "$ref": "#/definitions/Node"
                            }
                        }
                    }
                }
            },
            "$ref": "#/definitions/Node"
        }
        "##

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/circular.json", schemaWithCircularFragment)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(schemaWithCircularFragment)

        // Test that circular fragment reference doesn't cause infinite recursion
        let validInput = ##" { "value": "root", "children": [ { "value": "child1", "children": [] }, { "value": "child2", "children": [] } ] } "##

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JsonPointer)

        jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        let messages = executionContext.getValidationErrors()
        // Should not throw exception or cause infinite recursion
        @Assert(messages.size >= 0, true)
    }

    @TestCase
    public func testCircularDependencyDetection(): Unit {
        // Test that circular dependencies are properly detected and handled
        let schemaA = ##"
        {
            "$id": "https://example.com/schema-a.json",
            "type": "object",
            "properties": {
                "b": {
                    "$ref": "https://example.com/schema-b.json"
                }
            }
        }
        "##

        let schemaB = ##"{ "$id": "https://example.com/schema-b.json", "type": "object", "properties": { "c": { "$ref": "https://example.com/schema-c.json" } } } "##

        let schemaC = ##"{ "$id": "https://example.com/schema-c.json", "type": "object", "properties": { "a": { "$ref": "https://example.com/schema-a.json" } } }"##

        let schemas = HashMap<String, String>()
        schemas.add("https://example.com/schema-a.json", schemaA)
        schemas.add("https://example.com/schema-b.json", schemaB)
        schemas.add("https://example.com/schema-c.json", schemaC)

        let factory = createFactoryWithSchemas(schemas)
        let jsonSchema = factory.getSchema(schemaA)

        // Test that A->B->C->A circular dependency doesn't cause infinite recursion
        let validInput = ##"{ "b": { "c": { "a": { "b": { "c": {} } } } } }"##

        let inputNode = JsonValue.fromStr(validInput)
        let rootNode = inputNode
        let executionContext = ExecutionContext()
        let instanceLocation = JsonNodePath.fromString("", PathType.JsonPointer)

        jsonSchema.walk(executionContext, inputNode, rootNode, instanceLocation, true)
        let messages = executionContext.getValidationErrors()
        // Should not throw exception or cause infinite recursion
        @Assert(messages.size >= 0, true)
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        validator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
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
    // cjlint-ignore -end !G.OTH.03

    private func createFactoryWithSchemas(schemas: HashMap<String, String>): JsonSchemaFactory {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let schemaLoaders = SchemaLoaders.builder().schemas(schemas)
        return JsonSchemaFactory.builder(jsonSchemaFactory).schemaLoaders(schemaLoaders).build()
    }

    // cjlint-ignore -start !G.FUN.01
    /**
     * 递归 schema 下 ref 深度≈实例深度：合法深嵌套（未超默认上限 1000）
     * 不得被误判为循环引用（修复前 500 上限会在 600 层抛
     * "likely contains a circular $ref"）。
     */
    @TestCase
    public func testDeepRefChainWithinDefaultLimit(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(
            "{\"definitions\":{\"node\":{\"type\":\"object\",\"properties\":{\"next\":{\"$ref\":\"#/definitions/node\"}}}},\"$ref\":\"#/definitions/node\"}")
        let depth = 600
        let instance = StringBuilder()
        for (_ in 0..depth) {
            instance.append("{\"next\":")
        }
        instance.append("{}")
        for (_ in 0..depth) {
            instance.append("}")
        }
        let messages = schema.validate(instance.toString())
        @Assert(messages.size, 0)
    }
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public func testCircularRefDetected(): Unit {
        // 真环（a→b→a）：同一 (schemaLocation, instanceLocation) 重复进入，
        // 应报 Circular $ref 而不是链深超限
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(
            "{\"definitions\":{\"a\":{\"$ref\":\"#/definitions/b\"},\"b\":{\"$ref\":\"#/definitions/a\"}},\"$ref\":\"#/definitions/a\"}")
        try {
            schema.validate("1")
            @Fail("expected JsonSchemaException for circular $ref")
        } catch (e: JsonSchemaException) {
            @Assert(e.message.contains("Circular $ref"), true)
        }
    }

    @TestCase
    public func testRefEvaluationDepthLimitConfigurable(): Unit {
        // 非循环超长 $ref 链触达可配置上限时，文案只描述深度超限，不声称存在环
        let config = SchemaValidatorsConfig.builder().refEvaluationDepthLimit(50).build()
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(
            "{\"definitions\":{\"node\":{\"type\":\"object\",\"properties\":{\"next\":{\"$ref\":\"#/definitions/node\"}}}},\"$ref\":\"#/definitions/node\"}",
            config)
        let depth = 60
        let instance = StringBuilder()
        for (_ in 0..depth) {
            instance.append("{\"next\":")
        }
        instance.append("{}")
        for (_ in 0..depth) {
            instance.append("}")
        }
        try {
            schema.validate(instance.toString())
            @Fail("expected JsonSchemaException for exceeding refEvaluationDepthLimit")
        } catch (e: JsonSchemaException) {
            @Assert(e.message.contains("maximum $ref evaluation depth of 50"), true)
        }
    }
}
