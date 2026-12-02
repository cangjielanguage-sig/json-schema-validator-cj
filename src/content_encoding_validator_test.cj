package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.collection.Set
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonString

@Test
public class ContentEncodingValidatorTest {
    @TestCase
    public func testValidBase64Content(): Unit {
        let schemaNode = JsonString("base64")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentEncodingValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with valid base64 content
        let testNode = JsonString("SGVsbG8gV29ybGQ=") // "Hello World" in base64
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size, 0) // Should be valid
    }

    @TestCase
    public func testInvalidBase64Content(): Unit {
        let schemaNode = JsonString("base64")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentEncodingValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with invalid base64 content
        let testNode = JsonString("invalid@base64!")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size > 0) // Should be invalid
        @Assert(messages.iterator().next().getOrThrow().getMessage(), ": does not match content encoding base64")
    }

    @TestCase
    public func testNonBase64Encoding(): Unit {
        let schemaNode = JsonString("utf-8")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentEncodingValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with any content - non-base64 encodings always pass
        let testNode = JsonString("any content here")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size, 0) // Should be valid (non-base64 encodings are not validated)
    }

    @TestCase
    public func testNonStringValue(): Unit {
        let schemaNode = JsonString("base64")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentEncodingValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with non-string value (should be ignored)
        let testNode = JsonValue.fromStr("123")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size, 0) // Should be ignored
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
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            Option.None,
            false
        )
    }

    private func createTestValidationContext(): ValidationContext {
        ValidationContext(
            JsonMetaSchema.getV202012(),
            JsonSchemaFactory.getInstance(VersionFlag.V202012),
            SchemaValidatorsConfig.builder().build()
        )
    }
}
