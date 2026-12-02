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
import stdxlocal.encoding.json.JsonValue
import std.collection.HashMap

@Test
public class DurationFormatTest {
    private let schemaData = ##"{ "type": "string", "format": "duration" }"##

    @TestCase
    public func durationFormatValidatorTest(): Unit {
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
        @Assert(": does not match the duration pattern must be a valid ISO 8601 duration", messages.iterator().next().getOrThrow().toString())
    }

    /**
     * Verifies that when strict validation is disabled (strict=false),
     * duration values matched by the relaxed pattern (LAX_REGEX) are accepted.
     * Example used: "+P1D" (explicit plus sign and days only) should be valid
     * with format assertions enabled and strictness turned off for "duration".
     */
    @TestCase
    public func durationFormatLaxRegexTest(): Unit {
        let laxValid = JsonValue.fromStr(##""+P1D""##)

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V201909)
        let schemaConfig = SchemaValidatorsConfig.builder().strict("duration", false).build()
        let validatorSchema = factory.getSchema(schemaData, schemaConfig)

        let messages = validatorSchema.validate(
            laxValid,
            OutputFormats.DEFAULT,
            {
                ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)
            }
        )
        @Assert(0, messages.size)
    }

    /**
     * Validates fractional seconds handling under both strict and lax modes.
     * - Lax mode (strict=false) should accept "PT1.5S".
     * - Strict mode (default strict=true) should reject the same input.
     * Format assertions are enabled in both runs to force reporting.
     */
    @TestCase
    public func durationFormatFractionalSecondsStrictVsLax(): Unit {
        let fractionalDurationValue = JsonValue.fromStr(##""PT1.5S""##)

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V201909)

        let laxConfig = SchemaValidatorsConfig.builder().strict("duration", false).build()
        let laxValidatorSchema = factory.getSchema(schemaData, laxConfig)
        let laxValidationMessages = laxValidatorSchema.validate(
            fractionalDurationValue,
            OutputFormats.DEFAULT,
            {
                ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)
            }
        )
        @Assert(0, laxValidationMessages.size)

        let strictValidatorSchema = factory.getSchema(schemaData)
        let strictValidationMessages = strictValidatorSchema.validate(
            fractionalDurationValue,
            OutputFormats.DEFAULT,
            {ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)}
        )
        @Assert(1, strictValidationMessages.size)
        @Assert(": does not match the duration pattern must be a valid ISO 8601 duration", strictValidationMessages.iterator().next().getOrThrow().toString())
    }

    /**
     * Ensures that negative durations are accepted by the relaxed pattern
     * when strict validation is disabled. Example used: "-P2D".
     * Format assertions are enabled to ensure the decision is reflected in the output.
     */
    @TestCase
    public func durationFormatNegativeLaxAccepted(): Unit {
        let negativeDurationValue = JsonValue.fromStr(##""-P2D""##)

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V201909)
        let laxConfig = SchemaValidatorsConfig.builder().strict("duration", false).build()
        let laxValidatorSchema = factory.getSchema(schemaData, laxConfig)
        let validationMessages = laxValidatorSchema.validate(
            negativeDurationValue,
            OutputFormats.DEFAULT,
            {
                ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)
            }
        )
        @Assert(0, validationMessages.size)
    }

    /**
     * Guards against inputs that end with only 'P' or only 'T'.
     * Such values must be rejected in both strict and lax modes.
     * The test asserts that a single error is reported for each case
     * with format assertions enabled, regardless of strictness.
     */
    @TestCase
    public func durationFormatGuardPTOnly(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V201909)

        let durationPOnly = JsonValue.fromStr(##""P""##)
        let durationTOnly = JsonValue.fromStr(##""T""##)

        let strictValidatorSchema = factory.getSchema(schemaData)
        let strictPMessages = strictValidatorSchema.validate(
            durationPOnly,
            OutputFormats.DEFAULT,
            {ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)}
        )
        let strictTMessages = strictValidatorSchema.validate(
            durationTOnly,
            OutputFormats.DEFAULT,
            {
                ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)
            }
        )
        @Assert(1, strictPMessages.size)
        @Assert(": does not match the duration pattern must be a valid ISO 8601 duration", strictPMessages.iterator().next().getOrThrow().toString())
        @Assert(1, strictTMessages.size)
        @Assert(": does not match the duration pattern must be a valid ISO 8601 duration", strictTMessages.iterator().next().getOrThrow().toString())

        let laxConfig = SchemaValidatorsConfig.builder().strict("duration", false).build()
        let laxValidatorSchema = factory.getSchema(schemaData, laxConfig)
        let laxPMessages = laxValidatorSchema.validate(
            durationPOnly,
            OutputFormats.DEFAULT,
            {ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)}
        )
        let laxTMessages = laxValidatorSchema.validate(
            durationTOnly,
            OutputFormats.DEFAULT,
            {ec: ExecutionContext, _: ValidationContext => ec.getExecutionConfig().setFormatAssertionsEnabled(true)}
        )
        @Assert(1, laxPMessages.size)
        @Assert(": does not match the duration pattern must be a valid ISO 8601 duration", laxPMessages.iterator().next().getOrThrow().toString())
        @Assert(1, laxTMessages.size)
        @Assert(": does not match the duration pattern must be a valid ISO 8601 duration", laxTMessages.iterator().next().getOrThrow().toString())
    }
}
