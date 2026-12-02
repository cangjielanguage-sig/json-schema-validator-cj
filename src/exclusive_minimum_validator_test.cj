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
public class ExclusiveMinimumValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/exclusiveMinimum")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidIntegerValues(): Unit {
        let validator = createValidator(JsonInt(10))

        // Test values above exclusive minimum
        let validValues = [JsonInt(11), JsonInt(15), JsonInt(100)]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidIntegerValues(): Unit {
        let validator = createValidator(JsonInt(10))

        // Test values equal to or below exclusive minimum
        let invalidValues = [JsonInt(10), JsonInt(9), JsonInt(0), JsonInt(-5)]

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

        // Test values above exclusive minimum
        let validValues = [JsonFloat(10.6), JsonFloat(15.0), JsonFloat(100.0)]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidFloatValues(): Unit {
        let validator = createValidator(JsonFloat(10.5))

        // Test values equal to or below exclusive minimum
        let invalidValues = [JsonFloat(10.5), JsonFloat(10.4), JsonFloat(0.0), JsonFloat(-5.5)]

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
            JsonString("10.6"), // Valid
            JsonString("10.5"), // Invalid (equal)
            JsonString("10.4"), // Invalid (below)
            JsonString("15.0"), // Valid
            JsonString("-5.5") // Invalid (below)
        ]

        let expectedResults = [true, false, false, true, false] // true = valid, false = invalid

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
        @Assert(validate(zeroValidator, JsonInt(-1)).size, 1)
        @Assert(validate(zeroValidator, JsonInt(0)).size, 1) // Invalid (equal)
        @Assert(validate(zeroValidator, JsonInt(1)).size, 0)

        // Test with negative threshold
        let negativeValidator = createValidator(JsonInt(-5))
        @Assert(validate(negativeValidator, JsonInt(-6)).size, 1)
        @Assert(validate(negativeValidator, JsonInt(-5)).size, 1) // Invalid (equal)
        @Assert(validate(negativeValidator, JsonInt(-4)).size, 0)

        // Test with large numbers
        let largeValidator = createValidator(JsonInt(9223372036854775806)) // Near Max Int64
        @Assert(validate(largeValidator, JsonInt(9223372036854775805)).size, 1)
        @Assert(validate(largeValidator, JsonInt(9223372036854775806)).size, 1) // Invalid (equal)
        @Assert(validate(largeValidator, JsonInt(9223372036854775807)).size, 0)
    }

    @TestCase
    public func testFloatPrecision(): Unit {
        let validator = createValidator(JsonFloat(10.0))

        // Test floating point precision edge cases
        let precisionTests = [
            (JsonFloat(9.999999999999999), 1), // Very close but below
            (JsonFloat(10.0), 1), // Exactly equal (invalid for exclusive minimum)
            (JsonFloat(10.000000000000001), 0) // Very close but above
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
        @Assert(validate(intValidator, JsonFloat(9.9)).size, 1)
        @Assert(validate(intValidator, JsonFloat(10.0)).size, 1) // Invalid (equal)
        @Assert(validate(intValidator, JsonFloat(10.1)).size, 0)

        // Test float schema with integer values
        let floatValidator = createValidator(JsonFloat(10.5))
        @Assert(validate(floatValidator, JsonInt(10)).size, 1)
        @Assert(validate(floatValidator, JsonInt(11)).size, 0)
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        let validator = createValidator(JsonInt(100))
        let invalidValue = JsonInt(50)
        let result = validate(validator, invalidValue)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            // Test message content
            let messageText = message.getMessage()
            @Assert(messageText == ": must have an exclusive minimum value of 100")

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

        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory
            .builder()
            .defaultMetaSchemaIri("https://json-schema.org/draft/2020-12/schema")
            .metaSchema(metaSchema)
            .build()
        // cjlint-ignore -end !G.OTH.03
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        @AssertThrows[JsonSchemaException]({
            let validator = ExclusiveMinimumValidator(
                ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.EXCLUSIVE_MINIMUM),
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
        let jsonSchemaFactory = JsonSchemaFactory
            .builder()
            .defaultMetaSchemaIri("https://json-schema.org/draft/2020-12/schema")
            .metaSchema(metaSchema)
            .build()
        // cjlint-ignore -end !G.OTH.03
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = ExclusiveMinimumValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        @Assert(validator is ExclusiveMinimumValidator, true)

        // Test that the created validator works correctly
        let result = validate(validator, JsonInt(40))
        @Assert(result.size, 1)
    }

    @TestCase
    public func testThresholdPredicateLogic(): Unit {
        // Test the thresholdPredicate method logic
        let validator = createValidator(JsonInt(10))

        // Test with different Ordering values
        // For exclusive minimum: EQ and LT should trigger validation error
        // GT should not trigger error

        // This test verifies the behavior through actual validation
        @Assert(validate(validator, JsonInt(10)).size, 1) // EQ case - should be invalid
        @Assert(validate(validator, JsonInt(9)).size, 1) // LT case - should be invalid
        @Assert(validate(validator, JsonInt(11)).size, 0) // GT case - should be valid
    }

    @TestCase
    public func testNegativeThresholds(): Unit {
        // Test with negative thresholds
        let validator = createValidator(JsonInt(-10))

        @Assert(validate(validator, JsonInt(-11)).size, 1)
        @Assert(validate(validator, JsonInt(-10)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonInt(-9)).size, 0)
        @Assert(validate(validator, JsonInt(0)).size, 0)
        @Assert(validate(validator, JsonInt(10)).size, 0)
    }

    @TestCase
    public func testFloatNegativeThresholds(): Unit {
        // Test with negative float thresholds
        let validator = createValidator(JsonFloat(-5.5))

        @Assert(validate(validator, JsonFloat(-5.6)).size, 1)
        @Assert(validate(validator, JsonFloat(-5.5)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonFloat(-5.4)).size, 0)
        @Assert(validate(validator, JsonFloat(0.0)).size, 0)
        @Assert(validate(validator, JsonFloat(5.5)).size, 0)
    }

    @TestCase
    public func testBoundaryValues(): Unit {
        // Test boundary values around the threshold
        let validator = createValidator(JsonInt(0))

        // Test values around zero
        @Assert(validate(validator, JsonInt(-1)).size, 1)
        @Assert(validate(validator, JsonInt(0)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonInt(1)).size, 0)

        // Test with float values around zero
        @Assert(validate(validator, JsonFloat(-0.1)).size, 1)
        @Assert(validate(validator, JsonFloat(0.0)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonFloat(0.1)).size, 0)
    }

    @TestCase
    public func testLargeNumberComparisons(): Unit {
        // Test with very large numbers
        let largeThreshold = JsonInt(1000000000)
        let validator = createValidator(largeThreshold)

        @Assert(validate(validator, JsonInt(999999999)).size, 1)
        @Assert(validate(validator, JsonInt(1000000000)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonInt(1000000001)).size, 0)

        // Test with float values
        @Assert(validate(validator, JsonFloat(999999999.9)).size, 1)
        @Assert(validate(validator, JsonFloat(1000000000.0)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonFloat(1000000000.1)).size, 0)
    }

    @TestCase
    public func testSmallDecimalPrecision(): Unit {
        // Test with small decimal values
        let validator = createValidator(JsonFloat(0.001))

        @Assert(validate(validator, JsonFloat(0.0009)).size, 1)
        @Assert(validate(validator, JsonFloat(0.001)).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonFloat(0.0011)).size, 0)

        // Test with string representations
        @Assert(validate(validator, JsonString("0.0009")).size, 1)
        @Assert(validate(validator, JsonString("0.001")).size, 1) // Invalid (equal)
        @Assert(validate(validator, JsonString("0.0011")).size, 0)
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

    private func createValidator(schemaNode: JsonValue): ExclusiveMinimumValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory
            .builder()
            .defaultMetaSchemaIri("https://json-schema.org/draft/2020-12/schema")
            .metaSchema(metaSchema)
            .build()
        // cjlint-ignore -end !G.OTH.03
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return ExclusiveMinimumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.EXCLUSIVE_MINIMUM),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }
}
