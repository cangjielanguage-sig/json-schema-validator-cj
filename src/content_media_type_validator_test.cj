package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.Set
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonString
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class ContentMediaTypeValidatorTest {
    @TestCase
    public func testValidatorWithBase64Content(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchemaWithContentEncoding()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with valid base64 JSON
        let testNode = JsonString("eyJuYW1lIjogInRlc3QiLCAidmFsdWUiOiAxMjN9") // {"name": "test", "value": 123}
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size, 0) // Should be valid
    }

    @TestCase
    public func testValidatorWithInvalidBase64Content(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchemaWithContentEncoding()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with invalid base64
        let testNode = JsonString("invalid-base64!")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size > 0) // Should be invalid
        @Assert(messages.iterator().next().getOrThrow().getMessage(), ": is not a content media type application/json")
    }

    @TestCase
    public func testValidatorWithValidMimeType(): Unit {
        let schemaNode = JsonString("text/plain")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with valid content
        let testNode = JsonString("some text content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size, 0) // Should be valid
    }

    @TestCase
    public func testJsonWithoutEncodingValid(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("{\"a\":1}")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testJsonWithoutEncodingInvalid(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("not json")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testBase64ValidButNotJson(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchemaWithContentEncoding()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // base64("not json") = bm90IGpzb24=
        let testNode = JsonString("bm90IGpzb24=")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testBase64InvalidUtf8Decoding(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchemaWithContentEncoding()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // bytes 0xFF 0xFF in base64 is //8= (invalid UTF-8)
        let testNode = JsonString("//8=")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        // Strict behavior: undecodable UTF-8 must be rejected
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testValidatorWithNonStringValue(): Unit {
        let schemaNode = JsonString("application/json")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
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

    @TestCase
    public func testMimeTypeWithCharset(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        // Valid MIME type with charset parameter that should match
        let mimeType = "application/json; charset=\"utf-8\""
        let schemaNode = JsonString(mimeType)
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("some content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size, 0) // Should be valid (no validation errors)
    }

    @TestCase
    public func testMimeTypeWithMultipleParams(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let mimeType = "text/plain; charset=utf-8; format=flowed"
        let schemaNode = JsonString(mimeType)
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("abc")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testMimeTypeWithQuotedParamEscapes(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let mimeType = "application/example; title=\"hello\\\"world\""
        let schemaNode = JsonString(mimeType)
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testJsonWithUnsupportedEncodingUsesDirectJsonParsing(): Unit {
        let schemaNode = JsonString("application/json")
        // Unsupported encoding should be ignored; fall back to direct JSON parse
        let schemaObj = JsonObject()
        schemaObj.put(StringCacheManager.intern("contentEncoding"), JsonString("gzip"))
        let parentSchema = createTestParentSchema(schemaNode: schemaObj)
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("{\"k\":1}")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testMimeTypeTabBeforeParams(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        // Tab before params should be treated as linear whitespace
        let mimeType = "text/plain\t; charset=utf-8"
        let schemaNode = JsonString(mimeType)
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("any content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testVendorXTopLevelTypeValid(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("application/x-custom; param=value")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let testNode = JsonString("content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size, 0)
    }

    @TestCase
    public func testInvalidMimeTypeMissingSubtype(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("text;")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testInvalidParamsSyntax(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("text/plain; charset")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testTrailingSemicolonParamsInvalid(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("text/plain; charset=utf-8;")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let testNode = JsonString("content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testMissingSemicolonBeforeParamsInvalid(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        // Space instead of ';' should be invalid per header parser
        let schemaNode = JsonString("text/plain charset=utf-8")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let testNode = JsonString("content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testHeaderMissingSlashBetweenTypeAndSubtype(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("textplain; charset=utf-8")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let executionContext = ExecutionContext()
        validator.validate(executionContext, JsonString("content"), JsonString("content"),
            JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testHeaderEmptySubtypeInvalid(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("text/")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let executionContext = ExecutionContext()
        validator.validate(executionContext, JsonString("content"), JsonString("content"),
            JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testQuotedParamUnclosedQuoteInvalid(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("text/plain; title=\"unterminated")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let executionContext = ExecutionContext()
        validator.validate(executionContext, JsonString("x"), JsonString("x"), JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }

    @TestCase
    public func testQuotedParamBackslashAtEndInvalid(): Unit {
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("text/plain; title=\"hello\\")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )
        let executionContext = ExecutionContext()
        validator.validate(executionContext, JsonString("y"), JsonString("y"), JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
    }
    // Note: annotations branch is exercised in integration tests for validators that support it.

    @TestCase
    public func testValidatorWithInvalidMimeType(): Unit {
        let schemaNode = JsonString("invalid/mime/type")
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        // Test with content
        let testNode = JsonString("some content")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()

        @Assert(messages.size > 0) // Should be invalid
        @Assert(messages.iterator().next().isSome())
    }

    @TestCase
    public func testNonAsciiMediaTypeFailsClosed(): Unit {
        // SEC-L1 / #108 回归：多字节字符使旧的按字节切片扫描抛 UTF-8 边界异常。
        // 非 ASCII 媒体类型（RFC 2045 token 不允许非 ASCII）现被确定性判定为
        // 不匹配：校验失败而非异常逃逸 validate()，也不会被 catch-all 吞掉后
        // 把 schema 缺陷误归因为实例合法。
        let parentSchema = createTestParentSchema()
        let validationContext = createTestValidationContext()

        let schemaNode = JsonString("application/json; title=\"中文说明\"")
        let validator = ContentMediaTypeValidator.NEW_INSTANCE(
            SchemaLocation.of("test"),
            JsonNodePath.root(PathType.JsonPointer),
            schemaNode,
            parentSchema,
            validationContext
        )

        let testNode = JsonString("{\"k\":1}")
        let executionContext = ExecutionContext()
        validator.validate(executionContext, testNode, testNode, JsonNodePath.root(PathType.JsonPointer))
        let messages = executionContext.getValidationErrors()
        @Assert(messages.size > 0)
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

    private func createTestParentSchemaWithContentEncoding(): JsonSchema {
        // Create a test schema with contentEncoding
        let schemaNode = JsonObject()
        schemaNode.put(StringCacheManager.intern("contentEncoding"), JsonString("base64"))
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
