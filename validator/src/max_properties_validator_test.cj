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
public class MaxPropertiesValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/maxProperties")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidObjectSizes(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test objects with acceptable property counts
        let validObjects = [
            createObject([("prop1", "value1")]), // 1 property
            createObject([("prop1", "value1"), ("prop2", "value2")]), // 2 properties
            createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")]) // Exactly 3 properties
        ]

        for (obj in validObjects) {
            let result = validate(validator, obj)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidObjectSizes(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test objects with too many properties
        let invalidObjects = [
            createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")]), // 3 properties
            createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3"), ("prop4", "value4")]), // 4 properties
            createObject(
                [("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3"), ("prop4", "value4"), ("prop5", "value5")]) // 5 properties
        ]

        for (obj in invalidObjects) {
            let result = validate(validator, obj)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessageKey(), "maxProperties")
                @Assert(message.getType(), "maxProperties")
            }
        }
    }

    @TestCase
    public func testZeroMaxProperties(): Unit {
        let validator = createValidator(JsonInt(0))

        // With maxProperties=0, only empty objects should be valid
        let emptyObject = createObject([])
        let nonEmptyObject = createObject([("prop1", "value1")])

        @Assert(validate(validator, emptyObject).size, 0)
        @Assert(validate(validator, nonEmptyObject).size, 1)
    }

    @TestCase
    public func testLargeMaxProperties(): Unit {
        let validator = createValidator(JsonFloat(1000.5))

        // Test with large maximum requirement
        let smallObject = createObject(Array<(String, String)>(10) {i => ("prop${i}", "value${i}")})
        let largeObject = createObject(Array<(String, String)>(1001) {i => ("prop${i}", "value${i}")})

        @Assert(validate(validator, smallObject).size, 0)
        @Assert(validate(validator, largeObject).size, 1)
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
        let validator = createValidator(JsonInt(2))
        let invalidObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")]) // 3 properties
        let result = validate(validator, invalidObject)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            // Test message properties
            @Assert(message.getInstanceLocation()?.toString() ?? "", TEST_INSTANCE_LOCATION.toString())
            @Assert(message.getInstanceNode()?.toJsonString() ?? "", invalidObject.toJsonString())
            @Assert(message.getMessageKey(), "maxProperties")
            @Assert(message.getType(), "maxProperties")

            // Test arguments (should contain actual count and max count)
            if (let Some(args) <- message.getArguments()) {
                @Assert(args.size, 2)
                @Assert(args[0].toString(), "3") // Actual property count
                @Assert(args[1].toString(), "2") // Maximum allowed count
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

        // Should not throw, but should default to Int.Max
        let validator = MaxPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_PROPERTIES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            nonIntegerSchema,
            Option.None,
            validationContext
        )

        // With maxProperties=Int.Max, all objects should be valid
        let testObject = createObject(Array<(String, String)>(1000) {i => ("prop${i}", "value${i}")})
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

        let validator = MaxPropertiesValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        @Assert(validator is MaxPropertiesValidator, true)

        // Test that the created validator works correctly
        let largeObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3"),
            ("prop4", "value4")])
        let result = validate(validator, largeObject)
        @Assert(result.size, 1)
    }

    @TestCase
    public func testEdgeCases(): Unit {
        // Test with negative maxProperties
        let negativeValidator = createValidator(JsonInt(-5))
        let testObject = createObject([("prop1", "value1")])
        @Assert(validate(negativeValidator, testObject).size, 1)

        // Test with very large maxProperties
        let largeValidator = createValidator(JsonInt(10000))
        let largeObject = createObject(Array<(String, String)>(10001) {i => ("prop${i}", "value${i}")})
        @Assert(validate(largeValidator, largeObject).size, 1)

        let smallObject = createObject([("prop1", "value1")])
        @Assert(validate(largeValidator, smallObject).size, 0)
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

        @Assert(validate(validator, mixedObject).size, 1) // 4 properties, invalid

        let validMixedObject = JsonObject()
        validMixedObject.put(StringCacheManager.intern("string"), JsonString("hello"))
        validMixedObject.put(StringCacheManager.intern("number"), JsonInt(42))
        validMixedObject.put(StringCacheManager.intern("boolean"), JsonBool(true))

        @Assert(validate(validator, validMixedObject).size, 0) // 3 properties, valid
    }

    @TestCase
    public func testNestedObjects(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test nested object structures
        let nestedObject = JsonObject()
        nestedObject.put(StringCacheManager.intern("prop1"), JsonString("value1"))
        nestedObject.put(StringCacheManager.intern("nested"), JsonObject()) // Empty nested object

        @Assert(validate(validator, nestedObject).size, 0) // 2 properties, valid

        let largeNestedObject = JsonObject()
        largeNestedObject.put(StringCacheManager.intern("prop1"), JsonString("value1"))
        largeNestedObject.put(StringCacheManager.intern("nested"), JsonObject()) // Nested object
        largeNestedObject.put(StringCacheManager.intern("prop2"), JsonString("value2"))

        @Assert(validate(validator, largeNestedObject).size, 1) // 3 properties, invalid
    }

    @TestCase
    public func testBoundaryValues(): Unit {
        // Test boundary values around the threshold
        let validator = createValidator(JsonInt(2))

        // Test values around the boundary
        let emptyObject = createObject([])
        @Assert(validate(validator, emptyObject).size, 0) // 0 properties, valid

        let onePropertyObject = createObject([("prop1", "value1")])
        @Assert(validate(validator, onePropertyObject).size, 0) // 1 property, valid

        let twoPropertyObject = createObject([("prop1", "value1"), ("prop2", "value2")])
        @Assert(validate(validator, twoPropertyObject).size, 0) // 2 properties, valid

        let threePropertyObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")])
        @Assert(validate(validator, threePropertyObject).size, 1) // 3 properties, invalid
    }

    @TestCase
    public func testDifferentMaxPropertiesValues(): Unit {
        // Test various maxProperties values
        let testCases = [
            (JsonInt(0), 0, 0), // maxProperties=0, object size=0, expected errors=0
            (JsonInt(0), 1, 1), // maxProperties=0, object size=1, expected errors=1
            (JsonInt(1), 0, 0), // maxProperties=1, object size=0, expected errors=0
            (JsonInt(1), 1, 0), // maxProperties=1, object size=1, expected errors=0
            (JsonInt(1), 2, 1), // maxProperties=1, object size=2, expected errors=1
            (JsonInt(5), 3, 0), // maxProperties=5, object size=3, expected errors=0
            (JsonInt(5), 5, 0), // maxProperties=5, object size=5, expected errors=0
            (JsonInt(5), 6, 1) // maxProperties=5, object size=6, expected errors=1
        ]

        for ((maxProperties, objectSize, expectedErrors) in testCases) {
            let validator = createValidator(maxProperties)
            let testObject = createObject(Array<(String, String)>(objectSize) {i => ("prop${i}", "value${i}")})
            let result = validate(validator, testObject)
            @Assert(result.size, expectedErrors)
        }
    }

    @TestCase
    public func testEmptyObject(): Unit {
        let validator = createValidator(JsonInt(5))
        let emptyObject = createObject([])

        @Assert(validate(validator, emptyObject).size, 0)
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
    public func testOneOverLimit(): Unit {
        let validator = createValidator(JsonInt(2))
        let oneOverObject = createObject([("prop1", "value1"), ("prop2", "value2"), ("prop3", "value3")])

        @Assert(validate(validator, oneOverObject).size, 1)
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

    private func createValidator(schemaNode: JsonValue): MaxPropertiesValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MaxPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_PROPERTIES),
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
