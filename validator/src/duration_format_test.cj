package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.encoding.json.JsonValue

@Test
public class DurationFormatTest {
    @TestCase
    public func durationFormatValidatorTest(): Unit {
        let schemaData = ##"{ "type": "string", "format": "duration" }"##
        let validInput = JsonValue.fromStr(##""P1D""##)
        let invalidInput = JsonValue.fromStr(##""INVALID_DURATION""##)

        let validatorFactory = JsonSchemaFactory.builder(JsonSchemaFactory.getInstance(VersionFlag.V201909)).build()
        let validatorSchema = validatorFactory.getSchema(schemaData)

        var messages = validatorSchema.validate(validInput)
        @Assert(0, messages.size)

        messages = validatorSchema.validate(
            invalidInput,
            OutputFormats.DEFAULT,
            {
                ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)
            }
        )
        @Assert(1, messages.size)
    }
}
