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
import std.unittest.mock.mock
import std.unittest.mock.StubMode

@Test
public class DefaultJsonSchemaIdValidatorTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testValidateCase1(): Unit {
        let schemaIdValidator: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/test1")
        let resolvedSchemaLocation = SchemaLocation.of("https://wwww.example.com#/test1")

        let validationContext = mock<ValidationContext>(StubMode.ReturnsDefaults)
        let isValid = schemaIdValidator.validate("testId", true, schemaLocation, resolvedSchemaLocation,
            validationContext)
        @Assert(true, isValid)
    }

    @TestCase
    public func testValidateCase2(): Unit {
        let schemaIdValidator: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/test2")
        let resolvedSchemaLocation = SchemaLocation.of("#/test2")

        let validationContext = mock<ValidationContext>(StubMode.ReturnsDefaults)
        let isValid = schemaIdValidator.validate("testId", true, schemaLocation, resolvedSchemaLocation,
            validationContext)
        @Assert(false, isValid)
    }

    @TestCase
    public func testValidateCase3(): Unit {
        let schemaIdValidator: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

        let schemaLocation = SchemaLocation.of("#/test3")
        var resolvedSchemaLocation = SchemaLocation.of("/test3")

        let validationContext = mock<ValidationContext>(StubMode.ReturnsDefaults)

        var isValid = schemaIdValidator.validate("/testId", true, schemaLocation, resolvedSchemaLocation,
            validationContext)
        @Assert(true, isValid)

        isValid = schemaIdValidator.validate("#testId", true, schemaLocation, resolvedSchemaLocation, validationContext)
        @Assert(true, isValid)

        isValid = schemaIdValidator.validate("testId", true, schemaLocation, resolvedSchemaLocation, validationContext)
        @Assert(false, isValid)

        resolvedSchemaLocation = SchemaLocation.of("https://wwww.example.com")
        isValid = schemaIdValidator.validate("testId", true, schemaLocation, resolvedSchemaLocation, validationContext)
        @Assert(true, isValid)
    }
    // cjlint-ignore -end !G.OTH.03
}
