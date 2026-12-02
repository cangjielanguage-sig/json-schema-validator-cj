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
import std.collection.ArrayList
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue
import stdx.serialization.serialization.DataModelBool
import stdx.serialization.serialization.DataModelFloat
import stdx.serialization.serialization.DataModelInt
import stdx.serialization.serialization.DataModelNull
import stdx.serialization.serialization.DataModelString

@Test
public class JsonNodeAnnotationValueTest {
    @TestCase
    public func valueToString(): Unit {
        let jsonValue = JsonValue.fromStr(##"{"test": "value"}"##)
        let annotation = JsonNodeAnnotationValue.Value(jsonValue)
        let result = annotation.toString()
        @Assert(true, result.contains("test"))
        @Assert(true, result.contains("value"))
    }

    @TestCase
    public func valueEquals(): Unit {
        let jsonValue1 = JsonValue.fromStr(##"{"test": "value"}"##)
        let jsonValue2 = JsonValue.fromStr(##"{"test": "value"}"##)
        let annotation1 = JsonNodeAnnotationValue.Value(jsonValue1)
        let annotation2 = JsonNodeAnnotationValue.Value(jsonValue2)
        @Assert(true, annotation1 == annotation2)
    }

    @TestCase
    public func valueHashCode(): Unit {
        let jsonValue = JsonValue.fromStr(##"{"test": "value"}"##)
        let annotation = JsonNodeAnnotationValue.Value(jsonValue)
        let hashCode = annotation.hashCode()
        @Assert(true, hashCode != 0)
    }

    @TestCase
    public func valueSerialize(): Unit {
        let jsonValue = JsonValue.fromStr(##"{"test": "value"}"##)
        let annotation = JsonNodeAnnotationValue.Value(jsonValue)
        let serialized = annotation.serialize()
        @Assert(false, serialized is DataModelNull)
    }

    @TestCase
    public func valueDeserialize(): Unit {
        let jsonValue = JsonValue.fromStr(##"{"test": "value"}"##)
        let annotation = JsonNodeAnnotationValue.Value(jsonValue)
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        @Assert(annotation, deserialized)
    }

    @TestCase
    public func boolValueToString(): Unit {
        let trueAnnotation = JsonNodeAnnotationValue.ValueOfBool(true)
        @Assert("true", trueAnnotation.toString())

        let falseAnnotation = JsonNodeAnnotationValue.ValueOfBool(false)
        @Assert("false", falseAnnotation.toString())
    }

    @TestCase
    public func boolValueEquals(): Unit {
        let annotation1 = JsonNodeAnnotationValue.ValueOfBool(true)
        let annotation2 = JsonNodeAnnotationValue.ValueOfBool(true)
        @Assert(true, annotation1 == annotation2)

        let annotation3 = JsonNodeAnnotationValue.ValueOfBool(false)
        @Assert(false, annotation1 == annotation3)
    }

    @TestCase
    public func boolValueHashCode(): Unit {
        let annotation1 = JsonNodeAnnotationValue.ValueOfBool(true)
        let annotation2 = JsonNodeAnnotationValue.ValueOfBool(true)
        @Assert(annotation1.hashCode(), annotation2.hashCode())
    }

    @TestCase
    public func boolValueSerialize(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfBool(true)
        let serialized = annotation.serialize()
        @Assert(true, serialized is DataModelBool)
    }

    @TestCase
    public func boolValueDeserialize(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfBool(true)
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        @Assert(annotation, deserialized)
    }

    @TestCase
    public func stringValueToString(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfString("test string")
        @Assert("test string", annotation.toString())
    }

    @TestCase
    public func stringValueEquals(): Unit {
        let annotation1 = JsonNodeAnnotationValue.ValueOfString("test")
        let annotation2 = JsonNodeAnnotationValue.ValueOfString("test")
        @Assert(true, annotation1 == annotation2)

        let annotation3 = JsonNodeAnnotationValue.ValueOfString("different")
        @Assert(false, annotation1 == annotation3)
    }

    @TestCase
    public func stringValueHashCode(): Unit {
        let annotation1 = JsonNodeAnnotationValue.ValueOfString("test")
        let annotation2 = JsonNodeAnnotationValue.ValueOfString("test")
        @Assert(annotation1.hashCode(), annotation2.hashCode())
    }

    @TestCase
    public func stringValueSerialize(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfString("test")
        let serialized = annotation.serialize()
        @Assert(true, serialized is DataModelString)
    }

    @TestCase
    public func stringValueDeserialize(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfString("test")
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        @Assert(annotation, deserialized)
    }

    @TestCase
    public func intValueToString(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfInt(42)
        @Assert("42", annotation.toString())
    }

    @TestCase
    public func intValueEquals(): Unit {
        let annotation1 = JsonNodeAnnotationValue.ValueOfInt(42)
        let annotation2 = JsonNodeAnnotationValue.ValueOfInt(42)
        @Assert(true, annotation1 == annotation2)

        let annotation3 = JsonNodeAnnotationValue.ValueOfInt(43)
        @Assert(false, annotation1 == annotation3)
    }

    @TestCase
    public func intValueHashCode(): Unit {
        let annotation1 = JsonNodeAnnotationValue.ValueOfInt(42)
        let annotation2 = JsonNodeAnnotationValue.ValueOfInt(42)
        @Assert(annotation1.hashCode(), annotation2.hashCode())
    }

    @TestCase
    public func intValueSerialize(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfInt(42)
        let serialized = annotation.serialize()
        @Assert(true, serialized is DataModelInt)
    }

    @TestCase
    public func intValueDeserialize(): Unit {
        let annotation = JsonNodeAnnotationValue.ValueOfInt(42)
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        @Assert(annotation, deserialized)
    }

    @TestCase
    public func arrayListOfIntValueToString(): Unit {
        let list = ArrayList<Int64>()
        list.add(1)
        list.add(2)
        list.add(3)
        let annotation = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list)
        @Assert(##"[1, 2, 3]"##, annotation.toString())
    }

    @TestCase
    public func arrayListOfIntValueEquals(): Unit {
        let list1 = ArrayList<Int64>()
        list1.add(1)
        list1.add(2)
        let annotation1 = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list1)

        let list2 = ArrayList<Int64>()
        list2.add(1)
        list2.add(2)
        let annotation2 = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list2)

        @Assert(true, annotation1 == annotation2)
    }

    @TestCase
    public func arrayListOfIntValueHashCode(): Unit {
        let list = ArrayList<Int64>()
        list.add(1)
        list.add(2)
        let annotation = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list)
        let hashCode = annotation.hashCode()
        @Assert(true, hashCode != 0)
    }

    @TestCase
    public func arrayListOfIntValueSerialize(): Unit {
        let list = ArrayList<Int64>()
        list.add(1)
        list.add(2)
        let annotation = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list)
        let serialized = annotation.serialize()
        @Assert(false, serialized is DataModelNull)
    }

    @TestCase
    public func arrayListOfIntValueDeserialize(): Unit {
        let list = ArrayList<Int64>()
        list.add(1)
        list.add(2)
        let annotation = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list)
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        match (deserialized) {
            case JsonNodeAnnotationValue.Value(jsonValue) =>
                @Assert(true, jsonValue.isJsArray())
                @Assert(##"[1,2]"##, jsonValue.toString())
            case _ => @Fail("Deserialized as non-Value")
        }
    }

    @TestCase
    public func setValueToString(): Unit {
        let set = HashSet<String>()
        set.add("apple")
        set.add("banana")
        let annotation = JsonNodeAnnotationValue.ValueOfSet(set)
        let s = annotation.toString()
        @Assert(##"["apple", "banana"]"##, s)
    }

    @TestCase
    public func setValueEquals(): Unit {
        let set1 = HashSet<String>()
        set1.add("apple")
        set1.add("banana")
        let annotation1 = JsonNodeAnnotationValue.ValueOfSet(set1)

        let set2 = HashSet<String>()
        set2.add("banana")
        set2.add("apple")
        let annotation2 = JsonNodeAnnotationValue.ValueOfSet(set2)

        @Assert(true, annotation1 == annotation2)
    }

    @TestCase
    public func setValueHashCode(): Unit {
        let set = HashSet<String>()
        set.add("apple")
        let annotation = JsonNodeAnnotationValue.ValueOfSet(set)
        let hashCode = annotation.hashCode()
        @Assert(true, hashCode != 0)
    }

    @TestCase
    public func setValueSerialize(): Unit {
        let set = HashSet<String>()
        set.add("apple")
        let annotation = JsonNodeAnnotationValue.ValueOfSet(set)
        let serialized = annotation.serialize()
        @Assert(false, serialized is DataModelNull)
    }

    @TestCase
    public func setValueDeserialize(): Unit {
        let set = HashSet<String>()
        set.add("apple")
        let annotation = JsonNodeAnnotationValue.ValueOfSet(set)
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        match (deserialized) {
            case JsonNodeAnnotationValue.Value(jsonValue) =>
                @Assert(true, jsonValue.isJsArray())
                @Assert(##"["apple"]"##, jsonValue.toString())
            case _ => @Fail("Deserialized as non-Value")
        }
    }

    @TestCase
    public func nullToString(): Unit {
        let annotation = JsonNodeAnnotationValue.Null
        @Assert("Null", annotation.toString())
    }

    @TestCase
    public func nullEquals(): Unit {
        let annotation1 = JsonNodeAnnotationValue.Null
        let annotation2 = JsonNodeAnnotationValue.Null
        @Assert(true, annotation1 == annotation2)
    }

    @TestCase
    public func nullHashCode(): Unit {
        let annotation = JsonNodeAnnotationValue.Null
        @Assert(0, annotation.hashCode())
    }

    @TestCase
    public func nullSerialize(): Unit {
        let annotation = JsonNodeAnnotationValue.Null
        let serialized = annotation.serialize()
        @Assert(true, serialized is DataModelNull)
    }

    @TestCase
    public func nullDeserialize(): Unit {
        let annotation = JsonNodeAnnotationValue.Null
        let serialized = annotation.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        @Assert(annotation, deserialized)
    }

    @TestCase
    public func crossTypeInequality(): Unit {
        let boolAnnotation = JsonNodeAnnotationValue.ValueOfBool(true)
        let stringAnnotation = JsonNodeAnnotationValue.ValueOfString("test")
        let intAnnotation = JsonNodeAnnotationValue.ValueOfInt(42)
        let nullAnnotation = JsonNodeAnnotationValue.Null

        @Assert(false, boolAnnotation == stringAnnotation)
        @Assert(false, boolAnnotation == intAnnotation)
        @Assert(false, boolAnnotation == nullAnnotation)
        @Assert(false, stringAnnotation == intAnnotation)
        @Assert(false, stringAnnotation == nullAnnotation)
        @Assert(false, intAnnotation == nullAnnotation)
    }

    @TestCase
    public func emptyArrayList(): Unit {
        let emptyList = ArrayList<Int64>()
        let annotation = JsonNodeAnnotationValue.ValueOfArrayListOfInt(emptyList)
        @Assert(##"[]"##, annotation.toString())
    }

    @TestCase
    public func emptySet(): Unit {
        let emptySet = HashSet<String>()
        let annotation = JsonNodeAnnotationValue.ValueOfSet(emptySet)
        @Assert(##"[]"##, annotation.toString())
    }

    @TestCase
    public func arrayListRoundtrip(): Unit {
        let list = ArrayList<Int64>()
        list.add(42)
        list.add(100)
        let original = JsonNodeAnnotationValue.ValueOfArrayListOfInt(list)
        let serialized = original.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        match (deserialized) {
            case JsonNodeAnnotationValue.Value(jsonValue) =>
                @Assert(true, jsonValue.isJsArray())
                @Assert(##"[42,100]"##, jsonValue.toString())
            case _ => @Fail("Expected Value")
        }
    }

    @TestCase
    public func setRoundtrip(): Unit {
        let set = HashSet<String>()
        set.add("test")
        set.add("value")
        let original = JsonNodeAnnotationValue.ValueOfSet(set)
        let serialized = original.serialize()
        let deserialized = JsonNodeAnnotationValue.deserialize(serialized)
        match (deserialized) {
            case JsonNodeAnnotationValue.Value(jsonValue) =>
                @Assert(true, jsonValue.isJsArray())
                let result = jsonValue.toString()
                @Assert(true, result.contains("test"))
                @Assert(true, result.contains("value"))
            case _ => @Fail("Expected Value")
        }
    }

    @TestCase
    public func deserializeFloat(): Unit {
        let result = JsonNodeAnnotationValue.deserialize(DataModelFloat(3.14))
        match (result) {
            case JsonNodeAnnotationValue.Value(jsonValue) => @Assert("3.140000", jsonValue.toString())
            case _ => @Fail("Expected Value")
        }
    }
}
