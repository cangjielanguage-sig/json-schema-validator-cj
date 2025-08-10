package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.UnitTestCase
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestBuilder
import std.unittest.testmacro.TestCase

@Test
public class NotAllowedValidatorTest <: AbstractJsonSchemaTest {
    @TestCase
    public func testNotAllowedValidator(): Unit {
        assertValidatorType(
            "../test/resources/data/notAllowedValidation/notAllowedJson.json",
            ValidatorTypeCodeValues.NOT_ALLOWED
        )
    }
}
