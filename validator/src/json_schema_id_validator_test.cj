package jsonschemavalidator

import std.unittest.*
import std.unittest.mock.*
import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*

@Test
public class DefaultJsonSchemaIdValidatorTest {
    @TestCase
    public func testValidateCase1(): Unit {
        let schemaIdValidator: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/test1")
        let resolvedSchemaLocation = SchemaLocation.of("https://wwww.example.com#/test1")

        let validationContext = mock<ValidationContext>(ReturnsDefaults)
        let isValid = schemaIdValidator.validate("testId", true, schemaLocation, resolvedSchemaLocation,
            validationContext)
        @Assert(true, isValid)
    }

    @TestCase
    public func testValidateCase2(): Unit {
        let schemaIdValidator: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

        let schemaLocation = SchemaLocation.of("urn:example:schema", "/test2")
        let resolvedSchemaLocation = SchemaLocation.of("#/test2")

        let validationContext = mock<ValidationContext>(ReturnsDefaults)
        let isValid = schemaIdValidator.validate("testId", true, schemaLocation, resolvedSchemaLocation,
            validationContext)
        @Assert(false, isValid)
    }

    @TestCase
    public func testValidateCase3(): Unit {
        let schemaIdValidator: JsonSchemaIdValidator = DefaultJsonSchemaIdValidator()

        let schemaLocation = SchemaLocation.of("#/test3")
        var resolvedSchemaLocation = SchemaLocation.of("/test3")

        let validationContext = mock<ValidationContext>(ReturnsDefaults)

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
}
