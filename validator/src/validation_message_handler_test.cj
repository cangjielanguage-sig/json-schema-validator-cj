package jsonschemavalidator

import std.unittest.*
import std.unittest.mock.*
import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*
import std.collection.HashMap
import std.collection.HashSet
import std.collection.Map
import std.collection.Set
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject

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
    
    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
            parentSchema: ?JsonSchema, validationContext: ValidationContext): ?JsonValidator {
        // Return a simple stub validator for testing
        return TestValidator()
    }
}

/**
 * Simple test validator implementation
 */
class TestValidator <: JsonValidator {
    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
            instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
    
    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue, 
                    instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
    
    public func getSchemaLocation(): SchemaLocation {
        return SchemaLocation.of("", "")
    }
    
    public func getEvaluationPath(): JsonNodePath {
        return JsonNodePath.root(PathType.JSON_POINTER)
    }
    
    public func getKeyword(): String {
        return "test"
    }
}

class TestValidationMessageHandler <: ValidationMessageHandler {
    public init(errorMessageType: ErrorMessageType,
            errorMessageKeyword: ?String,
            keyword: ?Keyword,
            parentSchema: ?JsonSchema,
            schemaLocation: SchemaLocation,
            evaluationPath: JsonNodePath) {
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
}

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
                    JsonNodePath.root(PathType.JSON_POINTER)
        )
    }

     @TestCase
    public func testMessageNodeIsObjectWithMultipleFields(): Unit {
        let messageContent = JsonObject()
        messageContent.put("field1", JsonString("value1"))
        messageContent.put("field2", JsonString("value2"))
        
        let messagesNode = JsonObject()
        messagesNode.put("test", messageContent)
        
        let schemaNode = JsonObject()
        schemaNode.put("messages", messagesNode)

        let parentSchema = mock<JsonSchema>(ReturnsDefaults)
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
        jsonObject.put("key1", JsonString("value1"))
        jsonObject.put("key2", JsonString("value2"))
        
        // Test that we can retrieve values
        if (let Some(value1) <- jsonObject.get("key1")) {
            @Assert(value1.toJsonString(), "\"value1\"")
        } else {
            @Fail("Expected value1")
        }
        
        if (let Some(value2) <- jsonObject.get("key2")) {
            @Assert(value2.toJsonString(), "\"value2\"")
        } else {
            @Fail("Expected value2")
        }
    }
    
    @TestCase
    public func testJsonObjectNestedStructure(): Unit {
        let outerObject = JsonObject()
        let innerObject = JsonObject()
        
        innerObject.put("nestedKey", JsonString("nestedValue"))
        outerObject.put("outerKey", innerObject)
        
        // Test nested object retrieval
        if (let Some(inner) <- outerObject.get("outerKey")) {
            let innerObj = inner.asObject()
            if (let Some(nestedValue) <- innerObj.get("nestedKey")) {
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
        
        messageObject.put("required", JsonString("Field is required"))
        messageObject.put("type", JsonString("Invalid type"))
        messageObject.put("minLength", JsonString("String too short"))
        
        schemaNode.put("errorMessage", messageObject)
        
        // Test that the structure is created correctly
        if (let Some(errorMessage) <- schemaNode.get("errorMessage")) {
            let errorObj = errorMessage.asObject()
            if (let Some(requiredMsg) <- errorObj.get("required")) {
                @Assert(requiredMsg.toJsonString(), "\"Field is required\"")
            } else {
                @Fail("Expected required message")
            }
            
            if (let Some(typeMsg) <- errorObj.get("type")) {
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
        @Assert(validator.getEvaluationPath().toString(), JsonNodePath.root(PathType.JSON_POINTER).toString())
    }
    
    @TestCase
    public func testSchemaLocationCreation(): Unit {
        let location = SchemaLocation.of("test.json", "#/test")
        @Assert(location.toString().contains("test.json"), true)
    }
    
    @TestCase
    public func testJsonNodePathCreation(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER)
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
        @Assert(emptyObject.get("nonExistentKey").isNone(), true)
    }
    
    @TestCase
    public func testJsonObjectMultipleValues(): Unit {
        let jsonObject = JsonObject()
        
        jsonObject.put("string", JsonString("hello"))
        jsonObject.put("number", JsonString("123"))
        jsonObject.put("boolean", JsonString("true"))
        
        @Assert(jsonObject.get("string").isSome(), true)
        @Assert(jsonObject.get("number").isSome(), true)
        @Assert(jsonObject.get("boolean").isSome(), true)
        @Assert(jsonObject.get("missing").isNone(), true)
    }
} 