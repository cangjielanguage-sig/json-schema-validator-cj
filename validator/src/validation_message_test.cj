package jsonschemavalidator

import stdx.encoding.json.ToJson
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
            .build()

        @Assert(
            validationMessage.toJsonString(),
            "{\"message\":\"hello\",\"schemaLocation\":\"https://www.example.com/#defs/definition\"}"
            )
    }
    // cjlint-ignore -end
}
