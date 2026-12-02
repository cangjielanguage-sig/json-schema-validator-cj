package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonNull
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
class JsonExtensionsTest {
    private let fromStr = {str: String => JsonValue.fromStr(str)}

    @TestCase
    public func testTryAsString(): Unit {
        let json = fromStr(##"{"name":"John"}"##)
        @Assert("John", json.asObject().get(StringCacheManager.intern("name")).tryAsString())

        let json2 = fromStr(##"{"name":123}"##)
        @Assert(Option<String>.None, json2.asObject().get(StringCacheManager.intern("name")).tryAsString())
    }

    @TestCase
    public func testTryStringField(): Unit {
        let json = fromStr(##"{"name":"John"}"##)
        @Assert("John", json.tryStringField("name"))
    }

    @TestCase
    public func tryAsInt(): Unit {
        let json = fromStr(##"{"age": 30}"##)
        @Assert(30, json.asObject().get(StringCacheManager.intern("age")).tryAsInt())
    }

    @TestCase
    public func testTryIntField(): Unit {
        let json = fromStr(##"{"age": 30}"##)
        @Assert(30, json.tryIntField("age"))
    }

    @TestCase
    public func tryAsBool(): Unit {
        let json = fromStr(##"{"isStudent": false}"##)
        @Assert(false, json.asObject().get(StringCacheManager.intern("isStudent")).tryAsBool())
    }

    @TestCase
    public func testTryBoolField(): Unit {
        let json = fromStr(##"{"isStudent": false}"##)
        @Assert(false, json.tryBoolField("isStudent"))
    }

    @TestCase
    public func testTryObjectFields(): Unit {
        let json = fromStr(##"{"name":"John", "age": 30, "isStudent": false}"##)
        json.tryObjectFields {
            fieldName: FCMPString, value: JsonValue => match (fieldName.value) {
                case "name" => @Assert("John", value.tryAsString())
                case "age" => @Assert(30, value.tryAsInt())
                case "isStudent" => @Assert(false, value.tryAsBool())
                case _ => ()
            }
        }
    }

    @TestCase
    public func testIsJsTypes(): Unit {
        let jsonNull = fromStr("null")
        @Assert(true, jsonNull.isJsNull())
        @Assert(false, jsonNull.isJsString())
        @Assert(false, jsonNull.isJsObject())

        let jsonObject = fromStr(##"{"key":"value"}"##)
        @Assert(true, jsonObject.isJsObject())
        @Assert(false, jsonObject.isJsArray())
        @Assert(false, jsonObject.isJsNull())

        let jsonArray = fromStr("[1,2,3]")
        @Assert(true, jsonArray.isJsArray())
        @Assert(false, jsonArray.isJsObject())
        @Assert(false, jsonArray.isJsString())

        let jsonString = fromStr(##""hello""##)
        @Assert(true, jsonString.isJsString())
        @Assert(false, jsonString.isJsInt())
        @Assert(false, jsonString.isJsBool())

        let jsonInt = fromStr("42")
        @Assert(true, jsonInt.isJsInt())
        @Assert(false, jsonInt.isJsFloat())
        @Assert(false, jsonInt.isJsString())

        let jsonFloat = fromStr("3.14")
        @Assert(true, jsonFloat.isJsFloat())
        @Assert(false, jsonFloat.isJsInt())
        @Assert(false, jsonFloat.isJsBool())

        let jsonBool = fromStr("true")
        @Assert(true, jsonBool.isJsBool())
        @Assert(false, jsonBool.isJsString())
        @Assert(false, jsonBool.isJsInt())
    }

    @TestCase
    public func testTryFieldsOnNonObjects(): Unit {
        let jsonArray = fromStr("[1,2,3]")
        @Assert(Option<String>.None, jsonArray.tryStringField("key"))
        @Assert(Option<Int64>.None, jsonArray.tryIntField("key"))
        @Assert(Option<Bool>.None, jsonArray.tryBoolField("key"))

        let jsonString = fromStr(##""hello""##)
        @Assert(Option<String>.None, jsonString.tryStringField("key"))
        @Assert(Option<Int64>.None, jsonString.tryIntField("key"))
        @Assert(Option<Bool>.None, jsonString.tryBoolField("key"))
    }

    @TestCase
    public func testTryNonExistentFields(): Unit {
        let json = fromStr(##"{"name":"John"}"##)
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
        let emptyJson = fromStr("{}")
        let fieldsFound = Box(0)
        emptyJson.tryObjectFields {_: FCMPString, _ => fieldsFound.value += 1}
        @Assert(0, fieldsFound.value)

        // Non-object
        let arrayJson = fromStr("[1,2,3]")
        let fieldsFound2 = Box(0)
        arrayJson.tryObjectFields {_: FCMPString, _ => fieldsFound2.value += 1}
        @Assert(0, fieldsFound2.value) // Should not be called

        let stringJson = fromStr(##""test""##)
        let fieldsFound3 = Box(0)
        stringJson.tryObjectFields {_: FCMPString, _ => fieldsFound3.value += 1}
        @Assert(0, fieldsFound3.value) // Should not be called
    }

    @TestCase
    public func testTypeConversionEdgeCases(): Unit {
        let json = fromStr(##"{"pi": 3.14, "nullValue": null}"##)

        // Float cannot be converted to int
        @Assert(Option<Int64>.None, json.tryIntField("pi"))

        // Null cannot be converted to any specific type
        @Assert(Option<String>.None, json.tryStringField("nullValue"))
        @Assert(Option<Int64>.None, json.tryIntField("nullValue"))
        @Assert(Option<Bool>.None, json.tryBoolField("nullValue"))
    }

    @TestCase
    public func testTryAsFloat(): Unit {
        let json = fromStr(##"{"pi": 3.14, "integer": 42}"##)

        // Test float field - get the pi field specifically
        if (let Some(pi) <- json.asObject().get(StringCacheManager.intern("pi"))?.tryAsFloat()) {
            @Assert(pi, 3.14)
        } else {
            @Fail("Expected float value")
        }

        // Test integer field (should not be convertible to float via tryAsFloat)
        @Assert(Option<Float64>.None, json.asObject().get(StringCacheManager.intern("integer"))?.tryAsFloat())

        // Test non-numeric field
        let jsonString = fromStr(##"{"text": "hello"}"##)
        @Assert(Option<Float64>.None, jsonString.asObject().get(StringCacheManager.intern("text"))?.tryAsFloat())
    }

    @TestCase
    public func testIsJsNumber(): Unit {
        let jsonInt = fromStr("42")
        @Assert(true, jsonInt.isJsNumber())

        let jsonFloat = fromStr("3.14")
        @Assert(true, jsonFloat.isJsNumber())

        let jsonString = fromStr(##""42""##)
        @Assert(false, jsonString.isJsNumber())

        let jsonBool = fromStr("true")
        @Assert(false, jsonBool.isJsNumber())

        let jsonNull = fromStr("null")
        @Assert(false, jsonNull.isJsNumber())

        let jsonObject = fromStr(##"{"num": 42}"##)
        @Assert(false, jsonObject.isJsNumber())

        let jsonArray = fromStr("[1, 2, 3]")
        @Assert(false, jsonArray.isJsNumber())
    }

    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func testJsonArraySet(): Unit {
        let getOrThrow = {array: JsonArray, index: Int64 => array.get(index).getOrThrow()}

        // Test setting element at index 0
        let originalArray = fromStr("[1, 2, 3]").asArray()
        let modifiedArray = originalArray.set(0, fromStr(##""hello""##))

        @Assert(3, modifiedArray.size())
        @Assert(fromStr(##""hello""##).toString(), getOrThrow(modifiedArray, 0).toString())
        @Assert(fromStr("2").toString(), getOrThrow(modifiedArray, 1).toString())
        @Assert(fromStr("3").toString(), getOrThrow(modifiedArray, 2).toString())

        // Test setting element at middle index
        let modifiedArray2 = originalArray.set(1, fromStr("42"))

        @Assert(3, modifiedArray2.size())
        @Assert(fromStr("1").toString(), getOrThrow(modifiedArray2, 0).toString())
        @Assert(fromStr("42").toString(), getOrThrow(modifiedArray2, 1).toString())
        @Assert(fromStr("3").toString(), getOrThrow(modifiedArray2, 2).toString())

        // Test setting element at last index
        let modifiedArray3 = originalArray.set(2, fromStr("true"))

        @Assert(3, modifiedArray3.size())
        @Assert(fromStr("1").toString(), getOrThrow(modifiedArray3, 0).toString())
        @Assert(fromStr("2").toString(), getOrThrow(modifiedArray3, 1).toString())
        @Assert(fromStr("true").toString(), getOrThrow(modifiedArray3, 2).toString())

        // Test setting element with null value
        let arrayWithNull = fromStr("[1, null, 3]").asArray()
        let modifiedWithNull = arrayWithNull.set(1, fromStr(##""replaced""##))

        @Assert(3, modifiedWithNull.size())
        @Assert(fromStr("1").toString(), getOrThrow(modifiedWithNull, 0).toString())
        @Assert(fromStr(##""replaced""##).toString(), getOrThrow(modifiedWithNull, 1).toString())
        @Assert(fromStr("3").toString(), getOrThrow(modifiedWithNull, 2).toString())

        // Test that original array is not modified
        @Assert(3, originalArray.size())
        @Assert(fromStr("1").toString(), getOrThrow(originalArray, 0).toString())
        @Assert(fromStr("2").toString(), getOrThrow(originalArray, 1).toString())
        @Assert(fromStr("3").toString(), getOrThrow(originalArray, 2).toString())

        let assertThrows = {run: () -> Unit => @AssertThrows[IndexOutOfBoundsException]({ run() })}
        assertThrows({=> JsonArray().set(0, fromStr(##""test""##))})
        assertThrows({=> JsonArray().set(-1, fromStr(##""test""##))})
        assertThrows({=> JsonArray().set(1, fromStr(##""test""##))})
        assertThrows({=> originalArray.set(-1, fromStr(##""test""##))})
        assertThrows({=> originalArray.set(10, fromStr(##""test""##))})
    }
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public func testTryAsNull(): Unit {
        let someNull = Option<JsonValue>.Some(fromStr("null"))
        let res1 = someNull.tryAsNull()
        @Assert(true, res1.isSome())

        let someNonNull = Option<JsonValue>.Some(fromStr("1"))
        let res2 = someNonNull.tryAsNull()
        @Assert(true, res2.isNone())

        let none = Option<JsonValue>.None
        let res3 = none.tryAsNull()
        @Assert(true, res3.isNone())
    }

    @TestCase
    public func testTryNestedValueByPropertyOrIndex(): Unit {
        let arr = fromStr("[\"x\",\"y\",\"z\"]")
        let v1 = arr.tryNestedValueByPropertyOrIndex("1")
        @Assert(fromStr(##""y""##).toString(), v1.getOrThrow().toString())

        let obj = fromStr(##"{"1":"a","b":"c"}"##)
        let v2 = obj.tryNestedValueByPropertyOrIndex("1")
        @Assert(fromStr(##""a""##).toString(), v2.getOrThrow().toString())

        let v3 = obj.tryNestedValueByPropertyOrIndex("missing")
        @Assert(true, v3.isNone())
    }

    @TestCase
    public func testJsonValueEqualityOperator(): Unit {
        @Assert(true, fromStr(##""abc""##) == fromStr(##""abc""##))
        @Assert(false, fromStr(##""abc""##) == fromStr(##""def""##))

        @Assert(true, fromStr("42") == fromStr("42"))
        @Assert(false, fromStr("42") == fromStr("43"))

        @Assert(true, fromStr("3.14") == fromStr("3.14"))
        @Assert(false, fromStr("3.14") == fromStr("2.71"))

        @Assert(true, fromStr("true") == fromStr("true"))
        @Assert(false, fromStr("true") == fromStr("false"))

        @Assert(true, fromStr("null") == fromStr("null"))

        @Assert(true, fromStr("[1,2]") == fromStr("[1,2]"))
        @Assert(false, fromStr("[1,2]") == fromStr("[2,1]"))

        @Assert(true, fromStr(##"{"a":1,"b":2}"##) == fromStr(##"{"b":2,"a":1}"##))
        @Assert(false, fromStr(##"{"a":1,"b":2}"##) == fromStr(##"{"a":2,"b":2}"##))
        @Assert(false, fromStr(##"{"a":1,"b":2}"##) == fromStr(##"{"a":1}"##))

        @Assert(false, fromStr("42") == fromStr("3.14"))
        @Assert(false, fromStr(##""42""##) == fromStr("42"))
        @Assert(false, fromStr("true") == fromStr("1"))
    }

    @TestCase
    public func testTryNestedField(): Unit {
        let obj = fromStr(##"{"a": 1, "b": {"c": 2}}"##)
        let aVal = obj.tryNestedField("a")
        @Assert("1", aVal.getOrThrow().toString())

        let missing = obj.tryNestedField("x")
        @Assert(true, missing.isNone())

        let arr = fromStr("[1,2,3]")
        let arrTry = arr.tryNestedField("0")
        @Assert(true, arrTry.isNone())
    }

    @TestCase
    public func testTryCastNumericAsIntField(): Unit {
        let objInts = fromStr(##"{"i": 42}"##)
        @Assert(42, objInts.tryCastNumericAsIntField("i"))

        let objFloat = fromStr(##"{"f": 3.14}"##)
        @Assert(3, objFloat.tryCastNumericAsIntField("f"))

        let objNonNum = fromStr(##"{"s": "x"}"##)
        @Assert(true, objNonNum.tryCastNumericAsIntField("s").isNone())

        let objMissing = fromStr(##"{"i": 1}"##)
        @Assert(true, objMissing.tryCastNumericAsIntField("z").isNone())

        let nonObject = fromStr("[1,2]")
        @Assert(true, nonObject.tryCastNumericAsIntField("0").isNone())
    }
}
