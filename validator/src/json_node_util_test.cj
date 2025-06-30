package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonFloat
import stdx.encoding.json.JsonBool
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonArray

@Test
public class JsonNodeUtilTest {
    @TestCase
    public func testIsNumberWithStrictValidation(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test integer values
        let intValue = JsonInt(42)
        @Assert(JsonNodeUtil.isNumber(intValue, config), true)

        // Test float values
        let floatValue = JsonFloat(3.14)
        @Assert(JsonNodeUtil.isNumber(floatValue, config), true)

        // Test non-number values (should return false with strict validation)
        let stringValue = JsonString("42")
        @Assert(JsonNodeUtil.isNumber(stringValue, config), false)

        let boolValue = JsonBool(true)
        @Assert(JsonNodeUtil.isNumber(boolValue, config), false)

        let objectValue = JsonObject()
        @Assert(JsonNodeUtil.isNumber(objectValue, config), false)

        let arrayValue = JsonArray()
        @Assert(JsonNodeUtil.isNumber(arrayValue, config), false)
    }

    @TestCase
    public func testIsNumberWithLooseValidation(): Unit {
        // Create a config with loose type validation enabled
        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()

        // Test numeric strings (should return true with loose validation)
        let numericString = JsonString("42")
        @Assert(JsonNodeUtil.isNumber(numericString, config), true)

        let floatString = JsonString("3.14")
        @Assert(JsonNodeUtil.isNumber(floatString, config), true)

        let negativeString = JsonString("-42")
        @Assert(JsonNodeUtil.isNumber(negativeString, config), true)

        let scientificString = JsonString("1.23e10")
        @Assert(JsonNodeUtil.isNumber(scientificString, config), true)

        // Test non-numeric strings (should still return false)
        let nonNumericString = JsonString("hello")
        @Assert(JsonNodeUtil.isNumber(nonNumericString, config), false)

        let emptyString = JsonString("")
        @Assert(JsonNodeUtil.isNumber(emptyString, config), false)
    }

    @TestCase
    public func testIsNumberEdgeCases(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test with zero values
        let zeroInt = JsonInt(0)
        @Assert(JsonNodeUtil.isNumber(zeroInt, config), true)

        let zeroFloat = JsonFloat(0.0)
        @Assert(JsonNodeUtil.isNumber(zeroFloat, config), true)

        // Test with negative values
        let negativeInt = JsonInt(-42)
        @Assert(JsonNodeUtil.isNumber(negativeInt, config), true)

        let negativeFloat = JsonFloat(-3.14)
        @Assert(JsonNodeUtil.isNumber(negativeFloat, config), true)

        // Test with large values
        let largeInt = JsonInt(9223372036854775807) // Max Int64
        @Assert(JsonNodeUtil.isNumber(largeInt, config), true)

        let largeFloat = JsonFloat(1.7976931348623157e308) // Max Float64
        @Assert(JsonNodeUtil.isNumber(largeFloat, config), true)

        // Test with null value
        let nullValue = JsonValue.fromStr("null")
        @Assert(JsonNodeUtil.isNumber(nullValue, config), false)
    }

    @TestCase
    public func testIsNumberWithComplexJsonValues(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test with JSON parsed from strings
        let jsonWithNumbers = JsonValue.fromStr("{\"int\": 42, \"float\": 3.14, \"string\": \"hello\"}")

        if (let Some(intField) <- jsonWithNumbers.asObject().get("int")) {
            @Assert(JsonNodeUtil.isNumber(intField, config), true)
        } else {
            @Assert(false, true) // Should not reach here
        }

        if (let Some(floatField) <- jsonWithNumbers.asObject().get("float")) {
            @Assert(JsonNodeUtil.isNumber(floatField, config), true)
        } else {
            @Assert(false, true) // Should not reach here
        }

        if (let Some(stringField) <- jsonWithNumbers.asObject().get("string")) {
            @Assert(JsonNodeUtil.isNumber(stringField, config), false)
        } else {
            @Assert(false, true) // Should not reach here
        }
    }

    @TestCase
    public func testIsNumberWithDifferentConfigs(): Unit {
        // Test that the method works with different config instances
        let config1 = SchemaValidatorsConfig.builder().build()
        let config2 = SchemaValidatorsConfig.builder().build()

        let intValue = JsonInt(42)
        let floatValue = JsonFloat(3.14)
        let stringValue = JsonString("42")

        // Both configs should behave the same way
        @Assert(JsonNodeUtil.isNumber(intValue, config1), JsonNodeUtil.isNumber(intValue, config2))
        @Assert(JsonNodeUtil.isNumber(floatValue, config1), JsonNodeUtil.isNumber(floatValue, config2))
        @Assert(JsonNodeUtil.isNumber(stringValue, config1), JsonNodeUtil.isNumber(stringValue, config2))
    }

    @TestCase
    public func testIsNumberWithStringCheckerIntegration(): Unit {
        let strictConfig = SchemaValidatorsConfig.builder().build()
        let looseConfig = SchemaValidatorsConfig.builder().typeLoose(true).build()

        // Test various string formats that StringChecker.isNumeric would handle
        let validNumericStrings = [
            "42",
            "3.14",
            "-42",
            "-3.14",
            "+42",
            "+3.14",
            "0",
            "0.0",
            "1.23e10",
            "1.23E-10",
            "1.23e+10"
        ]

        for (numericString in validNumericStrings) {
            let jsonString = JsonString(numericString)
            // With strict validation, these should all return false
            @Assert(JsonNodeUtil.isNumber(jsonString, strictConfig), false)
            // With loose validation, these should all return true
            @Assert(JsonNodeUtil.isNumber(jsonString, looseConfig), true)
        }

        let invalidNumericStrings = [
            "hello",
            "42abc",
            "abc42",
            "3.14.15",
            "e10",
            "1.23e",
            "1.23e+",
            "1.23e-"
        ]

        for (nonNumericString in invalidNumericStrings) {
            let jsonString = JsonString(nonNumericString)
            // Both strict and loose validation should return false for invalid strings
            @Assert(JsonNodeUtil.isNumber(jsonString, strictConfig), false)
            @Assert(JsonNodeUtil.isNumber(jsonString, looseConfig), false)
        }
    }

    @TestCase
    public func testIsNumberComparisonBetweenStrictAndLoose(): Unit {
        let strictConfig = SchemaValidatorsConfig.builder().build()
        let looseConfig = SchemaValidatorsConfig.builder().typeLoose(true).build()

        // Native JSON numbers should work the same in both modes
        let intValue = JsonInt(42)
        let floatValue = JsonFloat(3.14)

        @Assert(JsonNodeUtil.isNumber(intValue, strictConfig), true)
        @Assert(JsonNodeUtil.isNumber(intValue, looseConfig), true)
        @Assert(JsonNodeUtil.isNumber(floatValue, strictConfig), true)
        @Assert(JsonNodeUtil.isNumber(floatValue, looseConfig), true)

        // String numbers should behave differently
        let stringNumber = JsonString("42")
        @Assert(JsonNodeUtil.isNumber(stringNumber, strictConfig), false)
        @Assert(JsonNodeUtil.isNumber(stringNumber, looseConfig), true)

        // Non-numeric strings should behave the same (both false)
        let nonNumericString = JsonString("hello")
        @Assert(JsonNodeUtil.isNumber(nonNumericString, strictConfig), false)
        @Assert(JsonNodeUtil.isNumber(nonNumericString, looseConfig), false)
    }
}
