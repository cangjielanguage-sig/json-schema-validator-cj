package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.mock.mock
import std.unittest.mock.spy
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.Matchers
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonArray
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelString
import stdx.serialization.serialization.DataModelSeq
import stdx.serialization.serialization.DataModelNull

@Test
public class AssertionErrorValueTest {
    
    private let TEST_STRING = "test value"
    
    private let TEST_LIST = ArrayList<AssertionErrorValue>([
        AssertionErrorValue.AsString("item1"),
        AssertionErrorValue.AsString("item2")
    ])

    private let TEST_VALIDATION_MESSAGE = ValidationMessageBuilder()
                    .setMessageSupplier({=> "hello"})
                    .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
                    .build()

    public init() {
    }

    // toString() tests
    @TestCase
    public func testToStringAsList(): Unit {
        let value = AssertionErrorValue.AsList(TEST_LIST)
        @Assert(value.toString(), "item1, item2")
    }

    @TestCase
    public func testToStringAsString(): Unit {
        let value = AssertionErrorValue.AsString(TEST_STRING)
        @Assert(value.toString(), TEST_STRING)
    }

    @TestCase
    public func testToStringAsValidationMessage(): Unit {
        let value = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
        @Assert("hello", value.toString())
    }

    // Equality tests
    @TestCase
    public func testEqualityDifferentTypes(): Unit {
        let list = AssertionErrorValue.AsList(TEST_LIST)
        let str = AssertionErrorValue.AsString(TEST_STRING)
        @Assert(list == str, false)
        
        let msg = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
        @Assert(list == msg, false)
        @Assert(str == msg, false)
    }

    @TestCase
    public func testEqualityDifferentValues(): Unit {
        let list1 = AssertionErrorValue.AsList(TEST_LIST)
        let differentList = ArrayList<AssertionErrorValue>([
            AssertionErrorValue.AsString("different")
        ])
        let list2 = AssertionErrorValue.AsList(differentList)
        @Assert(list1 == list2, false)

        let str1 = AssertionErrorValue.AsString(TEST_STRING)
        let str2 = AssertionErrorValue.AsString("different")
        @Assert(str1 == str2, false)
    }

    @TestCase
    public func testHashCodeConsistency(): Unit {
        let list = AssertionErrorValue.AsList(TEST_LIST)
        @Assert(list.hashCode(), list.hashCode())

        let str = AssertionErrorValue.AsString(TEST_STRING)
        @Assert(str.hashCode(), str.hashCode())
        
        let msg = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
        @Assert(6137005349892132050, msg.hashCode())
    }

    @TestCase
    public func testHashCodeDifferentValues(): Unit {
        let list = AssertionErrorValue.AsList(TEST_LIST)
        let str = AssertionErrorValue.AsString(TEST_STRING)
        @Assert(list.hashCode() != str.hashCode(), true)
    }

    // Serialization/Deserialization tests
    @TestCase
    public func testSerializeDeserializeString(): Unit {
        let original = AssertionErrorValue.AsString(TEST_STRING)
        let serialized = original.serialize()
        let deserialized = AssertionErrorValue.deserialize(serialized)
        
        @Assert(deserialized, original)
    }

    @TestCase
    public func testSerializeDeserializeList(): Unit {
        let original = AssertionErrorValue.AsList(TEST_LIST)
        let serialized = original.serialize()
        let deserialized = AssertionErrorValue.deserialize(serialized)   
        @Assert(deserialized, original)
    }

    @TestCase
    public func testDeserializeInvalidDataModel(): Unit {
        let invalidModel = DataModelNull() // Invalid DataModel type
        
        try {
            AssertionErrorValue.deserialize(invalidModel)
            @Fail("Expected exception not thrown")
        } catch (e: Exception) {
            @Assert(e.message, "Invalid data model for AssertionErrorValue")
        }
    }
}