package jsonschemavalidator

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonBool
import std.collection.HashSet
import std.collection.Set

@Test
public class ExclusiveMaximumValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/exclusiveMaximum")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidIntegerValues(): Unit {
        let validator = createValidator(JsonInt(10))

        // Test values below exclusive maximum
        let validValues = [JsonInt(9), JsonInt(0), JsonInt(-5), JsonInt(9)]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidIntegerValues(): Unit {
        let validator = createValidator(JsonInt(10))

        // Test values equal to or above exclusive maximum
        let invalidValues = [JsonInt(10), JsonInt(11), JsonInt(100)]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessage().contains("10"), true)
            }
        }
    }

    @TestCase
    public func testValidFloatValues(): Unit {
        let validator = createValidator(JsonFloat(10.5))

        // Test values below exclusive maximum
        let validValues = [JsonFloat(10.4), JsonFloat(0.0), JsonFloat(-5.5), JsonFloat(10.499999)]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidFloatValues(): Unit {
        let validator = createValidator(JsonFloat(10.5))

        // Test values equal to or above exclusive maximum
        let invalidValues = [JsonFloat(10.5), JsonFloat(10.6), JsonFloat(100.0)]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessage().contains("10.5"), true)
            }
        }
    }

    @TestCase
    public func testStringNumberValues(): Unit {
        let validator = createValidator(JsonFloat(10.5))

        // Test string numbers (should be processed in loose mode)
        let stringNumbers = [
            JsonString("10.4"), // Valid
            JsonString("10.5"), // Invalid (equal)
            JsonString("10.6"), // Invalid (above)
            JsonString("0"), // Valid
            JsonString("-5.5") // Valid
        ]

        let expectedResults = [true, false, false, true, true] // true = valid, false = invalid

        for (i in 0..stringNumbers.size) {
            let value = stringNumbers[i]
            let expectedValid = expectedResults[i]
            let result = validate(validator, value)

            if (expectedValid) {
                @Assert(result.size, 0)
            } else {
                @Assert(result.size, 1)
            }
        }
    }

    @TestCase
    public func testNonNumericValues(): Unit {
        let validator = createValidator(JsonInt(10))

        // Test non-numeric values (should be ignored)
        let nonNumericValues = [
            JsonString("hello"),
            JsonString(""),
            JsonBool(true),
            JsonBool(false),
            JsonObject(),
            JsonArray(),
            JsonValue.fromStr("null")
        ]

        for (value in nonNumericValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testEdgeCases(): Unit {
        // Test with zero threshold
        let zeroValidator = createValidator(JsonInt(0))
        @Assert(validate(zeroValidator, JsonInt(-1)).size, 0)
        @Assert(validate(zeroValidator, JsonInt(0)).size, 1)
        @Assert(validate(zeroValidator, JsonInt(1)).size, 1)

        // Test with negative threshold
        let negativeValidator = createValidator(JsonInt(-5))
        @Assert(validate(negativeValidator, JsonInt(-6)).size, 0)
        @Assert(validate(negativeValidator, JsonInt(-5)).size, 1)
        @Assert(validate(negativeValidator, JsonInt(-4)).size, 1)

        // Test with large numbers
        let largeValidator = createValidator(JsonInt(9223372036854775807)) // Max Int64
        @Assert(validate(largeValidator, JsonInt(9223372036854775806)).size, 0)
        @Assert(validate(largeValidator, JsonInt(9223372036854775807)).size, 1)
    }

    @TestCase
    public func testFloatPrecision(): Unit {
        let validator = createValidator(JsonFloat(10.0))

        // Test floating point precision edge cases
        let precisionTests = [
            (JsonFloat(9.999999999999999), 0), // Very close but below
            (JsonFloat(10.0), 1), // Exactly equal
            (JsonFloat(10.000000000000001), 1) // Very close but above
        ]

        for ((value, expectedErrors) in precisionTests) {
            let result = validate(validator, value)
            @Assert(result.size, expectedErrors)
        }
    }

    @TestCase
    public func testMixedTypeComparisons(): Unit {
        // Test integer schema with float values
        let intValidator = createValidator(JsonInt(10))
        @Assert(validate(intValidator, JsonFloat(9.9)).size, 0)
        @Assert(validate(intValidator, JsonFloat(10.0)).size, 1)
        @Assert(validate(intValidator, JsonFloat(10.1)).size, 1)

        // Test float schema with integer values
        let floatValidator = createValidator(JsonFloat(10.5))
        @Assert(validate(floatValidator, JsonInt(10)).size, 0)
        @Assert(validate(floatValidator, JsonInt(11)).size, 1)
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        let validator = createValidator(JsonInt(100))
        let invalidValue = JsonInt(150)
        let result = validate(validator, invalidValue)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            // Test message content
            let messageText = message.getMessage()
            @Assert(messageText == ": must have an exclusive maximum value of 100")

            // Test message properties
            @Assert((message.getInstanceNode().tryAsInt() ?? 0), invalidValue.getValue())
            @Assert((message.getSchemaNode().tryAsInt() ?? 0), JsonInt(100).getValue())
        } else {
            @Fail("Expected validation message not found")
        }
    }

    @TestCase
    public func testConstructorValidation(): Unit {
        // Test that constructor validates schema node is a number
        let nonNumericSchema = JsonString("not a number")

        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        @AssertThrows[JsonSchemaException]({
            let validator = ExclusiveMaximumValidator(
                ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.EXCLUSIVE_MAXIMUM),
                TEST_SCHEMA_LOCATION,
                TEST_EVALUATION_PATH,
                nonNumericSchema,
                Option.None,
                validationContext
            )
           })
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        let schemaNode = JsonInt(50)
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = ExclusiveMaximumValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        @Assert(validator is ExclusiveMaximumValidator, true)

        // Test that the created validator works correctly
        let result = validate(validator, JsonInt(60))
        @Assert(result.size, 1)
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        validator.validate(
            executionContext,
            node,
            node,
            TEST_INSTANCE_LOCATION
        )
        return executionContext.getValidationErrors()
    }

    private func createValidator(schemaNode: JsonValue): ExclusiveMaximumValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return ExclusiveMaximumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.EXCLUSIVE_MAXIMUM),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }
}
