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
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.collection.HashSet
import std.collection.Set
import std.collection.map
import std.collection.collectHashSet

@Test
public class MinMaxContainsValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/contains")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidMinContainsConfiguration(): Unit {
        // Test with valid minContains configuration
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(2))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testValidMaxContainsConfiguration(): Unit {
        // Test with valid maxContains configuration
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(1))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(10))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testValidMinMaxContainsConfiguration(): Unit {
        // Test with valid minContains and maxContains configuration
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(3))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(7))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testNegativeMinContains(): Unit {
        // Test with negative minContains (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(-1))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 1) // Should be invalid

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getMessageKey(), "minContains")
            @Assert(message.getType(), "minContains")
        }
    }

    @TestCase
    public func testNegativeMaxContains(): Unit {
        // Test with negative maxContains (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(1))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(-5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 1) // Should be invalid

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getMessageKey(), "maxContains")
            @Assert(message.getType(), "maxContains")
        }
    }

    @TestCase
    public func testMinContainsGreaterThanMaxContains(): Unit {
        // Test when minContains > maxContains (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(10))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 1) // Should be invalid

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getMessageKey(), "minContainsVsMaxContains")
            @Assert(message.getType(), "minContainsVsMaxContains")
        }
    }

    @TestCase
    public func testMinContainsEqualToMaxContains(): Unit {
        // Test when minContains == maxContains (should be valid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(5))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testZeroMinContains(): Unit {
        // Test with zero minContains (should be valid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(0))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testZeroMaxContains(): Unit {
        // Test with zero maxContains (should be valid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(0))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(0))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testMissingMinContains(): Unit {
        // Test with missing minContains field (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0)
    }

    @TestCase
    public func testMissingMaxContains(): Unit {
        // Test with missing maxContains field (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(1))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0)
    }

    @TestCase
    public func testBothFieldsMissing(): Unit {
        // Test with both fields missing (should be invalid)
        let parentSchemaNode = JsonObject()

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0)
    }

    @TestCase
    public func testNonIntegerMinContains(): Unit {
        // Test with non-integer minContains (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonString("not a number"))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(5))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 1) // Should be invalid

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getMessageKey(), "minContains")
            @Assert(message.getType(), "minContains")
        }
    }

    @TestCase
    public func testNonIntegerMaxContains(): Unit {
        // Test with non-integer maxContains (should be invalid)
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(1))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonString("not a number"))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 1) // Should be invalid

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getMessageKey(), "maxContains") // Note: the code has a bug here
            @Assert(message.getType(), "maxContains")
        }
    }

    @TestCase
    public func testLargeValues(): Unit {
        // Test with large values
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(1000))
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(2000))

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testNoParentSchema(): Unit {
        // Test without parent schema (should be valid)
        let validator = createValidator()
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testParentSchemaNotObject(): Unit {
        // Test with parent schema that is not an object (should be valid)
        let parentSchemaNode = JsonString("not an object")

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 0) // Should be valid
    }

    @TestCase
    public func testMultipleValidationErrors(): Unit {
        // Test with multiple validation errors
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(-1)) // Invalid: negative
        parentSchemaNode.put(StringCacheManager.intern("maxContains"), JsonInt(-5)) // Invalid: negative

        let validator = createValidatorWithParent(parentSchemaNode)
        let result = validate(validator, JsonArray())

        @Assert(result.size, 2) // Should have 2 validation errors

        // Check that we have both types of errors
        let messageKeys = HashSet<?String>()
        for (msg in result) {
            messageKeys.add(msg.getMessageKey())
        }
        @Assert(messageKeys.contains("minContains"), true)
        @Assert(messageKeys.contains("maxContains"), true)
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        // Test validation message content
        let parentSchemaNode = JsonObject()
        parentSchemaNode.put(StringCacheManager.intern("minContains"), JsonInt(-1))

        let validator = createValidatorWithParent(parentSchemaNode)
        let testNode = JsonArray()
        let result = validate(validator, testNode)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            // Test message properties
            @Assert(message.getInstanceLocation()?.toString() ?? "", TEST_INSTANCE_LOCATION.toString())
            @Assert(message.getInstanceNode()?.toJsonString() ?? "", testNode.toJsonString())
            @Assert(message.getMessageKey() == "minContains" || message.getMessageKey() == "maxContains", true  )
            @Assert(message.getType() == "minContains" || message.getType() == "maxContains", true)

            // Test arguments (should contain parent schema as string)
            if (let Some(args) <- message.getArguments()) {
                @Assert(args.size, 1)
                @Assert(args[0].toString().contains("minContains") || args[0].toString().contains("maxContains"), true)
            }
        } else {
            @Fail("Expected validation message not found")
        }
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        let schemaNode = JsonString("contains schema")
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = MinMaxContainsValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option<JsonSchema>.None,
            validationContext
        )

        @Assert(validator is MinMaxContainsValidator, true)

        // Test that the created validator works correctly
        let result = validate(validator, JsonArray())
        @Assert(result.size, 0) // Should be valid without parent schema
    }

    @TestCase
    public func testEdgeCases(): Unit {
        // Test edge cases
        let testCases = [
            (JsonInt(0), JsonInt(0), 0), // Both zero - valid
            (JsonInt(0), JsonInt(1), 0), // min=0, max=1 - valid
            (JsonInt(1), JsonInt(1), 0), // min=1, max=1 - valid
            (JsonInt(1), JsonInt(0), 1), // min=1, max=0 - invalid
            (JsonInt(-1), JsonInt(5), 1), // min=-1, max=5 - invalid
            (JsonInt(5), JsonInt(-1), 1), // min=5, max=-1 - invalid
            (JsonInt(-1), JsonInt(-1), 2) // Both negative - invalid
        ]

        for ((minContains, maxContains, expectedErrors) in testCases) {
            let parentSchemaNode = JsonObject()
            parentSchemaNode.put(StringCacheManager.intern("minContains"), minContains)
            parentSchemaNode.put(StringCacheManager.intern("maxContains"), maxContains)

            let validator = createValidatorWithParent(parentSchemaNode)
            let result = validate(validator, JsonArray())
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

    private func createValidator(): MinMaxContainsValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MinMaxContainsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_CONTAINS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            JsonString("contains schema"),
            Option.None,
            validationContext
        )
    }

    private func createValidatorWithParent(parentSchemaNode: JsonValue): MinMaxContainsValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        // Create a parent schema with the given node
        let parentSchema = JsonSchema(
            validationContext,
            SchemaLocation.of("parent.json", "#"),
            JsonNodePath.root(PathType.JsonPointer),
            parentSchemaNode,
            Option.None,
            false
        )

        return MinMaxContainsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_CONTAINS),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            JsonString("contains schema"),
            Option.Some(parentSchema),
            validationContext
        )
    }
}
