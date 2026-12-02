package jsonschemavalidator

import std.unittest.AssertIntermediateException
import std.unittest.AssertException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.expectCaughtUnexpectedE
import std.unittest.fail
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.mock.ConfigureMock
import std.unittest.mock.StubMode
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.collection.HashMap
import std.collection.HashSet
import std.collection.Map
import std.collection.Set
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class ValidationMessageHandlerTest {
    private func createHandler(
        errorMessageKeyword: ?String,
        parentSchema: ?JsonSchema,
        keyword: ?Keyword
    ): TestValidationMessageHandler {
        TestValidationMessageHandler(
            DefaultErrorMessageType.of("testErrorType"),
            errorMessageKeyword,
            keyword,
            parentSchema,
            SchemaLocation.of("test.json"),
            JsonNodePath.root(PathType.JsonPointer)
        )
    }

    @TestCase
    public func testMessageNodeIsObjectWithMultipleFields(): Unit {
        let messageContent = JsonObject()
        messageContent.put(StringCacheManager.intern("field1"), JsonString("value1"))
        messageContent.put(StringCacheManager.intern("field2"), JsonString("value2"))

        let messagesNode = JsonObject()
        messagesNode.put(StringCacheManager.intern("test"), messageContent)

        let schemaNode = JsonObject()
        schemaNode.put(StringCacheManager.intern("messages"), messagesNode)

        let parentSchema = mock<JsonSchema>(StubMode.ReturnsDefaults)
        @On(parentSchema.getSchemaNode()).returns(schemaNode)

        let handler = createHandler(
            Option.Some("messages"),
            Option.Some(parentSchema),
            Option.Some(AnnotationKeyword("test"))
        )

        let resultOpt = handler.getCalculatedErrorMessage()
        if (let Some(result) <- resultOpt) {
            @Assert(0, result.size)
        }
    }

    @TestCase
    public func testJsonObjectPutMethod(): Unit {
        let jsonObject = JsonObject()
        jsonObject.put(StringCacheManager.intern("key1"), JsonString("value1"))
        jsonObject.put(StringCacheManager.intern("key2"), JsonString("value2"))

        // Test that we can retrieve values
        if (let Some(value1) <- jsonObject.get(StringCacheManager.intern("key1"))) {
            @Assert(value1.toJsonString(), "\"value1\"")
        } else {
            @Fail("Expected value1")
        }

        if (let Some(value2) <- jsonObject.get(StringCacheManager.intern("key2"))) {
            @Assert(value2.toJsonString(), "\"value2\"")
        } else {
            @Fail("Expected value2")
        }
    }

    @TestCase
    public func testJsonObjectNestedStructure(): Unit {
        let outerObject = JsonObject()
        let innerObject = JsonObject()

        innerObject.put(StringCacheManager.intern("nestedKey"), JsonString("nestedValue"))
        outerObject.put(StringCacheManager.intern("outerKey"), innerObject)

        // Test nested object retrieval
        if (let Some(inner) <- outerObject.get(StringCacheManager.intern("outerKey"))) {
            let innerObj = inner.asObject()
            if (let Some(nestedValue) <- innerObj.get(StringCacheManager.intern("nestedKey"))) {
                @Assert(nestedValue.toJsonString(), "\"nestedValue\"")
            } else {
                @Fail("Expected nested value")
            }
        } else {
            @Fail("Expected inner object")
        }
    }

    @TestCase
    public func testJsonObjectWithErrorMessages(): Unit {
        let schemaNode = JsonObject()
        let messageObject = JsonObject()

        messageObject.put(StringCacheManager.intern("required"), JsonString("Field is required"))
        messageObject.put(StringCacheManager.intern("type"), JsonString("Invalid type"))
        messageObject.put(StringCacheManager.intern("minLength"), JsonString("String too short"))

        schemaNode.put(StringCacheManager.intern("errorMessage"), messageObject)

        // Test that the structure is created correctly
        if (let Some(errorMessage) <- schemaNode.get(StringCacheManager.intern("errorMessage"))) {
            let errorObj = errorMessage.asObject()
            if (let Some(requiredMsg) <- errorObj.get(StringCacheManager.intern("required"))) {
                @Assert(requiredMsg.toJsonString(), "\"Field is required\"")
            } else {
                @Fail("Expected required message")
            }

            if (let Some(typeMsg) <- errorObj.get(StringCacheManager.intern("type"))) {
                @Assert(typeMsg.toJsonString(), "\"Invalid type\"")
            } else {
                @Fail("Expected type message")
            }
        } else {
            @Fail("Expected error message object")
        }
    }

    @TestCase
    public func testCustomErrorMessageType(): Unit {
        let errorCode = "CUSTOM_ERROR_001"
        let errorMessageType = CustomErrorMessageType.of(errorCode)

        @Assert(errorMessageType.getErrorCode(), errorCode)
        @Assert(errorMessageType.getErrorCodeValue(), errorCode)
    }

    @TestCase
    public func testTestKeyword(): Unit {
        let keywordValue = "testKeyword"
        let keyword = TestKeyword(keywordValue)

        @Assert(keyword.getValue(), keywordValue)
    }

    @TestCase
    public func testTestValidator(): Unit {
        let validator = TestValidator()

        @Assert(validator.getKeyword(), "test")
        @Assert(validator.getSchemaLocation().toString(), SchemaLocation.of("", "").toString())
        @Assert(validator.getEvaluationPath().toString(), JsonNodePath.root(PathType.JsonPointer).toString())
    }

    @TestCase
    public func testSchemaLocationCreation(): Unit {
        let location = SchemaLocation.of("test.json", "#/test")
        @Assert(location.toString().contains("test.json"), true)
    }

    @TestCase
    public func testJsonNodePathCreation(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer)
        @Assert(path.toString(), String.empty)
    }

    @TestCase
    public func testHashMapOperations(): Unit {
        let map = HashMap<String, String>()
        map.add("key1", "value1")
        map.add("key2", "value2")

        @Assert(map.size, 2)
        if (let Some(value1) <- map.get("key1")) {
            @Assert(value1, "value1")
        } else {
            @Fail("Expected value1")
        }
        if (let Some(value2) <- map.get("key2")) {
            @Assert(value2, "value2")
        } else {
            @Fail("Expected value2")
        }
    }

    @TestCase
    public func testJsonStringCreation(): Unit {
        let jsonString = JsonString("test value")

        @Assert(jsonString.toJsonString(), "\"test value\"")
    }

    @TestCase
    public func testJsonObjectEmptyCreation(): Unit {
        let emptyObject = JsonObject()

        // Test that empty object behaves correctly
        @Assert(emptyObject.get(StringCacheManager.intern("nonExistentKey")).isNone(), true)
    }

    @TestCase
    public func testJsonObjectMultipleValues(): Unit {
        let jsonObject = JsonObject()

        jsonObject.put(StringCacheManager.intern("string"), JsonString("hello"))
        jsonObject.put(StringCacheManager.intern("number"), JsonString("123"))
        jsonObject.put(StringCacheManager.intern("boolean"), JsonString("true"))

        @Assert(jsonObject.get(StringCacheManager.intern("string")).isSome(), true)
        @Assert(jsonObject.get(StringCacheManager.intern("number")).isSome(), true)
        @Assert(jsonObject.get(StringCacheManager.intern("boolean")).isSome(), true)
        @Assert(jsonObject.get(StringCacheManager.intern("missing")).isNone(), true)
    }

    @TestCase
    public func testFailFastAssertionExceptionIsThrown(): Unit {
        let schemaNode = JsonObject()
        let errorMessage = JsonObject()
        let nested = JsonObject()
        nested.put(StringCacheManager.intern("test"), JsonString("Test message"))
        errorMessage.put(StringCacheManager.intern("test"), nested)
        schemaNode.put(StringCacheManager.intern("errorMessage"), errorMessage)

        let parentSchema = mock<JsonSchema>(StubMode.ReturnsDefaults)
        @On(parentSchema.getSchemaNode()).returns(schemaNode)

        let handler = createHandler(
            Option.Some("errorMessage"),
            Option.Some(parentSchema),
            Option.Some(AnnotationKeyword("test"))
        )

        let ex = @ExpectThrows[FailFastAssertionException]({ handler.buildWithFailFast() })
        @Assert(true, ex?.getValidationMessages().size == 1)
        @Assert("testErrorType", ex?.getValidationMessage().getCode().getOrThrow())

        let messages = ex?.getValidationMessages()
        @Assert(1, messages?.size)
        let msg = messages?.iterator().next().getOrThrow()
        @Assert("testErrorType", msg?.getCode().getOrThrow())

        @Assert(true, msg == ex?.getValidationMessage())
    }
}

/**
 * Test implementation of Keyword interface
 */
class TestKeyword <: Keyword {
    private let value: String

    public init(value: String) {
        this.value = value
    }

    public func getValue(): String {
        return value
    }

    public func newValidator(_: SchemaLocation, _: JsonNodePath, _: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        // Return a simple stub validator for testing
        return TestValidator()
    }
}

/**
 * Simple test validator implementation
 */
// cjlint-ignore -start !G.ITF.04
class TestValidator <: JsonValidator {
    public func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Unit {
        // Test validator doesn't produce validation errors
    }

    public func walk(
        _: ExecutionContext,
        _: JsonValue,
        _: JsonValue,
        _: JsonNodePath,
        _: Bool
    ): Unit {
        // Test validator doesn't produce validation errors
    }

    public func getSchemaLocation(): SchemaLocation {
        SchemaLocation.of("", "")
    }

    public func getEvaluationPath(): JsonNodePath {
        JsonNodePath.root(PathType.JsonPointer)
    }

    public func getKeyword(): String {
        "test"
    }
}

class TestValidationMessageHandler <: ValidationMessageHandler {
    public init(
        errorMessageType: ErrorMessageType,
        errorMessageKeyword: ?String,
        keyword: ?Keyword,
        parentSchema: ?JsonSchema,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath
    ) {
        super(
            errorMessageType,
            errorMessageKeyword,
            keyword,
            parentSchema,
            schemaLocation,
            evaluationPath
        )
    }

    public func getCalculatedErrorMessage(): ?Map<String, String> {
        return errorMessage
    }

    public func buildWithFailFast(): ValidationMessage {
        return this.message().setFailFast(true).build()
    }
}
// cjlint-ignore -end !G.ITF.04
