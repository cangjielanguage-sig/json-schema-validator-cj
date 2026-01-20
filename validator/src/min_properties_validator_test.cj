package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonFloat
import stdx.encoding.json.JsonString
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonBool
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.HashSet
import std.collection.Set

@Test
public class MinPropertiesValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/minProperties")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidObjectSizes(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test objects with sufficient property counts
        let validObjects = [
            createObject([("prop1", "value1"), ("prop2", "value2")]), // Exactly 2 properties
            createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")]), // 3 properties
            createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3"), ("prop4", "value4")]) // 4 properties
        ]

        for (obj in validObjects) {
            let result = validate(validator, obj)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidObjectSizes(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test objects with insufficient property counts
        let invalidObjects = [
            createObject([]), // 0 properties
            createObject([("prop1", "value1")]), // 1 property
            createObject([("prop1", "value1"), ("prop2", "value2")]) // 2 properties
        ]

        for (obj in invalidObjects) {
            let result = validate(validator, obj)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessageKey(), "minProperties")
                @Assert(message.getType(), "minProperties")
            }
        }
    }

    @TestCase
    public func testZeroMinProperties(): Unit {
        let validator = createValidator(JsonInt(0))

        // With minProperties=0, all objects should be valid
        let emptyObject = createObject([])
        let nonEmptyObject = createObject([("prop1", "value1")])
        let largeObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")])

        @Assert(validate(validator, emptyObject).size, 0)
        @Assert(validate(validator, nonEmptyObject).size, 0)
        @Assert(validate(validator, largeObject).size, 0)
    }

    @TestCase
    public func testLargeMinProperties(): Unit {
        let validator = createValidator(JsonFloat(1000.5))

        // Test with large minimum requirement
        let smallObject = createObject(Array<(String, String)>(999) {i => ("prop${i}", "value${i}")})
        let largeObject = createObject(Array<(String, String)>(1001) {i => ("prop${i}", "value${i}")})

        @Assert(validate(validator, smallObject).size, 1)
        @Assert(validate(validator, largeObject).size, 0)
    }

    @TestCase
    public func testNonObjectValues(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test non-object values (should be ignored)
        let nonObjectValues = [
            JsonString("hello"),
            JsonInt(42),
            JsonBool(true),
            JsonArray(),
            JsonValue.fromStr("null")
        ]

        for (value in nonObjectValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        let validator = createValidator(JsonInt(3))
        let invalidObject = createObject([("prop1", "value1"), ("prop2", "value2")]) // Only 2 properties
        let result = validate(validator, invalidObject)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            // Test message properties
            @Assert(message.getInstanceLocation()?.toString() ?? "", TEST_INSTANCE_LOCATION.toString())
            @Assert(message.getInstanceNode()?.toJsonString() ?? "", invalidObject.toJsonString())
            @Assert(message.getMessageKey(), "minProperties")
            @Assert(message.getType(), "minProperties")

            // Test arguments (should contain actual count and min count)
            if (let Some(args) <- message.getArguments()) {
                @Assert(args.size, 2)
                @Assert(args[0].toString(), "2") // Actual property count
                @Assert(args[1].toString(), "3") // Minimum required count
            }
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
        let validator = MinPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_PROPERTIES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            nonIntegerSchema,
            Option.None,
            validationContext
        )

        // With minProperties=0, all objects should be valid
        let testObject = createObject([("prop1", "value1")])
        @Assert(validate(validator, testObject).size, 0)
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

        let validator = MinPropertiesValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        @Assert(validator is MinPropertiesValidator, true)

        // Test that the created validator works correctly
        let smallObject = createObject([("prop1", "value1"), ("prop2", "value2")])
        let result = validate(validator, smallObject)
        @Assert(result.size, 1)
    }

    @TestCase
    public func testEdgeCases(): Unit {
        // Test with negative minProperties (should default to 0)
        let negativeValidator = createValidator(JsonInt(-5))
        let testObject = createObject([("prop1", "value1")])
        @Assert(validate(negativeValidator, testObject).size, 0)

        // Test with very large minProperties
        let largeValidator = createValidator(JsonInt(10000))
        let largeObject = createObject(Array<(String, String)>(10001) {i => ("prop${i}", "value${i}")})
        @Assert(validate(largeValidator, largeObject).size, 0)

        let smallObject = createObject([("prop1", "value1")])
        @Assert(validate(largeValidator, smallObject).size, 1)
    }

    @TestCase
    public func testObjectWithMixedTypes(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test objects with mixed property value types
        let mixedObject = JsonObject()
        mixedObject.put(StringCacheManager.intern("string"), JsonString("hello"))
        mixedObject.put(StringCacheManager.intern("number"), JsonInt(42))
        mixedObject.put(StringCacheManager.intern("boolean"), JsonBool(true))
        mixedObject.put(StringCacheManager.intern("object"), JsonObject())

        @Assert(validate(validator, mixedObject).size, 0) // 4 properties, valid

        let smallMixedObject = JsonObject()
        smallMixedObject.put(StringCacheManager.intern("string"), JsonString("hello"))
        smallMixedObject.put(StringCacheManager.intern("number"), JsonInt(42))

        @Assert(validate(validator, smallMixedObject).size, 1) // 2 properties, invalid
    }

    @TestCase
    public func testNestedObjects(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test nested object structures
        let nestedObject = JsonObject()
        nestedObject.put(StringCacheManager.intern("prop1"), JsonString("value1"))
        nestedObject.put(StringCacheManager.intern("nested"), JsonObject()) // Empty nested object

        @Assert(validate(validator, nestedObject).size, 0) // 2 properties, valid

        let smallNestedObject = JsonObject()
        smallNestedObject.put(StringCacheManager.intern("prop1"), JsonString("value1"))
        smallNestedObject.put(StringCacheManager.intern("nested"), JsonObject()) // Nested object

        @Assert(validate(validator, smallNestedObject).size, 0) // 2 properties, valid

        let tinyNestedObject = JsonObject()
        tinyNestedObject.put(StringCacheManager.intern("prop1"), JsonString("value1"))

        @Assert(validate(validator, tinyNestedObject).size, 1) // 1 property, invalid
    }

    @TestCase
    public func testBoundaryValues(): Unit {
        // Test boundary values around the threshold
        let validator = createValidator(JsonInt(2))

        // Test values around the boundary
        let emptyObject = createObject([])
        @Assert(validate(validator, emptyObject).size, 1) // 0 properties, invalid

        let onePropertyObject = createObject([("prop1", "value1")])
        @Assert(validate(validator, onePropertyObject).size, 1) // 1 property, invalid

        let twoPropertyObject = createObject([("prop1", "value1"), ("prop2", "value2")])
        @Assert(validate(validator, twoPropertyObject).size, 0) // 2 properties, valid

        let threePropertyObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")])
        @Assert(validate(validator, threePropertyObject).size, 0) // 3 properties, valid
    }

    @TestCase
    public func testDifferentMinPropertiesValues(): Unit {
        // Test various minProperties values
        let testCases = [
            (JsonInt(0), 0, 0), // minProperties=0, object size=0, expected errors=0
            (JsonInt(0), 1, 0), // minProperties=0, object size=1, expected errors=0
            (JsonInt(1), 0, 1), // minProperties=1, object size=0, expected errors=1
            (JsonInt(1), 1, 0), // minProperties=1, object size=1, expected errors=0
            (JsonInt(1), 2, 0), // minProperties=1, object size=2, expected errors=0
            (JsonInt(5), 3, 1), // minProperties=5, object size=3, expected errors=1
            (JsonInt(5), 5, 0), // minProperties=5, object size=5, expected errors=0
            (JsonInt(5), 10, 0) // minProperties=5, object size=10, expected errors=0
        ]

        for ((minProperties, objectSize, expectedErrors) in testCases) {
            let validator = createValidator(minProperties)
            let testObject = createObject(Array<(String, String)>(objectSize) {i => ("prop${i}", "value${i}")})
            let result = validate(validator, testObject)
            @Assert(result.size, expectedErrors)
        }
    }

    @TestCase
    public func testEmptyObject(): Unit {
        let validator = createValidator(JsonInt(1))
        let emptyObject = createObject([])

        @Assert(validate(validator, emptyObject).size, 1)
    }

    @TestCase
    public func testSinglePropertyObject(): Unit {
        let validator = createValidator(JsonInt(1))
        let singlePropertyObject = createObject([("prop1", "value1")])

        @Assert(validate(validator, singlePropertyObject).size, 0)
    }

    @TestCase
    public func testExactMatch(): Unit {
        let validator = createValidator(JsonInt(3))
        let exactMatchObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")])

        @Assert(validate(validator, exactMatchObject).size, 0)
    }

    @TestCase
    public func testOneUnderLimit(): Unit {
        let validator = createValidator(JsonInt(3))
        let oneUnderObject = createObject([("prop1", "value1"), ("prop2", "value2")])

        @Assert(validate(validator, oneUnderObject).size, 1)
    }

    @TestCase
    public func testLargeObjectWithSmallMinProperties(): Unit {
        let validator = createValidator(JsonInt(1))
        let largeObject = createObject(Array<(String, String)>(100) {i => ("prop${i}", "value${i}")})

        @Assert(validate(validator, largeObject).size, 0)
    }

    @TestCase
    public func testObjectWithDuplicatePropertyNames(): Unit {
        let validator = createValidator(JsonInt(2))

        // Create object with duplicate property names (should count as separate properties)
        let duplicateObject = JsonObject()
        duplicateObject.put(StringCacheManager.intern("prop1"), JsonString("value1"))
        duplicateObject.put(StringCacheManager.intern("prop1"), JsonString("value2")) // Overwrites previous value
        duplicateObject.put(StringCacheManager.intern("prop2"), JsonString("value3"))

        @Assert(validate(validator, duplicateObject).size, 0) // 2 properties, valid
    }

    @TestCase
    public func testObjectWithNullValues(): Unit {
        let validator = createValidator(JsonInt(2))

        let nullValueObject = JsonObject()
        nullValueObject.put(StringCacheManager.intern("prop1"), JsonValue.fromStr("null"))
        nullValueObject.put(StringCacheManager.intern("prop2"), JsonString("value"))

        @Assert(validate(validator, nullValueObject).size, 0) // 2 properties, valid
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

    private func createValidator(schemaNode: JsonValue): MinPropertiesValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MinPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_PROPERTIES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }

    private func createObject(properties: Array<(String, String)>): JsonObject {
        let obj = JsonObject()
        for ((key, value) in properties) {
            obj.put(StringCacheManager.intern(key), JsonString(value))
        }
        return obj
    }
}
