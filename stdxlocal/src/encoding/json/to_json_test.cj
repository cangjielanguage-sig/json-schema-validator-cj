package stdxlocal.encoding.json

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import stdx.serialization.serialization.*

@Test
public class ToJsonTest {
    
    @TestCase
    public func testToJsonNull(): Unit {
        let nullValue = JsonNull()
        let json = nullValue.toJsonString()
        @Assert("null", json)
    }
    
    @TestCase
    public func testToJsonBoolTrue(): Unit {
        let boolTrue = JsonBool(true)
        let jsonTrue = boolTrue.toJsonString()
        @Assert("true", jsonTrue)
    }
    
    @TestCase
    public func testToJsonBoolFalse(): Unit {
        let boolFalse = JsonBool(false)
        let jsonFalse = boolFalse.toJsonString()
        @Assert("false", jsonFalse)
    }
    
    @TestCase
    public func testToJsonInt(): Unit {
        let intValue = JsonInt(42)
        let json = intValue.toJsonString()
        @Assert("42", json)
    }
    
    @TestCase
    public func testToJsonFloat(): Unit {
        let floatValue = JsonFloat(3.14159)
        let json = floatValue.toJsonString()
        @Assert(true, json.contains("3.14159"))
    }
    
    @TestCase
    public func testToJsonString(): Unit {
        let stringValue = JsonString("hello")
        let json = stringValue.toJsonString()
        @Assert("\"hello\"", json)
    }
    
    @TestCase
    public func testToJsonArray(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonInt(2))
        array.add(JsonInt(3))
        
        let json = array.toJsonString()
        @Assert(true, json.contains("1"))
        @Assert(true, json.contains("2"))
        @Assert(true, json.contains("3"))
    }
    
    @TestCase
    public func testToObject(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("name"), JsonString("John"))
        obj.put(StringCacheManager.intern("age"), JsonInt(30))
        
        let json = obj.toJsonString()
        @Assert(true, json.contains("name"))
        @Assert(true, json.contains("John"))
        @Assert(true, json.contains("age"))
        @Assert(true, json.contains("30"))
    }
    
    @TestCase
    public func testToJsonEmptyArray(): Unit {
        let array = JsonArray()
        let json = array.toJsonString()
        @Assert("[]", json)
    }
    
    @TestCase
    public func testToJsonEmptyObject(): Unit {
        let obj = JsonObject()
        let json = obj.toJsonString()
        @Assert("{}", json)
    }
    
    @TestCase
    public func testToJsonNestedObject(): Unit {
        let innerObj = JsonObject()
        innerObj.put(StringCacheManager.intern("inner"), JsonString("value"))
        
        let outerObj = JsonObject()
        outerObj.put(StringCacheManager.intern("outer"), innerObj)
        
        let json = outerObj.toJsonString()
        @Assert(true, json.contains("outer"))
        @Assert(true, json.contains("inner"))
        @Assert(true, json.contains("value"))
    }
    
    @TestCase
    public func testToJsonNestedArray(): Unit {
        let innerArray = JsonArray()
        innerArray.add(JsonInt(1))
        innerArray.add(JsonInt(2))
        
        let outerArray = JsonArray()
        outerArray.add(innerArray)
        outerArray.add(JsonInt(3))
        
        let json = outerArray.toJsonString()
        @Assert(true, json.contains("1"))
        @Assert(true, json.contains("2"))
        @Assert(true, json.contains("3"))
    }
    
    @TestCase
    public func testToJsonMixedArray(): Unit {
        let array = JsonArray()
        array.add(JsonInt(1))
        array.add(JsonString("two"))
        array.add(JsonBool(true))
        array.add(JsonNull())
        array.add(JsonFloat(3.14))
        
        let json = array.toJsonString()
        @Assert(true, json.contains("1"))
        @Assert(true, json.contains("two"))
        @Assert(true, json.contains("true"))
        @Assert(true, json.contains("null"))
        @Assert(true, json.contains("3.14"))
    }
    
    @TestCase
    public func testToJsonEscapedCharacters(): Unit {
        let stringValue = JsonString("Line1\nLine2\tTabbed")
        let json = stringValue.toJsonString()
        @Assert(true, json.contains("Line1"))
        @Assert(true, json.contains("Line2"))
        @Assert(true, json.contains("Tabbed"))
    }
    
    @TestCase
    public func testToJsonQuotes(): Unit {
        let stringValue = JsonString("say \"hello\"")
        let json = stringValue.toJsonString()
        @Assert(true, json.contains("say"))
        @Assert(true, json.contains("hello"))
    }
    
    @TestCase
    public func testToJsonBackslash(): Unit {
        let stringValue = JsonString("path\\to\\file")
        let json = stringValue.toJsonString()
        @Assert(true, json.contains("path"))
        @Assert(true, json.contains("to"))
        @Assert(true, json.contains("file"))
    }
    
    @TestCase
    public func testToJsonNegativeInt(): Unit {
        let intValue = JsonInt(-42)
        let json = intValue.toJsonString()
        @Assert("-42", json)
    }
    
    @TestCase
    public func testToJsonNegativeFloat(): Unit {
        let floatValue = JsonFloat(-3.14)
        let json = floatValue.toJsonString()
        @Assert(true, json.contains("-3.14"))
    }
    
    @TestCase
    public func testToJsonLargeInt(): Unit {
        let intValue = JsonInt(9223372036854775807)
        let json = intValue.toJsonString()
        @Assert("9223372036854775807", json)
    }
    
    @TestCase
    public func testToJsonComplexStructure(): Unit {
        let array1 = JsonArray()
        array1.add(JsonInt(1))
        array1.add(JsonInt(2))
        
        let array2 = JsonArray()
        array2.add(JsonInt(3))
        array2.add(JsonInt(4))
        
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("array1"), array1)
        obj.put(StringCacheManager.intern("array2"), array2)
        
        let json = obj.toJsonString()
        @Assert(true, json.contains("array1"))
        @Assert(true, json.contains("array2"))
        @Assert(true, json.contains("1"))
        @Assert(true, json.contains("2"))
        @Assert(true, json.contains("3"))
        @Assert(true, json.contains("4"))
    }
    
    @TestCase
    public func testToJsonMultipleTimes(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("key"), JsonString("value"))
        
        for (i in 0..5) {
            let json = obj.toJsonString()
            @Assert(true, json.contains("key"))
            @Assert(true, json.contains("value"))
        }
    }
    
    @TestCase
    public func testDataModelNull(): Unit {
        let dm: DataModelNull = DataModelNull()
        let json = dm.toJson()
        @Assert(true, json is JsonNull)
    }
    
    @TestCase
    public func testDataModelBoolTrue(): Unit {
        let dm: DataModelBool = DataModelBool(true)
        let json = dm.toJson()
        let boolJson = json.asBool()
        @Assert(true, boolJson.getValue())
    }
    
    @TestCase
    public func testDataModelBoolFalse(): Unit {
        let dm: DataModelBool = DataModelBool(false)
        let json = dm.toJson()
        let boolJson = json.asBool()
        @Assert(false, boolJson.getValue())
    }
    
    @TestCase
    public func testDataModelInt(): Unit {
        let dm: DataModelInt = DataModelInt(42)
        let json = dm.toJson()
        let intJson = json.asInt()
        @Assert(42, intJson.getValue())
    }
    
    @TestCase
    public func testDataModelFloat(): Unit {
        let dm: DataModelFloat = DataModelFloat(3.14)
        let json = dm.toJson()
        let floatJson = json.asFloat()
        let value = floatJson.getValue()
        @Assert(true, value > 3.13 && value < 3.15)
    }
    
    @TestCase
    public func testDataModelString(): Unit {
        let dm: DataModelString = DataModelString("hello")
        let json = dm.toJson()
        let stringJson = json.asString()
        @Assert("hello", stringJson.getValue())
    }
    
    @TestCase
    public func testDataModelSeqEmpty(): Unit {
        let dm: DataModelSeq = DataModelSeq()
        let json = dm.toJson()
        let arrayJson = json.asArray()
        @Assert(0, arrayJson.size())
    }
    
    @TestCase
    public func testDataModelSeqWithItems(): Unit {
        let dm: DataModelSeq = DataModelSeq()
        dm.add(DataModelInt(1))
        dm.add(DataModelString("two"))
        
        let json = dm.toJson()
        let arrayJson = json.asArray()
        @Assert(2, arrayJson.size())
    }
    
    @TestCase
    public func testDataModelStructEmpty(): Unit {
        let dm: DataModelStruct = DataModelStruct()
        let json = dm.toJson()
        let objectJson = json.asObject()
        @Assert(0, objectJson.size())
    }
    
    @TestCase
    public func testDataModelStructWithFields(): Unit {
        let dm: DataModelStruct = DataModelStruct()
        dm.add(Field("name", DataModelString("John")))
        dm.add(Field("age", DataModelInt(30)))
        
        let json = dm.toJson()
        let objectJson = json.asObject()
        @Assert(2, objectJson.size())
    }
    
    @TestCase
    public func testDataModelFromJsonNull(): Unit {
        let jv = JsonNull()
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelNull)
    }
    
    @TestCase
    public func testDataModelFromJsonBoolTrue(): Unit {
        let jv = JsonBool(true)
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelBool)
    }
    
    @TestCase
    public func testDataModelFromJsonBoolFalse(): Unit {
        let jv = JsonBool(false)
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelBool)
    }
    
    @TestCase
    public func testDataModelFromJsonInt(): Unit {
        let jv = JsonInt(42)
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelInt)
    }
    
    @TestCase
    public func testDataModelFromJsonFloat(): Unit {
        let jv = JsonFloat(3.14)
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelFloat)
    }
    
    @TestCase
    public func testDataModelFromJsonString(): Unit {
        let jv = JsonString("hello")
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelString)
    }
    
    @TestCase
    public func testDataModelFromJsonArray(): Unit {
        let jv = JsonArray()
        jv.add(JsonInt(1))
        jv.add(JsonInt(2))
        
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelSeq)
    }
    
    @TestCase
    public func testDataModelFromJsonObject(): Unit {
        let jv = JsonObject()
        jv.put(FCMPString("key"), JsonString("value"))
        
        let dm = DataModel.fromJson(jv)
        @Assert(true, dm is DataModelStruct)
    }
    
    @TestCase
    public func testToJsonFormatting(): Unit {
        let obj = JsonObject()
        obj.put(StringCacheManager.intern("name"), JsonString("John"))
        obj.put(StringCacheManager.intern("age"), JsonInt(30))
        
        let json = obj.toJsonString()
        
        let parsed = JsonValue.fromStr(json)
        let kind = parsed.kind()
        @Assert(true, kind is JsonKind)
        
        let parsedObj = parsed.asObject()
        @Assert(true, parsedObj.containsKey(StringCacheManager.intern("name")))
        @Assert(true, parsedObj.containsKey(StringCacheManager.intern("age")))
    }
}
