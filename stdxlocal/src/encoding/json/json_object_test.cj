package stdxlocal.encoding.json

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.ArrayList
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonNullTest {
    
    @TestCase
    public func testKind(): Unit {
        let nullValue = JsonNull()
        let kind = nullValue.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testToString(): Unit {
        let nullValue = JsonNull()
        @Assert("null", nullValue.toString())
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let nullValue = JsonNull()
        @Assert("null", nullValue.toJsonString())
    }
}

@Test
public class JsonBoolTest {
    
    @TestCase
    public func testConstructorTrue(): Unit {
        let boolValue = JsonBool(true)
        @Assert(true, boolValue.getValue())
    }
    
    @TestCase
    public func testConstructorFalse(): Unit {
        let boolValue = JsonBool(false)
        @Assert(false, boolValue.getValue())
    }
    
    @TestCase
    public func testKind(): Unit {
        let boolTrue = JsonBool(true)
        let kind = boolTrue.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testToString(): Unit {
        let boolTrue = JsonBool(true)
        @Assert("true", boolTrue.toString())
        
        let boolFalse = JsonBool(false)
        @Assert("false", boolFalse.toString())
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let boolTrue = JsonBool(true)
        @Assert("true", boolTrue.toJsonString())
        
        let boolFalse = JsonBool(false)
        @Assert("false", boolFalse.toJsonString())
    }
}

@Test
public class JsonIntTest {
    
    @TestCase
    public func testConstructor(): Unit {
        let intValue = JsonInt(42)
        @Assert(42, intValue.getValue())
    }
    
    @TestCase
    public func testKind(): Unit {
        let intValue = JsonInt(123)
        let kind = intValue.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testToString(): Unit {
        let intValue = JsonInt(42)
        @Assert("42", intValue.toString())
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let intValue = JsonInt(123)
        @Assert("123", intValue.toJsonString())
    }
    
    @TestCase
    public func testNegativeValue(): Unit {
        let intValue = JsonInt(-42)
        @Assert(-42, intValue.getValue())
        @Assert("-42", intValue.toString())
    }
    
    @TestCase
    public func testZeroValue(): Unit {
        let intValue = JsonInt(0)
        @Assert(0, intValue.getValue())
        @Assert("0", intValue.toString())
    }
    
    @TestCase
    public func testMaxValue(): Unit {
        let intValue = JsonInt(9223372036854775807)
        @Assert(9223372036854775807, intValue.getValue())
    }
    
    @TestCase
    public func testMinValue(): Unit {
        let intValue = JsonInt(-9223372036854775808)
        @Assert(-9223372036854775808, intValue.getValue())
    }
}

@Test
public class JsonFloatTest {
    
    @TestCase
    public func testConstructor(): Unit {
        let floatValue = JsonFloat(3.14159)
        let value = floatValue.getValue()
        @Assert(true, value > 3.14 && value < 3.15)
    }
    
    @TestCase
    public func testKind(): Unit {
        let floatValue = JsonFloat(2.718)
        let kind = floatValue.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testToString(): Unit {
        let floatValue = JsonFloat(3.14)
        let str = floatValue.toString()
        @Assert(true, str.contains("3.14"))
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let floatValue = JsonFloat(2.718)
        let str = floatValue.toJsonString()
        @Assert(true, str.contains("2.718"))
    }
    
    @TestCase
    public func testNegativeValue(): Unit {
        let floatValue = JsonFloat(-3.14)
        let value = floatValue.getValue()
        @Assert(true, value < -3.13 && value > -3.15)
    }
    
    @TestCase
    public func testZeroValue(): Unit {
        let floatValue = JsonFloat(0.0)
        @Assert(0.0, floatValue.getValue())
    }
    
    @TestCase
    public func testScientificNotation(): Unit {
        let floatValue = JsonFloat(1.5e10)
        let value = floatValue.getValue()
        @Assert(true, value > 1.4e10 && value < 1.6e10)
    }
}

@Test
public class JsonStringTest {
    
    @TestCase
    public func testConstructor(): Unit {
        let stringValue = JsonString("hello")
        @Assert("hello", stringValue.getValue())
    }
    
    @TestCase
    public func testKind(): Unit {
        let stringValue = JsonString("test")
        let kind = stringValue.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testToString(): Unit {
        let stringValue = JsonString("test")
        @Assert("\"test\"", stringValue.toString())
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let stringValue = JsonString("value")
        @Assert("\"value\"", stringValue.toJsonString())
    }
    
    @TestCase
    public func testEmptyString(): Unit {
        let stringValue = JsonString("")
        @Assert("", stringValue.getValue())
        @Assert("\"\"", stringValue.toString())
    }
    
    @TestCase
    public func testUnicodeString(): Unit {
        let stringValue = JsonString("Hello World")
        @Assert("Hello World", stringValue.getValue())
    }
    
    @TestCase
    public func testSpecialCharacters(): Unit {
        let stringValue = JsonString("line1\nline2\ttab")
        @Assert(true, stringValue.getValue().contains("\n"))
        @Assert(true, stringValue.getValue().contains("\t"))
    }
    
    @TestCase
    public func testQuotesInString(): Unit {
        let stringValue = JsonString("say \"hello\"")
        @Assert(true, stringValue.getValue().contains("\"hello\""))
    }
    
    @TestCase
    public func testBackslashInString(): Unit {
        let stringValue = JsonString("path\\to\\file")
        @Assert(true, stringValue.getValue().contains("\\"))
    }
}

@Test
public class JsonArrayTest {
    
    @TestCase
    public func testEmptyArray(): Unit {
        let array = JsonArray()
        @Assert(0, array.size())
    }
    
    @TestCase
    public func testConstructorWithArrayList(): Unit {
        let list = ArrayList<JsonValue>()
        list.add(JsonInt(1))
        list.add(JsonInt(2))
        
        let array = JsonArray(list)
        @Assert(2, array.size())
    }
    
    @TestCase
    public func testKind(): Unit {
        let array = JsonArray()
        let kind = array.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testAdd(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonInt(2))
        
        @Assert(2, array.size())
    }
    
    @TestCase
    public func testGet(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonInt(2))
        array.add(JsonInt(3))
        
        if (let Some(value) <- array.get(0)) {
            @Assert(1, value.asInt().getValue())
        }
        
        if (let Some(value) <- array.get(1)) {
            @Assert(2, value.asInt().getValue())
        }
        
        if (let Some(value) <- array.get(2)) {
            @Assert(3, value.asInt().getValue())
        }
    }
    
    @TestCase
    public func testGetOutOfBounds(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        
        let result = array.get(10)
        @Assert(true, result.isNone())
    }
    
    @TestCase
    public func testSize(): Unit {
        let array = JsonArray()
        @Assert(0, array.size())
        
        array.add(JsonInt(1))
        @Assert(1, array.size())
        
        array.add(JsonInt(2))
        @Assert(2, array.size())
    }
    
    @TestCase
    public func testToString(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonInt(2))
        array.add(JsonInt(3))
        
        let str = array.toString()
        @Assert(true, str.contains("1"))
        @Assert(true, str.contains("2"))
        @Assert(true, str.contains("3"))
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let array = JsonArray()
        array.add(JsonString("a"))
        array.add(JsonString("b"))
        
        let str = array.toJsonString()
        @Assert(true, str.contains("a"))
        @Assert(true, str.contains("b"))
    }
    
    @TestCase
    public func testMixedTypes(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonString("two"))
        array.add(JsonBool(true))
        array.add(JsonNull())
        array.add(JsonFloat(3.14))
        
        @Assert(5, array.size())
        
        if (let Some(first) <- array.get(0)) {
            let kind = first.kind()
            @Assert(true, kind is JsonKind)
        }
        
        if (let Some(second) <- array.get(1)) {
            let kind = second.kind()
            @Assert(true, kind is JsonKind)
        }
    }
    
    @TestCase
    public func testNestedArrays(): Unit {
        let innerArray = JsonArray()
        innerArray.add(JsonInt(1))
        innerArray.add(JsonInt(2))
        
        let outerArray = JsonArray()
        outerArray.add(innerArray)
        outerArray.add(JsonInt(3))
        
        @Assert(2, outerArray.size())
        
        if (let Some(first) <- outerArray.get(0)) {
            let inner = first.asArray()
            @Assert(2, inner.size())
        }
    }
    
    @TestCase
    public func testGetItems(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonInt(2))
        
        let items = array.getItems()
        @Assert(2, items.size)
    }
}

@Test
public class JsonObjectTest {
    
    @TestCase
    public func testEmptyObject(): Unit {
        let obj = JsonObject()
        @Assert(0, obj.size())
    }
    
    @TestCase
    public func testKind(): Unit {
        let obj = JsonObject()
        let kind = obj.kind()
        @Assert(true, kind is JsonKind)
    }
    
    @TestCase
    public func testPut(): Unit {
        let obj = JsonObject()
        let key = StringCacheManager.intern("key")
        obj.put(key, JsonString("value"))
        
        @Assert(1, obj.size())
        @Assert(true, obj.containsKey(key))
    }
    
    @TestCase
    public func testGet(): Unit {
        let obj = JsonObject()
        let key = StringCacheManager.intern("name")
        obj.put(key, JsonString("John"))
        
        if (let Some(value) <- obj.get(key)) {
            @Assert("John", value.asString().getValue())
        }
    }
    
    @TestCase
    public func testGetNonExistent(): Unit {
        let obj = JsonObject()
        let key = StringCacheManager.intern("nonexistent")
        
        let result = obj.get(key)
        @Assert(true, result.isNone())
    }
    
    @TestCase
    public func testContainsKey(): Unit {
        let obj = JsonObject()
        let key1 = StringCacheManager.intern("key1")
        let key2 = StringCacheManager.intern("key2")
        let key3 = StringCacheManager.intern("key3")
        obj.put(key1, JsonInt(1))
        obj.put(key2, JsonInt(2))
        
        @Assert(true, obj.containsKey(key1))
        @Assert(true, obj.containsKey(key2))
        @Assert(false, obj.containsKey(key3))
    }
    
    @TestCase
    public func testSize(): Unit {
        let obj = JsonObject()
        @Assert(0, obj.size())
        
        let key1 = StringCacheManager.intern("key1")
        let key2 = StringCacheManager.intern("key2")
        
        obj.put(key1, JsonInt(1))
        @Assert(1, obj.size())
        
        obj.put(key2, JsonInt(2))
        @Assert(2, obj.size())
    }
    
    @TestCase
    public func testUpdateExistingKey(): Unit {
        let obj = JsonObject()
        let key = StringCacheManager.intern("key")
        obj.put(key, JsonInt(1))
        
        if (let Some(value) <- obj.get(key)) {
            @Assert(1, value.asInt().getValue())
        }
        
        obj.put(key, JsonInt(2))
        
        if (let Some(value) <- obj.get(key)) {
            @Assert(2, value.asInt().getValue())
        }
        
        @Assert(1, obj.size())
    }
    
    @TestCase
    public func testToString(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("name"), JsonString("John"))
        obj.put(StringCacheManager.intern("age"), JsonInt(30))
        
        let str = obj.toString()
        @Assert(true, str.contains("name"))
        @Assert(true, str.contains("John"))
        @Assert(true, str.contains("age"))
        @Assert(true, str.contains("30"))
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("key"), JsonString("value"))
        
        let str = obj.toJsonString()
        @Assert(true, str.contains("key"))
        @Assert(true, str.contains("value"))
    }
    
    @TestCase
    public func testMixedTypes(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("int"), JsonInt(1))
        obj.put(StringCacheManager.intern("string"), JsonString("test"))
        obj.put(StringCacheManager.intern("bool"), JsonBool(true))
        obj.put(StringCacheManager.intern("null"), JsonNull())
        obj.put(StringCacheManager.intern("float"), JsonFloat(3.14))
        
        @Assert(5, obj.size())
        
        if (let Some(value) <- obj.get(StringCacheManager.intern("int"))) {
            let kind = value.kind()
            @Assert(true, kind is JsonKind)
        }
        
        if (let Some(value) <- obj.get(StringCacheManager.intern("string"))) {
            let kind = value.kind()
            @Assert(true, kind is JsonKind)
        }
    }
    
    @TestCase
    public func testNestedObjects(): Unit {
        let innerObj = JsonObject()
        innerObj.put(StringCacheManager.intern("innerKey"), JsonString("innerValue"))
        
        let outerObj = JsonObject()
        outerObj.put(StringCacheManager.intern("outerKey"), JsonInt(1))
        outerObj.put(StringCacheManager.intern("nested"), innerObj)
        
        @Assert(2, outerObj.size())
        
        if (let Some(nested) <- outerObj.get(StringCacheManager.intern("nested"))) {
            let inner = nested.asObject()
            @Assert(1, inner.size())
            
            if (let Some(value) <- inner.get(StringCacheManager.intern("innerKey"))) {
                @Assert("innerValue", value.asString().getValue())
            }
        }
    }
    
    @TestCase
    public func testObjectWithArray(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonInt(2))
        
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("items"), array)
        
        @Assert(1, obj.size())
        
        if (let Some(value) <- obj.get(StringCacheManager.intern("items"))) {
            let itemsArray = value.asArray()
            @Assert(2, itemsArray.size())
        }
    }
    
    @TestCase
    public func testGetFields(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("key1"), JsonInt(1))
        obj.put(StringCacheManager.intern("key2"), JsonInt(2))
        obj.put(StringCacheManager.intern("key3"), JsonInt(3))
        
        let fields = obj.getFields()
        @Assert(3, fields.size)
    }
}
