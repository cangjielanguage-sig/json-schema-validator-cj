package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Assert
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import stdxlocal.encoding.json.ToJson
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import stdx.serialization.serialization.DataModel

@Test
public class ValidationMessageTest {

    // cjlint-ignore -start !G.OTH.03
    /**
     * Test serialization of ValidationMessage to JSON
     */
    @TestCase
    public func testSerialization(): Unit {
        let validationMessage = ValidationMessageBuilder()
            .setMessageSupplier({=> "hello"})
            .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
            .setArguments(["arg1", "arg2"])
            .build()

        @Assert(
            validationMessage.serialize().toJson().toString(),
            ##"{"message":"hello","schemaLocation":"https://www.example.com/#defs/definition","arguments":["arg1","arg2"]}"##
            )
    }

    @TestCase
    public func testGetError(): Unit {
        var validationMessage = ValidationMessageBuilder()
            .setMessageSupplier({=> "  hello  "})
            .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
            .build()

        @Assert("  hello  ", validationMessage.getError())

        validationMessage = ValidationMessageBuilder()
            .setMessageSupplier({=> "  :  "})
            .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
            .build()

        @Assert("", validationMessage.getError())

        validationMessage = ValidationMessageBuilder()
            .setMessageSupplier({=> "  :  hello"})
            .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
            .build()

        @Assert("hello", validationMessage.getError())

        validationMessage = ValidationMessageBuilder()
            .setMessageSupplier({=> "  hello  :  "})
            .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
            .build()

        @Assert("", validationMessage.getError())

        validationMessage = ValidationMessageBuilder()
            .setMessageSupplier({=> "   hello   :   world "})
            .setSchemaLocation(SchemaLocation.of("https://www.example.com/#defs/definition"))
            .build()

        @Assert("world ", validationMessage.getError())
    }

    private let testData = [()]

    @TestCase
    public func testEqualityOpeatorFalseCases(): Unit {
        let schemaNode = JsonObject()
        schemaNode.put(StringCacheManager.intern("key1"), JsonString("value1"))

        let vm = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        var vmAnother = ValidationMessage("mType2", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code2", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp2"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation2"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg3"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey2", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(false, vm == vmAnother)
    }

    @TestCase
    public func testEqualityOpeatorTrueCases(): Unit {
        let schemaNode = JsonObject()
        schemaNode.put(StringCacheManager.intern("key1"), JsonString("value1"))

        let vm = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        var vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(true, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example2.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(true, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property2",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(true, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg2"}, JsonString("JsonStringValue1"), schemaNode)

        @Assert(true, vm == vmAnother)

        vmAnother = ValidationMessage("mType1", "code1", JsonNodePath.fromString("jnp1"),
            SchemaLocation.of("https://www.example1.com"), JsonNodePath.fromString("instanceLocation1"), "property1",
            ["arg1", "arg2"], "messageKey1", {=> "msg1"}, JsonString("JsonStringValue2"), schemaNode)

        @Assert(true, vm == vmAnother)
    }
    // cjlint-ignore -end !G.OTH.03
}
