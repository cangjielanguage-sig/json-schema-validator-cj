package stdxlocal.encoding.json

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class NativeTest {
    
    @TestCase
    public func testParseStringNull(): Unit {
        let json = "null"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testParseStringBool(): Unit {
        let jsonTrue = "true"
        let valueTrue = parseString(jsonTrue)
        let kindTrue = valueTrue.kind()
        @Assert(true, kindTrue is JsonKind)
        @Assert(true, valueTrue.asBool().getValue())
        
        let jsonFalse = "false"
        let valueFalse = parseString(jsonFalse)
        let kindFalse = valueFalse.kind()
        @Assert(true, kindFalse is JsonKind)
        @Assert(false, valueFalse.asBool().getValue())
    }
    
    @TestCase
    public func testParseStringInt(): Unit {
        let json = "42"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(42, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringFloat(): Unit {
        let json = "3.14159"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let floatValue = value.asFloat().getValue()
        @Assert(true, floatValue > 3.14 && floatValue < 3.15)
    }
    
    @TestCase
    public func testParseStringString(): Unit {
        let json = "\"hello world\""
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("hello world", value.asString().getValue())
    }
    
    @TestCase
    public func testParseStringArray(): Unit {
        let json = "[1, 2, 3]"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(3, array.size())
    }
    
    @TestCase
    public func testParseStringObject(): Unit {
        let json = "{\"name\": \"John\", \"age\": 30}"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let obj = value.asObject()
        @Assert(true, obj.containsKey(StringCacheManager.intern("name")))
        @Assert(true, obj.containsKey(StringCacheManager.intern("age")))
    }
    
    @TestCase
    public func testParseStringEmptyArray(): Unit {
        let json = "[]"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(0, value.asArray().size())
    }
    
    @TestCase
    public func testParseStringEmptyObject(): Unit {
        let json = "{}"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(0, value.asObject().size())
    }
    
    @TestCase
    public func testParseStringNested(): Unit {
        let json = "{\"outer\":{\"inner\":\"value\"}}"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let outer = value.asObject()
        if (let Some(innerValue) <- outer.get(StringCacheManager.intern("outer"))) {
            let inner = innerValue.asObject()
            if (let Some(v) <- inner.get(StringCacheManager.intern("inner"))) {
                @Assert("value", v.asString().getValue())
            }
        }
    }
    
    @TestCase
    public func testParseStringComplexArray(): Unit {
        let json = "[[1,2],[3,4]]"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(2, array.size())
        
        if (let Some(first) <- array.get(0)) {
            let innerArray = first.asArray()
            @Assert(2, innerArray.size())
        }
    }
    
    @TestCase
    public func testParseStringMixedArray(): Unit {
        let json = "[1,\"two\",true,null,3.14]"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let array = value.asArray()
        @Assert(5, array.size())
        
        if (let Some(first) <- array.get(0)) {
            let k = first.kind()
            @Assert(true, k is JsonKind)
        }
        
        if (let Some(second) <- array.get(1)) {
            let k = second.kind()
            @Assert(true, k is JsonKind)
        }
        
        if (let Some(third) <- array.get(2)) {
            let k = third.kind()
            @Assert(true, k is JsonKind)
        }
        
        if (let Some(fourth) <- array.get(3)) {
            let k = fourth.kind()
            @Assert(true, k is JsonKind)
        }
        
        if (let Some(fifth) <- array.get(4)) {
            let k = fifth.kind()
            @Assert(true, k is JsonKind)
        }
    }
    
    @TestCase
    public func testParseStringLargeInteger(): Unit {
        let json = "9223372036854775807"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let intValue = value.asInt()
        @Assert(9223372036854775807, intValue.getValue())
    }
    
    @TestCase
    public func testParseStringNegativeInteger(): Unit {
        let json = "-42"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let intValue = value.asInt()
        @Assert(-42, intValue.getValue())
    }
    
    @TestCase
    public func testParseStringNegativeFloat(): Unit {
        let json = "-3.14"
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let floatValue = value.asFloat().getValue()
        @Assert(true, floatValue < -3.13 && floatValue > -3.15)
    }
    
    @TestCase
    public func testParseStringEscapedCharacters(): Unit {
        let json = "\"Line1\\nLine2\\tTabbed\""
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let stringValue = value.asString().getValue()
        @Assert(true, stringValue.contains("\n"))
        @Assert(true, stringValue.contains("\t"))
    }
    
    @TestCase
    public func testParseStringScientificNotation(): Unit {
        let json1 = "1.5e10"
        let value1 = parseString(json1)
        let kind1 = value1.kind()
        @Assert(true, kind1 is JsonKind)
        
        let json2 = "2.5E-5"
        let value2 = parseString(json2)
        let kind2 = value2.kind()
        @Assert(true, kind2 is JsonKind)
    }
    
    @TestCase
    public func testParseStringWhitespace(): Unit {
        let json = "  {  \"key\"  :  \"value\"  }  "
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let obj = value.asObject()
        @Assert(true, obj.containsKey(StringCacheManager.intern("key")))
    }
    
    @TestCase
    public func testParseStringInvalidJson(): Unit {
        let invalidCases = [
            "{",
            "}",
            "[",
            "]",
            "{\"key\": }",
            "[1, 2,]",
            "undefined",
            "nil"
        ]
        
        for (invalidJson in invalidCases) {
            var exceptionThrown = false
            try {
                let value = parseString(invalidJson)
            } catch (e: JsonException) {
                exceptionThrown = true
            }
            
            @Assert(true, exceptionThrown)
        }
    }
    
    @TestCase
    public func testParseStringMultipleTimes(): Unit {
        let json = "{\"test\": \"value\"}"
        
        for (i in 0..10) {
            let value = parseString(json)
            let kind = value.kind()
            @Assert(true, kind is JsonKind)
            
            let obj = value.asObject()
            @Assert(true, obj.containsKey(StringCacheManager.intern("test")))
        }
    }
    
    @TestCase
    public func testParseStringDeepNesting(): Unit {
        let json = "{\"a\":{\"b\":{\"c\":{\"d\":\"deep\"}}}}"
        let value = parseString(json)
        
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
    public func testParseStringEmptyString(): Unit {
        let json = "\"\""
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("", value.asString().getValue())
    }
    
    @TestCase
    public func testParseStringSpecialCharacters(): Unit {
        let json = "\"Special: \\\"\\\\\\/\\b\\f\\n\\r\\t\""
        let value = parseString(json)
        
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        
        let stringValue = value.asString().getValue()
        @Assert(true, stringValue.contains("Special"))
    }
    
    @TestCase
    public func testParseStringInvalidNullLiteral(): Unit {
        let invalidNulls = ["nul", "nulx", "nulll", "nUll", "NulL"]
        for (invalid in invalidNulls) {
            var exceptionThrown = false
            try {
                let _ = parseString(invalid)
            } catch (e: JsonException) {
                exceptionThrown = true
            }
            @Assert(true, exceptionThrown)
        }
    }
    
    @TestCase
    public func testParseStringInvalidTrueLiteral(): Unit {
        let invalidTrues = ["tru", "trux", "truee", "tRue", "TrUe"]
        for (invalid in invalidTrues) {
            var exceptionThrown = false
            try {
                let _ = parseString(invalid)
            } catch (e: JsonException) {
                exceptionThrown = true
            }
            @Assert(true, exceptionThrown)
        }
    }
    
    @TestCase
    public func testParseStringInvalidFalseLiteral(): Unit {
        let invalidFalses = ["fals", "falsx", "falsee", "fAlse", "FaLsE"]
        for (invalid in invalidFalses) {
            var exceptionThrown = false
            try {
                let _ = parseString(invalid)
            } catch (e: JsonException) {
                exceptionThrown = true
            }
            @Assert(true, exceptionThrown)
        }
    }
    
    @TestCase
    public func testParseStringMissingCommaInArray(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("[1 2]")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringMissingCommaInObject(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("{\"a\":1 \"b\":2}")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringMissingColonInObject(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("{\"a\" 1}")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringTrailingCommaInArray(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("[1, 2, 3,]")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringTrailingCommaInObject(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("{\"a\": 1,}")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringBinaryNumber(): Unit {
        let json = "0b1010"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(10, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringOctalNumber(): Unit {
        let json = "0o777"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(511, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringHexNumber(): Unit {
        let json = "0xFF"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(255, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringHexLowercase(): Unit {
        let json = "0xabcd"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(43981, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringZero(): Unit {
        let json = "0"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(0, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringUnicodeEscape(): Unit {
        let json = "\"\\u0041\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        let strValue = value.asString().getValue()
        @Assert("A", strValue)
    }
    
    @TestCase
    public func testParseStringUnicodeEscapeLowercase(): Unit {
        let json = "\"\\u0061\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("a", value.asString().getValue())
    }
    
    @TestCase
    public func testParseStringUnicodeEscapeSymbol(): Unit {
        let json = "\"\\u003D\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("=", value.asString().getValue())
    }
    
    @TestCase
    public func testParseStringMultilineError(): Unit {
        let json = "{\n  \"key\": invalid\n}"
        var exceptionThrown = false
        try {
            let _ = parseString(json)
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringExtraData(): Unit {
        let json = "42 extra"
        var exceptionThrown = false
        try {
            let _ = parseString(json)
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringBackslash(): Unit {
        let json = "\"path\\\\to\\\\file\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        let strValue = value.asString().getValue()
        @Assert(true, strValue.contains("\\"))
    }
    
    @TestCase
    public func testParseStringForwardSlash(): Unit {
        let json = "\"path/to/file\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("path/to/file", value.asString().getValue())
    }
    
    @TestCase
    public func testParseStringEscapedForwardSlash(): Unit {
        let json = "\"path\\/to\\/file\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert("path/to/file", value.asString().getValue())
    }
    
    @TestCase
    public func testParseStringFormFeed(): Unit {
        let json = "\"test\\ftext\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        let strValue = value.asString().getValue()
        @Assert(true, strValue.contains("\f"))
    }
    
    @TestCase
    public func testParseStringBackspace(): Unit {
        let json = "\"test\\btext\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        let strValue = value.asString().getValue()
        @Assert(true, strValue.contains("\b"))
    }
    
    @TestCase
    public func testParseStringCarriageReturn(): Unit {
        let json = "\"test\\rtext\""
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        let strValue = value.asString().getValue()
        @Assert(true, strValue.contains("\r"))
    }
    
    @TestCase
    public func testParseStringExponentPositive(): Unit {
        let json = "1e+5"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testParseStringExponentNegative(): Unit {
        let json = "1e-5"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testParseStringLargeFloat(): Unit {
        let json = "123456789.987654321"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testParseStringNegativeZero(): Unit {
        let json = "-0"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(0, value.asInt().getValue())
    }
    
    @TestCase
    public func testParseStringNegativeZeroFloat(): Unit {
        let json = "-0.0"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testParseStringInvalidHex(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("0xGG")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringInvalidBinary(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("0b123")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringInvalidOctal(): Unit {
        var exceptionThrown = false
        try {
            let _ = parseString("0o889")
        } catch (e: JsonException) {
            exceptionThrown = true
        }
        @Assert(true, exceptionThrown)
    }
    
    @TestCase
    public func testParseStringEmptyObjectWithSpaces(): Unit {
        let json = "{ }"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(0, value.asObject().size())
    }
    
    @TestCase
    public func testParseStringEmptyArrayWithSpaces(): Unit {
        let json = "[ ]"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(0, value.asArray().size())
    }
    
    @TestCase
    public func testParseStringMultipleKeysObject(): Unit {
        let json = "{\"a\":1,\"b\":2,\"c\":3}"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        let obj = value.asObject()
        @Assert(3, obj.size())
    }
    
    @TestCase
    public func testParseStringLargeArray(): Unit {
        let json = "[1,2,3,4,5,6,7,8,9,10]"
        let value = parseString(json)
        let kind = value.kind()
        @Assert(true, kind is JsonKind)
        @Assert(10, value.asArray().size())
    }
}
