package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonString

@Test
public class ContentMediaTypeValidatorTest {
    @TestCase
    public func testValidatorWithBase64Content(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchemaWithContentEncoding()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.newInstance(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with valid base64 JSON
        let testNode = JsonString("eyJuYW1lIjogInRlc3QiLCAidmFsdWUiOiAxMjN9") // {"name": "test", "value": 123}
        let executionContext = ExecutionContext()
        let messages = validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JSON_POINTER))
        for (message in messages) {
            println(message.toString())
        }

        @Assert(messages.size, 0) // Should be valid
    }

    @TestCase
    public func testValidatorWithInvalidBase64Content(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchemaWithContentEncoding()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.newInstance(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with invalid base64
        let testNode = JsonString("invalid-base64!")
        let executionContext = ExecutionContext()
        let messages = validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JSON_POINTER))

        @Assert(messages.size > 0) // Should be invalid
        @Assert(messages.iterator().next().getOrThrow().getMessage(), "/: is not a content media type application/json")
    }

    @TestCase
    public func testValidatorWithValidMimeType(): Unit {
        let schemaNode = JsonString("text/plain")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.newInstance(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with valid content
        let testNode = JsonString("some text content")
        let executionContext = ExecutionContext()
        let messages = validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JSON_POINTER))

        @Assert(messages.size, 0) // Should be valid
    }

    @TestCase
    public func testValidatorWithNonStringValue(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.newInstance(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with non-string value (should be ignored)
        let testNode = JsonValue.fromStr("123")
        let executionContext = ExecutionContext()
        let messages = validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JSON_POINTER))

        @Assert(messages.size, 0) // Should be ignored
    }

    @TestCase
    public func testMimeTypeWithCharset(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        // Valid MIME type with charset parameter that should match
        let mimeType = "application/json; charset=\"utf-8\""
        let schemaNode = JsonString(mimeType)
        let validator = ContentMediaTypeValidator.newInstance(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("some content")
        let executionContext = ExecutionContext()
        let messages = validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JSON_POINTER))

        @Assert(messages.size, 0) // Should be valid (no validation errors)
    }

    @TestCase
    public func testValidatorWithInvalidMimeType(): Unit {
        let schemaNode = JsonString("invalid/mime/type")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.newInstance(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with content
        let testNode = JsonString("some content")
        let executionContext = ExecutionContext()
        let messages = validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JSON_POINTER))

        @Assert(messages.size > 0) // Should be invalid
        @Assert(messages.iterator().next().isSome())
    }

    private func createTestParentSchema(schemaNode!: JsonObject = JsonObject()): JsonSchema {
        let validationContext = ValidationContext(
            JsonMetaSchema.getV202012(),
            JsonSchemaFactory.getInstance(VersionFlag.V202012),
            SchemaValidatorsConfig.builder().build()
        )
        JsonSchema(
            validationContext,
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JSON_POINTER),
            schemaNode,
            Option.None,
            false
        )
    }

    private func createTestParentSchemaWithContentEncoding(): JsonSchema {
        // Create a test schema with contentEncoding
        let schemaNode = JsonObject()
        schemaNode.put("contentEncoding", JsonString("base64"))
        createTestParentSchema(schemaNode: schemaNode)
    }

    private func createTestValidationContext(): ValidationContext {
        ValidationContext(
            JsonMetaSchema.getV202012(),
            JsonSchemaFactory.getInstance(VersionFlag.V202012),
            SchemaValidatorsConfig.builder().build()
        )
    }
}
