package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonBool
import std.collection.HashSet
import std.collection.Set

@Test
public class MinItemsValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/minItems")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidArraySizes(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test arrays with sufficient items
        let validArrays = [
            createArray(["item1", "item2", "item3"]), // Exactly 3 items
            createArray(["item1", "item2", "item3", "item4"]), // More than 3 items
            createArray(["item1", "item2", "item3", "item4", "item5"]) // Many items
        ]

        for (array in validArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidArraySizes(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test arrays with insufficient items
        let invalidArrays = [
            createArray([]), // Empty array
            createArray(["item1"]), // 1 item
            createArray(["item1", "item2"]) // 2 items
        ]

        for (array in invalidArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessage().contains("3"), true)
                @Assert(message.getMessage().contains(array.size().toString()), true)
            }
        }
    }

    @TestCase
    public func testZeroMinItems(): Unit {
        let validator = createValidator(JsonInt(0))

        // With minItems=0, all arrays should be valid
        let testArrays = [
            createArray([]), // Empty array
            createArray(["item1"]), // 1 item
            createArray(["item1", "item2", "item3"]) // Multiple items
        ]

        for (array in testArrays) {
            let result = validate(validator, array)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testLargeMinItems(): Unit {
        let validator = createValidator(JsonInt(1000))

        // Test with large minimum requirement
        let smallArray = createArray(Array<String>(10) {i => "item${i}"})
        let largeArray = createArray(Array<String>(1001) {i => "item${i}"})

        @Assert(validate(validator, smallArray).size, 1)
        @Assert(validate(validator, largeArray).size, 0)
    }

    @TestCase
    public func testNonArrayValues(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test non-array values (should be ignored in strict mode)
        let nonArrayValues = [
            JsonString("hello"),
            JsonInt(42),
            JsonBool(true),
            JsonObject(),
            JsonValue.fromStr("null")
        ]

        for (value in nonArrayValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testTypeLooseMode(): Unit {
        // Create validator with type-loose configuration
        let validator = createValidatorWithTypeLoose(JsonInt(2))

        // In type-loose mode, non-arrays are treated as having 1 item
        let nonArrayValues = [
            JsonString("hello"),
            JsonInt(42),
            JsonBool(true),
            JsonObject(),
            JsonValue.fromStr("null")
        ]

        for (value in nonArrayValues) {
            let result = validate(validator, value)
            @Assert(result.size, 1) // Should fail because minItems=2 > 1
        }

        // Arrays should still work normally
        let validArray = createArray(["item1", "item2", "item3"])
        @Assert(validate(validator, validArray).size, 0)

        let invalidArray = createArray(["item1"])
        @Assert(validate(validator, invalidArray).size, 1)
    }

    @TestCase
    public func testTypeLooseModeWithMinItemsOne(): Unit {
        // Test type-loose mode with minItems=1
        let validator = createValidatorWithTypeLoose(JsonInt(1))

        // Non-arrays should be valid when minItems=1
        let nonArrayValues = [
            JsonString("hello"),
            JsonInt(42),
            JsonBool(true),
            JsonObject(),
            JsonValue.fromStr("null")
        ]

        for (value in nonArrayValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0) // Should be valid because minItems=1
        }
    }

    @TestCase
    public func testTypeLooseModeWithMinItemsZero(): Unit {
        // Test type-loose mode with minItems=0
        let validator = createValidatorWithTypeLoose(JsonInt(0))

        // Non-arrays should be valid when minItems=0
        let nonArrayValues = [
            JsonString("hello"),
            JsonInt(42),
            JsonBool(true),
            JsonObject(),
            JsonValue.fromStr("null")
        ]

        for (value in nonArrayValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0) // Should be valid because minItems=0
        }
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        let validator = createValidator(JsonInt(5))
        let invalidArray = createArray(["item1", "item2"]) // Only 2 items
        let result = validate(validator, invalidArray)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            // Test message content
            let messageText = message.getMessage()
            @Assert(messageText == ": must have at least 5 items but found 2")

            // Test message properties
            let size = if (let Some(instanceNode) <- message.getInstanceNode()) {
                (instanceNode as JsonArray)?.size() ?? 0
            } else {
                0
            }
            @Assert(size, invalidArray.size())
            @Assert((message.getSchemaNode().tryAsInt() ?? 0), JsonInt(5).getValue())
        } else {
            @Fail("Expected validation message not found")
        }
    }

    @TestCase
    public func testConstructorWithNonIntegerSchema(): Unit {
        // Test that constructor handles non-integer schema nodes gracefully
        let nonIntegerSchema = JsonString("not a number")

        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        // Should not throw, but should default to 0
        let validator = MinItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_ITEMS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            nonIntegerSchema,
            Option.None,
            validationContext
        )

        // With minItems=0, all arrays should be valid
        let testArray = createArray(["item1"])
        @Assert(validate(validator, testArray).size, 0)
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        let schemaNode = JsonInt(3)
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = MinItemsValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        @Assert(validator is MinItemsValidator, true)

        // Test that the created validator works correctly
        let smallArray = createArray(["item1", "item2"])
        let result = validate(validator, smallArray)
        @Assert(result.size, 1)
    }

    @TestCase
    public func testEdgeCases(): Unit {
        // Test with negative minItems (should default to 0)
        let negativeValidator = createValidator(JsonInt(-5))
        let testArray = createArray(["item1"])
        @Assert(validate(negativeValidator, testArray).size, 0)

        // Test with very large minItems
        let largeValidator = createValidator(JsonInt(100000))
        let largeArray = createArray(Array<String>(100001) {i => "item${i}"})
        @Assert(validate(largeValidator, largeArray).size, 0)

        let smallArray = createArray(["item1"])
        @Assert(validate(largeValidator, smallArray).size, 1)
    }

    @TestCase
    public func testArrayWithMixedTypes(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test arrays with mixed content types
        let mixedArray = JsonArray()
        mixedArray.add(JsonString("string"))
        mixedArray.add(JsonInt(42))
        mixedArray.add(JsonBool(true))
        mixedArray.add(JsonObject())

        @Assert(validate(validator, mixedArray).size, 0) // 4 items, valid

        let smallMixedArray = JsonArray()
        smallMixedArray.add(JsonString("string"))
        smallMixedArray.add(JsonInt(42))

        @Assert(validate(validator, smallMixedArray).size, 1) // 2 items, invalid
    }

    @TestCase
    public func testNestedArrays(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test nested array structures
        let nestedArray = JsonArray()
        nestedArray.add(JsonString("item1"))
        nestedArray.add(JsonArray()) // Empty nested array
        nestedArray.add(JsonArray()) // Another empty nested array

        @Assert(validate(validator, nestedArray).size, 0) // 3 items, valid

        let smallNestedArray = JsonArray()
        smallNestedArray.add(JsonString("item1"))
        smallNestedArray.add(JsonArray()) // Nested array

        @Assert(validate(validator, smallNestedArray).size, 0) // 2 items, valid

        let tinyNestedArray = JsonArray()
        tinyNestedArray.add(JsonString("item1"))

        @Assert(validate(validator, tinyNestedArray).size, 1) // 1 item, invalid
    }

    @TestCase
    public func testBoundaryValues(): Unit {
        // Test boundary values around the threshold
        let validator = createValidator(JsonInt(2))

        // Test values around the boundary
        let emptyArray = createArray([])
        @Assert(validate(validator, emptyArray).size, 1) // 0 items, invalid

        let oneItemArray = createArray(["item1"])
        @Assert(validate(validator, oneItemArray).size, 1) // 1 item, invalid

        let twoItemArray = createArray(["item1", "item2"])
        @Assert(validate(validator, twoItemArray).size, 0) // 2 items, valid

        let threeItemArray = createArray(["item1", "item2", "item3"])
        @Assert(validate(validator, threeItemArray).size, 0) // 3 items, valid
    }

    @TestCase
    public func testDifferentMinItemsValues(): Unit {
        // Test various minItems values
        let testCases = [
            (JsonInt(0), 0, 0), // minItems=0, array size=0, expected errors=0
            (JsonInt(0), 1, 0), // minItems=0, array size=1, expected errors=0
            (JsonInt(1), 0, 1), // minItems=1, array size=0, expected errors=1
            (JsonInt(1), 1, 0), // minItems=1, array size=1, expected errors=0
            (JsonInt(1), 2, 0), // minItems=1, array size=2, expected errors=0
            (JsonInt(5), 3, 1), // minItems=5, array size=3, expected errors=1
            (JsonInt(5), 5, 0), // minItems=5, array size=5, expected errors=0
            (JsonInt(5), 10, 0) // minItems=5, array size=10, expected errors=0
        ]

        for ((minItems, arraySize, expectedErrors) in testCases) {
            let validator = createValidator(minItems)
            let testArray = createArray(Array<String>(arraySize) {i => "item${i}"})
            let result = validate(validator, testArray)
            @Assert(result.size, expectedErrors)
        }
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

    private func createValidator(schemaNode: JsonValue): MinItemsValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MinItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_ITEMS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }

    private func createValidatorWithTypeLoose(schemaNode: JsonValue): MinItemsValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MinItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_ITEMS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }

    private func createArray(items: Array<String>): JsonArray {
        let array = JsonArray()
        for (item in items) {
            array.add(JsonString(item))
        }
        return array
    }
}
