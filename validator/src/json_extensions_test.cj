package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonFloat
import stdx.encoding.json.JsonBool
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonArray
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
class JsonExtensionsTest {
    @TestCase
    public func testTryAsString(): Unit {
        let json = JsonValue.fromStr(##"{"name":"John"}"##)
        @Assert("John", json.asObject().get("name").tryAsString())

        let json2 = JsonValue.fromStr(##"{"name":123}"##)
        @Assert(Option<String>.None, json2.asObject().get("name").tryAsString())
    }

    @TestCase
    public func testTryStringField(): Unit {
        let json = JsonValue.fromStr(##"{"name":"John"}"##)
        @Assert("John", json.tryStringField("name"))
    }

    @TestCase
    public func tryAsInt(): Unit {
        let json = JsonValue.fromStr(##"{"age": 30}"##)
        @Assert(30, json.asObject().get("age").tryAsInt())
    }

    @TestCase
    public func testTryIntField(): Unit {
        let json = JsonValue.fromStr(##"{"age": 30}"##)
        @Assert(30, json.tryIntField("age"))
    }

    @TestCase
    public func tryAsBool(): Unit {
        let json = JsonValue.fromStr(##"{"isStudent": false}"##)
        @Assert(false, json.asObject().get("isStudent").tryAsBool())
    }

    @TestCase
    public func testTryBoolField(): Unit {
        let json = JsonValue.fromStr(##"{"isStudent": false}"##)
        @Assert(false, json.tryBoolField("isStudent"))
    }

    @TestCase
    public func testTryObjectFields(): Unit {
        let json = JsonValue.fromStr(##"{"name":"John", "age": 30, "isStudent": false}"##)
        json.tryObjectFields {
            fieldName: String, value: JsonValue => match (fieldName) {
                case "name" => @Assert("John", value.tryAsString())
                case "age" => @Assert(30, value.tryAsInt())
                case "isStudent" => @Assert(false, value.tryAsBool())
                case _ => ()
            }
        }
    }

    @TestCase
    public func testIsJsTypes(): Unit {
        let jsonNull = JsonValue.fromStr("null")
        @Assert(true, jsonNull.isJsNull())
        @Assert(false, jsonNull.isJsString())
        @Assert(false, jsonNull.isJsObject())

        let jsonObject = JsonValue.fromStr(##"{"key":"value"}"##)
        @Assert(true, jsonObject.isJsObject())
        @Assert(false, jsonObject.isJsArray())
        @Assert(false, jsonObject.isJsNull())

        let jsonArray = JsonValue.fromStr("[1,2,3]")
        @Assert(true, jsonArray.isJsArray())
        @Assert(false, jsonArray.isJsObject())
        @Assert(false, jsonArray.isJsString())

        let jsonString = JsonValue.fromStr(##""hello""##)
        @Assert(true, jsonString.isJsString())
        @Assert(false, jsonString.isJsInt())
        @Assert(false, jsonString.isJsBool())

        let jsonInt = JsonValue.fromStr("42")
        @Assert(true, jsonInt.isJsInt())
        @Assert(false, jsonInt.isJsFloat())
        @Assert(false, jsonInt.isJsString())

        let jsonFloat = JsonValue.fromStr("3.14")
        @Assert(true, jsonFloat.isJsFloat())
        @Assert(false, jsonFloat.isJsInt())
        @Assert(false, jsonFloat.isJsBool())

        let jsonBool = JsonValue.fromStr("true")
        @Assert(true, jsonBool.isJsBool())
        @Assert(false, jsonBool.isJsString())
        @Assert(false, jsonBool.isJsInt())
    }

    @TestCase
    public func testTryFieldsOnNonObjects(): Unit {
        let jsonArray = JsonValue.fromStr("[1,2,3]")
        @Assert(Option<String>.None, jsonArray.tryStringField("key"))
        @Assert(Option<Int64>.None, jsonArray.tryIntField("key"))
        @Assert(Option<Bool>.None, jsonArray.tryBoolField("key"))

        let jsonString = JsonValue.fromStr(##""hello""##)
        @Assert(Option<String>.None, jsonString.tryStringField("key"))
        @Assert(Option<Int64>.None, jsonString.tryIntField("key"))
        @Assert(Option<Bool>.None, jsonString.tryBoolField("key"))
    }

    @TestCase
    public func testTryNonExistentFields(): Unit {
        let json = JsonValue.fromStr(##"{"name":"John"}"##)
        @Assert(Option<String>.None, json.tryStringField("missing"))
        @Assert(Option<Int64>.None, json.tryIntField("missing"))
        @Assert(Option<Bool>.None, json.tryBoolField("missing"))
    }

    @TestCase
    public func testOptionNoneCases(): Unit {
        let none = Option<JsonValue>.None
        @Assert(Option<String>.None, none.tryAsString())
        @Assert(Option<Int64>.None, none.tryAsInt())
        @Assert(Option<Bool>.None, none.tryAsBool())
    }

    @TestCase
    public func testTryObjectFieldsEdgeCases(): Unit {
        // Empty object
        let emptyJson = JsonValue.fromStr("{}")
        let fieldsFound = Box(0)
        emptyJson.tryObjectFields {fieldName: String, _ => fieldsFound.value += 1}
        @Assert(0, fieldsFound.value)

        // Non-object
        let arrayJson = JsonValue.fromStr("[1,2,3]")
        let fieldsFound2 = Box(0)
        arrayJson.tryObjectFields {fieldName: String, _ => fieldsFound2.value += 1}
        @Assert(0, fieldsFound2.value) // Should not be called

        let stringJson = JsonValue.fromStr(##""test""##)
        let fieldsFound3 = Box(0)
        stringJson.tryObjectFields {fieldName: String, _ => fieldsFound3.value += 1}
        @Assert(0, fieldsFound3.value) // Should not be called
    }

    @TestCase
    public func testTypeConversionEdgeCases(): Unit {
        let json = JsonValue.fromStr(##"{"pi": 3.14, "nullValue": null}"##)

        // Float cannot be converted to int
        @Assert(Option<Int64>.None, json.tryIntField("pi"))

        // Null cannot be converted to any specific type
        @Assert(Option<String>.None, json.tryStringField("nullValue"))
        @Assert(Option<Int64>.None, json.tryIntField("nullValue"))
        @Assert(Option<Bool>.None, json.tryBoolField("nullValue"))
    }

    @TestCase
    public func testTryAsFloat(): Unit {
        let json = JsonValue.fromStr(##"{"pi": 3.14, "integer": 42}"##)
        
        // Test float field - get the pi field specifically
        if (let Some(pi) <- json.asObject().get("pi")?.tryAsFloat()) {
            @Assert(pi, 3.14)
        } else {
            @Fail("Expected float value")
        }
        
        // Test integer field (should not be convertible to float via tryAsFloat)
        @Assert(Option<Float64>.None, json.asObject().get("integer")?.tryAsFloat())
        
        // Test non-numeric field
        let jsonString = JsonValue.fromStr(##"{"text": "hello"}"##)
        @Assert(Option<Float64>.None, jsonString.asObject().get("text")?.tryAsFloat())
    }

    @TestCase
    public func testIsJsNumber(): Unit {
        let jsonInt = JsonValue.fromStr("42")
        @Assert(true, jsonInt.isJsNumber())
        
        let jsonFloat = JsonValue.fromStr("3.14")
        @Assert(true, jsonFloat.isJsNumber())
        
        let jsonString = JsonValue.fromStr(##""42""##)
        @Assert(false, jsonString.isJsNumber())
        
        let jsonBool = JsonValue.fromStr("true")
        @Assert(false, jsonBool.isJsNumber())
        
        let jsonNull = JsonValue.fromStr("null")
        @Assert(false, jsonNull.isJsNumber())
        
        let jsonObject = JsonValue.fromStr(##"{"num": 42}"##)
        @Assert(false, jsonObject.isJsNumber())
        
        let jsonArray = JsonValue.fromStr("[1, 2, 3]")
        @Assert(false, jsonArray.isJsNumber())
    }
}
