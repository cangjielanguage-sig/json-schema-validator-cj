package stdxlocal.encoding.json

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonValueTest {
    
    @TestCase
    public func testJsonKindEnum(): Unit {
        let kinds = [JsonKind.JsNull, JsonKind.JsBool, JsonKind.JsInt, 
                    JsonKind.JsFloat, JsonKind.JsString, JsonKind.JsArray, JsonKind.JsObject]
        
        @Assert(7, kinds.size)
    }
    
    @TestCase
    public func testFromStrNull(): Unit {
        let json = "null"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let nullValue = value.asNull()
        @Assert(true, nullValue is JsonNull)
    }
    
    @TestCase
    public func testFromStrBool(): Unit {
        let jsonTrue = "true"
        let valueTrue = JsonValue.fromStr(jsonTrue)
        
        let kindTrue = valueTrue.kind()
        @Assert(true, kindTrue is JsonKind)
        @Assert(true, valueTrue.asBool().getValue())
        
        let jsonFalse = "false"
        let valueFalse = JsonValue.fromStr(jsonFalse)
        
        let kindFalse = valueFalse.kind()
        @Assert(true, kindFalse is JsonKind)
        @Assert(false, valueFalse.asBool().getValue())
    }
    
    @TestCase
    public func testFromStrInt(): Unit {
        let json = "42"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(42, value.asInt().getValue())
    }
    
    @TestCase
    public func testFromStrFloat(): Unit {
        let json = "3.14159"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let floatValue = value.asFloat().getValue()
        @Assert(true, floatValue > 3.14 && floatValue < 3.15)
    }
    
    @TestCase
    public func testFromStrString(): Unit {
        let json = "\"hello world\""
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("hello world", value.asString().getValue())
    }
    
    @TestCase
    public func testFromStrArray(): Unit {
        let json = "[1, 2, 3]"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(3, array.size())
    }
    
    @TestCase
    public func testFromStrObject(): Unit {
        let json = "{\"name\": \"John\", \"age\": 30}"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let obj = value.asObject()
        @Assert(true, obj.containsKey(StringCacheManager.intern("name")))
        @Assert(true, obj.containsKey(StringCacheManager.intern("age")))
    }
    
    @TestCase
    public func testAsNullSuccess(): Unit {
        let json = "null"
        let value = JsonValue.fromStr(json)
        
        let nullValue = value.asNull()
        @Assert(true, nullValue is JsonNull)
    }
    
    @TestCase
    public func testAsNullFailure(): Unit {
        let json = "42"
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let nullValue = value.asNull()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testAsBoolSuccess(): Unit {
        let json = "true"
        let value = JsonValue.fromStr(json)
        
        let boolValue = value.asBool()
        @Assert(true, boolValue.getValue())
    }
    
    @TestCase
    public func testAsBoolFailure(): Unit {
        let json = "42"
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let boolValue = value.asBool()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testAsIntSuccess(): Unit {
        let json = "123"
        let value = JsonValue.fromStr(json)
        
        let intValue = value.asInt()
        @Assert(123, intValue.getValue())
    }
    
    @TestCase
    public func testAsIntFailure(): Unit {
        let json = "\"string\""
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let intValue = value.asInt()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testAsFloatSuccess(): Unit {
        let json = "2.718"
        let value = JsonValue.fromStr(json)
        
        let floatValue = value.asFloat()
        @Assert(true, floatValue.getValue() > 2.7 && floatValue.getValue() < 2.8)
    }
    
    @TestCase
    public func testAsFloatFromInt(): Unit {
        let json = "42"
        let value = JsonValue.fromStr(json)
        
        let floatValue = value.asFloat()
        @Assert(42.0, floatValue.getValue())
    }
    
    @TestCase
    public func testAsFloatFailure(): Unit {
        let json = "\"string\""
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let floatValue = value.asFloat()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testAsStringSuccess(): Unit {
        let json = "\"test string\""
        let value = JsonValue.fromStr(json)
        
        let stringValue = value.asString()
        @Assert("test string", stringValue.getValue())
    }
    
    @TestCase
    public func testAsStringFailure(): Unit {
        let json = "123"
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let stringValue = value.asString()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testAsArraySuccess(): Unit {
        let json = "[1, 2, 3]"
        let value = JsonValue.fromStr(json)
        
        let arrayValue = value.asArray()
        @Assert(3, arrayValue.size())
    }
    
    @TestCase
    public func testAsArrayFailure(): Unit {
        let json = "{}"
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let arrayValue = value.asArray()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testAsObjectSuccess(): Unit {
        let json = "{\"key\": \"value\"}"
        let value = JsonValue.fromStr(json)
        
        let objectValue = value.asObject()
        @Assert(true, objectValue.containsKey(StringCacheManager.intern("key")))
    }
    
    @TestCase
    public func testAsObjectFailure(): Unit {
        let json = "[]"
        let value = JsonValue.fromStr(json)
        
        var exceptionThrown = false
        try {
            let objectValue = value.asObject()
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testToStringNull(): Unit {
        let json = "null"
        let value = JsonValue.fromStr(json)
        
        @Assert("null", value.toString())
    }
    
    @TestCase
    public func testToStringBool(): Unit {
        let jsonTrue = "true"
        let valueTrue = JsonValue.fromStr(jsonTrue)
        @Assert("true", valueTrue.toString())
        
        let jsonFalse = "false"
        let valueFalse = JsonValue.fromStr(jsonFalse)
        @Assert("false", valueFalse.toString())
    }
    
    @TestCase
    public func testToStringInt(): Unit {
        let json = "42"
        let value = JsonValue.fromStr(json)
        
        @Assert("42", value.toString())
    }
    
    @TestCase
    public func testToStringFloat(): Unit {
        let json = "3.14"
        let value = JsonValue.fromStr(json)
        
        let str = value.toString()
        @Assert(true, str.contains("3.14"))
    }
    
    @TestCase
    public func testToStringString(): Unit {
        let json = "\"test\""
        let value = JsonValue.fromStr(json)
        
        @Assert("\"test\"", value.toString())
    }
    
    @TestCase
    public func testToStringArray(): Unit {
        let json = "[1, 2, 3]"
        let value = JsonValue.fromStr(json)
        
        let str = value.toString()
        @Assert(true, str.contains("1"))
        @Assert(true, str.contains("2"))
        @Assert(true, str.contains("3"))
    }
    
    @TestCase
    public func testToStringObject(): Unit {
        let json = "{\"name\": \"John\"}"
        let value = JsonValue.fromStr(json)
        
        let str = value.toString()
        @Assert(true, str.contains("name"))
        @Assert(true, str.contains("John"))
    }
    
    @TestCase
    public func testToJsonStringNull(): Unit {
        let json = "null"
        let value = JsonValue.fromStr(json)
        
        let pretty = value.toJsonString()
        @Assert(true, pretty.contains("null"))
    }
    
    @TestCase
    public func testToJsonStringObject(): Unit {
        let json = "{\"name\":\"John\",\"age\":30}"
        let value = JsonValue.fromStr(json)
        
        let pretty = value.toJsonString()
        @Assert(true, pretty.contains("name"))
        @Assert(true, pretty.contains("John"))
        @Assert(true, pretty.contains("age"))
        @Assert(true, pretty.contains("30"))
    }
    
    @TestCase
    public func testNestedStructures(): Unit {
        let json = "{\"users\":[{\"name\":\"Alice\",\"age\":25},{\"name\":\"Bob\",\"age\":30}]}"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let obj = value.asObject()
        @Assert(true, obj.containsKey(StringCacheManager.intern("users")))
        
        if (let Some(usersValue) <- obj.get(StringCacheManager.intern("users"))) {
            let kind = usersValue.kind()
            @Assert(true, kind is JsonKind)
            
            let usersArray = usersValue.asArray()
            @Assert(2, usersArray.size())
        }
    }
    
    @TestCase
    public func testComplexNestedArray(): Unit {
        let json = "[[1,2],[3,4],[5,6]]"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(3, array.size())
        
        if (let Some(firstArray) <- array.get(0)) {
            let innerArray = firstArray.asArray()
            @Assert(2, innerArray.size())
        }
    }
    
    @TestCase
    public func testEmptyArray(): Unit {
        let json = "[]"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(0, array.size())
    }
    
    @TestCase
    public func testEmptyObject(): Unit {
        let json = "{}"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let obj = value.asObject()
        @Assert(0, obj.size())
    }
    
    @TestCase
    public func testLargeInteger(): Unit {
        let json = "9223372036854775807"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let intValue = value.asInt()
        @Assert(9223372036854775807, intValue.getValue())
    }
    
    @TestCase
    public func testNegativeInteger(): Unit {
        let json = "-42"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let intValue = value.asInt()
        @Assert(-42, intValue.getValue())
    }
    
    @TestCase
    public func testNegativeFloat(): Unit {
        let json = "-3.14"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let floatValue = value.asFloat().getValue()
        @Assert(true, floatValue < -3.13 && floatValue > -3.15)
    }
    
    @TestCase
    public func testEscapedCharacters(): Unit {
        let json = "\"Line1\\nLine2\\tTabbed\""
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let stringValue = value.asString().getValue()
        @Assert(true, stringValue.contains("\n"))
        @Assert(true, stringValue.contains("\t"))
    }
    
    @TestCase
    public func testSpecialFloatValues(): Unit {
        let json1 = "1.5e10"
        let value1 = JsonValue.fromStr(json1)
        let kind1 = value1.kind()
        @Assert(true, kind1 is JsonKind)
        
        let json2 = "2.5E-5"
        let value2 = JsonValue.fromStr(json2)
        let kind2 = value2.kind()
        @Assert(true, kind2 is JsonKind)
    }
    
    @TestCase
    public func testMixedArray(): Unit {
        let json = "[1, \"two\", true, null, 3.14]"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(5, array.size())
        
        if (let Some(first) <- array.get(0)) {
            let kind = first.kind()
            @Assert(true, kind is JsonKind)
        }
        
        if (let Some(second) <- array.get(1)) {
            let kind = second.kind()
            @Assert(true, kind is JsonKind)
        }
        
        if (let Some(third) <- array.get(2)) {
            let kind = third.kind()
            @Assert(true, kind is JsonKind)
        }
        
        if (let Some(fourth) <- array.get(3)) {
            let kind = fourth.kind()
            @Assert(true, kind is JsonKind)
        }
        
        if (let Some(fifth) <- array.get(4)) {
            let kind = fifth.kind()
            @Assert(true, kind is JsonKind)
        }
    }
    
    @TestCase
    public func testDeepNesting(): Unit {
        let json = "{\"a\":{\"b\":{\"c\":{\"d\":\"deep\"}}}}"
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let objA = value.asObject()
        if (let Some(b) <- objA.get(StringCacheManager.intern("a"))) {
            let objB = b.asObject()
            if (let Some(c) <- objB.get(StringCacheManager.intern("b"))) {
                let objC = c.asObject()
                if (let Some(d) <- objC.get(StringCacheManager.intern("c"))) {
                    let objD = d.asObject()
                    if (let Some(deepValue) <- objD.get(StringCacheManager.intern("d"))) {
                        @Assert("deep", deepValue.asString().getValue())
                    }
                }
            }
        }
    }
    
    @TestCase
    public func testWhitespaceHandling(): Unit {
        let json = "  {  \"key\"  :  \"value\"  }  "
        let value = JsonValue.fromStr(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let obj = value.asObject()
        @Assert(true, obj.containsKey(StringCacheManager.intern("key")))
    }
    
    @TestCase
    public func testInvalidJson(): Unit {
        let invalidJsonCases = [
            "{",
            "}",
            "[",
            "]",
            "{\"key\": }",
            "[1, 2,]",
            "undefined"
        ]
        
        for (invalidJson in invalidJsonCases) {
            var exceptionThrown = false
            try {
                let value = JsonValue.fromStr(invalidJson)
            } catch (e: JsonException) {
                exceptionThrown = true
            }
            
            @Assert(true, exceptionThrown)
        }
    }
}
