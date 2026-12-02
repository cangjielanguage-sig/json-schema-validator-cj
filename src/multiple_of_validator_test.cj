package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonNull
import std.collection.HashSet
import std.collection.Set
import std.math.numeric.Decimal

@Test
public class MultipleOfValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/multipleOf")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidIntegerMultiples(): Unit {
        let validator = createValidator(JsonInt(5))

        // Test values that are multiples of 5
        let validValues = [
            JsonInt(0), // 0 is a multiple of any number
            JsonInt(5), // 5 * 1
            JsonInt(10), // 5 * 2
            JsonInt(15), // 5 * 3
            JsonInt(-5), // 5 * -1
            JsonInt(-10), // 5 * -2
            JsonInt(100) // 5 * 20
        ]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidIntegerMultiples(): Unit {
        let validator = createValidator(JsonInt(5))

        // Test values that are not multiples of 5
        let invalidValues = [
            JsonInt(1), // 5 * 0.2
            JsonInt(2), // 5 * 0.4
            JsonInt(3), // 5 * 0.6
            JsonInt(4), // 5 * 0.8
            JsonInt(6), // 5 * 1.2
            JsonInt(7), // 5 * 1.4
            JsonInt(11), // 5 * 2.2
            JsonInt(-1), // 5 * -0.2
            JsonInt(-3) // 5 * -0.6
        ]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessage().contains("5"), true)
            }
        }
    }

    @TestCase
    public func testValidFloatMultiples(): Unit {
        let validator = createValidator(JsonFloat(2.5))

        // Test values that are multiples of 2.5
        let validValues = [
            JsonFloat(0.0), // 0 is a multiple of any number
            JsonFloat(2.5), // 2.5 * 1
            JsonFloat(5.0), // 2.5 * 2
            JsonFloat(7.5), // 2.5 * 3
            JsonFloat(10.0), // 2.5 * 4
            JsonFloat(-2.5), // 2.5 * -1
            JsonFloat(-5.0), // 2.5 * -2
            JsonFloat(25.0) // 2.5 * 10
        ]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidFloatMultiples(): Unit {
        let validator = createValidator(JsonFloat(2.5))

        // Test values that are not multiples of 2.5
        let invalidValues = [
            JsonFloat(1.0), // 2.5 * 0.4
            JsonFloat(2.0), // 2.5 * 0.8
            JsonFloat(3.0), // 2.5 * 1.2
            JsonFloat(4.0), // 2.5 * 1.6
            JsonFloat(6.0), // 2.5 * 2.4
            JsonFloat(8.0), // 2.5 * 3.2
            JsonFloat(-1.0), // 2.5 * -0.4
            JsonFloat(-3.0) // 2.5 * -1.2
        ]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessage().contains("2.5"), true)
            }
        }
    }

    @TestCase
    public func testStringNumberValues(): Unit {
        let validator = createValidator(JsonFloat(3.0))

        // Test string numbers (should be processed in loose mode)
        let stringNumbers = [
            JsonString("0"), // Valid (0 is multiple of any number)
            JsonString("3"), // Valid (3 * 1)
            JsonString("6"), // Valid (3 * 2)
            JsonString("9"), // Valid (3 * 3)
            JsonString("1"), // Invalid (3 * 0.333...)
            JsonString("2"), // Invalid (3 * 0.666...)
            JsonString("4"), // Invalid (3 * 1.333...)
            JsonString("5") // Invalid (3 * 1.666...)
        ]

        let expectedResults = [true, true, true, true, false, false, false, false]

        for (i in 0..stringNumbers.size) {
            let value = stringNumbers[i]
            let result = validate(validator, value)
            let isValid = result.size == 0
            @Assert(isValid, expectedResults[i])
        }
    }

    @TestCase
    public func testZeroDivisor(): Unit {
        // Test with zero divisor (should be ignored)
        let validator = createValidator(JsonInt(0))

        // Should accept any number since zero divisor is invalid
        let testValues = [
            JsonInt(0),
            JsonInt(1),
            JsonInt(5),
            JsonInt(-10),
            JsonFloat(3.14)
        ]

        for (value in testValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testNegativeDivisor(): Unit {
        let validator = createValidator(JsonInt(-4))

        // Test with negative divisor
        let validValues = [
            JsonInt(0), // 0 is multiple of any number
            JsonInt(-4), // -4 * 1
            JsonInt(-8), // -4 * 2
            JsonInt(4), // -4 * -1
            JsonInt(8), // -4 * -2
            JsonInt(12) // -4 * -3
        ]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }

        // Test invalid values
        let invalidValues = [
            JsonInt(1),
            JsonInt(2),
            JsonInt(3),
            JsonInt(5),
            JsonInt(6)
        ]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)
        }
    }

    @TestCase
    public func testDecimalPrecision(): Unit {
        let validator = createValidator(JsonFloat(0.1))

        // Test decimal precision with small divisor
        let validValues = [
            JsonFloat(0.0), // 0 is multiple of any number
            JsonFloat(0.1), // 0.1 * 1
            JsonFloat(0.2), // 0.1 * 2
            JsonFloat(0.3), // 0.1 * 3
            JsonFloat(1.0), // 0.1 * 10
            JsonFloat(1.1), // 0.1 * 11
            JsonFloat(-0.1), // 0.1 * -1
            JsonFloat(-0.2) // 0.1 * -2
        ]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }

        // Test invalid values with precision issues
        let invalidValues = [
            JsonFloat(0.05), // 0.1 * 0.5
            JsonFloat(0.15), // 0.1 * 1.5
            JsonFloat(0.25), // 0.1 * 2.5
            JsonFloat(1.05) // 0.1 * 10.5
        ]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)
        }
    }

    @TestCase
    public func testNonNumericValues(): Unit {
        let validator = createValidator(JsonInt(5))

        // Test non-numeric values (should be ignored)
        let nonNumericValues = [
            JsonString("hello"),
            JsonBool(true),
            JsonObject(),
            JsonArray(),
            JsonNull()
        ]

        for (value in nonNumericValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidSchemaNode(): Unit {
        // Test with invalid schema node (should be ignored)
        let validator = createValidator(JsonString("invalid"))

        // Should accept any number since schema is invalid
        let testValues = [
            JsonInt(0),
            JsonInt(1),
            JsonInt(5),
            JsonFloat(3.14)
        ]

        for (value in testValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testLargeNumbers(): Unit {
        let validator = createValidator(JsonInt(1000000))

        // Test with large divisor
        let validValues = [
            JsonInt(0), // 0 is multiple of any number
            JsonInt(1000000), // 1000000 * 1
            JsonInt(2000000), // 1000000 * 2
            JsonInt(5000000), // 1000000 * 5
            JsonInt(-1000000), // 1000000 * -1
            JsonInt(-2000000) // 1000000 * -2
        ]

        for (value in validValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }

        // Test invalid large numbers
        let invalidValues = [
            JsonInt(1),
            JsonInt(999999),
            JsonInt(1000001),
            JsonInt(1500000)
        ]

        for (value in invalidValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1)
        }
    }

    @TestCase
    public func testWalkWithValidationEnabled(): Unit {
        let validator = createValidator(JsonInt(5))
        let input = JsonInt(10)
        let rootNode = JsonInt(10)

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, true)
        let result = executionContext.getValidationErrors()
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testWalkWithValidationDisabled(): Unit {
        let validator = createValidator(JsonInt(5))
        let input = JsonInt(10)
        let rootNode = JsonInt(10)

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, false)
        let result = executionContext.getValidationErrors()
        @Assert(result.size, 0) // Should return empty set when validation is disabled
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        // Test the factory method creates a valid validator
        let schemaNode = JsonInt(7)
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = MultipleOfValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )

        @Assert(validator is MultipleOfValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = MultipleOfValidator.VALIDATOR_KEYWORD
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.MULTIPLE_OF)
    }

    @TestCase
    public func testMessageArguments(): Unit {
        let validator = createValidator(JsonInt(5))
        let invalidValue = JsonInt(7)

        let result = validate(validator, invalidValue)
        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            let arguments = message.getArguments().getOrThrow()
            @Assert(arguments.size, 1)
        }
    }

    @TestCase
    public func testInstanceLocationInMessage(): Unit {
        let validator = createValidator(JsonInt(3))
        let invalidValue = JsonInt(4)
        let customLocation = JsonNodePath.fromString("/test/path", PathType.JsonPointer)

        let executionContext = ExecutionContext()
        let rootNode = JsonInt(4)
        validator.validate(executionContext, invalidValue, rootNode, customLocation)
        let result = executionContext.getValidationErrors()

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getInstanceLocation().getOrThrow().toString(), customLocation.toString())
        }
    }

    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        let rootNode = JsonInt(0)
        validator.validate(executionContext, node, rootNode, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
    }

    private func createValidator(schemaNode: JsonValue): MultipleOfValidator {
        let metaSchema = JsonMetaSchemaBuilder("http://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MultipleOfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MULTIPLE_OF),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )
    }
}
