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
    // Test data
    private let TEST_STRING = "test value"
    
    private let TEST_LIST = ArrayList<AssertionErrorValue>([
        AssertionErrorValue.AsString("item1"),
        AssertionErrorValue.AsString("item2")
    ])

    //private var validationMessageMock: ValidationMessage

    

    public init() {
        // let validationMessage = ValidationMessageBuilder()
        //             .setMessageSupplier({=> "hello"})
        //             .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
        //             .build()

        // let validationMessageMock = spy<ValidationMessage>(validationMessage)



        // private let testValidationMessage = mock<ValidationMessage>()
        // Configure mock ValidationMessage
        // @On(TEST_VALIDATION_MESSAGE.toString()).returns("mock message")
        // @On(TEST_VALIDATION_MESSAGE.hashCode()).returns(12345)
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

    // @TestCase
    // public func testToStringAsValidationMessage(): Unit {
    //     let value = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
    //     @Assert(value.toString(), "mock message")
    // }

    // Equality tests
    @TestCase
    public func testEqualityDifferentTypes(): Unit {
        let list = AssertionErrorValue.AsList(TEST_LIST)
        let str = AssertionErrorValue.AsString(TEST_STRING)
        @Assert(list == str, false)
        
    //     let msg = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
    //     @Assert(list == msg, false)
    //     @Assert(str == msg, false)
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
        
        // let msg = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
        // @Assert(msg.hashCode(), 12345)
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

    // @TestCase
    // public func testSerializeDeserializeValidationMessage(): Unit {
    //     let original = AssertionErrorValue.AsValidationMessage(TEST_VALIDATION_MESSAGE)
    //     let serialized = original.serialize()
    //     let deserialized = AssertionErrorValue.deserialize(serialized)
        
    //     // We can't directly compare because of mock, but check type
    //     match (deserialized) {
    //         case AsValidationMessage(_) => @Assert(true)
    //         case _ => @Assert(false)
    //     }
    // }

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