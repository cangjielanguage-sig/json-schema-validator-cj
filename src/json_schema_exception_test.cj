package jsonschemavalidator

import std.collection.HashSet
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

@Test
public class JsonSchemaExceptionTest {
    @TestCase
    public func ctorWithMessageSetsMessageAndNoValidationMessage(): Unit {
        let exception = JsonSchemaException("boom")
        @Assert("boom", exception.message)
        @Assert(true, exception.getValidationMessage().isNone())
        @Assert(true, exception.getValidationMessages().isEmpty())
    }

    @TestCase
    public func ctorWithValidationMessageSetsOptionalAndCollectionHasOne(): Unit {
        let msg = ValidationMessageBuilder().setType("type").setCode("code").setMessage("Something happened").build()
        let exception = JsonSchemaException(msg)

        @Assert("Something happened", exception.message)
        @Assert(true, exception.getValidationMessage().isSome())
        @Assert(1, exception.getValidationMessages().size)
        let expectedValidationMessage = ValidationMessageBuilder().setMessage("Something happened").build()
        @Assert(
            HashSet<ValidationMessage>([expectedValidationMessage]).toString(),
            exception.getValidationMessages().toString()
        )
        @Assert(msg.toString(), exception.getValidationMessage().getOrThrow().toString())
    }
}
