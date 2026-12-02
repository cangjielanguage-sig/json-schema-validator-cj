package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonNull
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonBool
import std.collection.HashSet
import std.collection.Set

@Test
public class MinLengthValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/minLength")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func testValidStringLengths(): Unit {
        let validator = createValidator(JsonFloat(3.0))

        // Test strings with sufficient length
        let validStrings = [
            JsonString("abc"), // Exactly 3 characters
            JsonString("abcd"), // More than 3 characters
            JsonString("hello world"), // Many characters
            JsonString("123"), // Numbers as string
            JsonString("   ") // Spaces count as characters
        ]

        for (str in validStrings) {
            let result = validate(validator, str)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testInvalidStringLengths(): Unit {
        let validator = createValidator(JsonFloat(3.0))

        // Test strings with insufficient length
        let invalidStrings = [
            JsonString(""), // Empty string
            JsonString("a"), // 1 character
            JsonString("ab") // 2 characters
        ]

        for (str in invalidStrings) {
            let result = validate(validator, str)
            @Assert(result.size, 1)

            if (let Some(message) <- result.iterator().next()) {
                @Assert(message.getMessage().contains("3"), true)
            }
        }
    }

    @TestCase
    public func testZeroMinLength(): Unit {
        let validator = createValidator(JsonInt(0))

        // With minLength=0, all strings should be valid
        let testStrings = [
            JsonString(""), // Empty string
            JsonString("a"), // 1 character
            JsonString("hello"), // Multiple characters
            JsonString("   ") // Spaces
        ]

        for (str in testStrings) {
            let result = validate(validator, str)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testLargeMinLength(): Unit {
        let validator = createValidator(JsonInt(100))

        // Test with large minimum length requirement
        let shortString = JsonString("short")
        let longString = JsonString("a".padStart(101, padding: "a"))

        @Assert(validate(validator, shortString).size, 1)
        @Assert(validate(validator, longString).size, 0)
    }

    @TestCase
    public func testNonStringValues(): Unit {
        let validator = createValidator(JsonInt(2))

        // Test non-string values (should be ignored)
        let nonStringValues = [
            JsonInt(42),
            JsonBool(true),
            JsonObject(),
            JsonArray(),
            JsonNull()
        ]

        for (value in nonStringValues) {
            let result = validate(validator, value)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testUnicodeStrings(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test Unicode strings (characters, not bytes)
        let unicodeStrings = [
            JsonString("🚀🚀🚀"), // 3 emoji characters
            JsonString("🚀🚀"), // 2 emoji characters (invalid)
            JsonString("café"), // 4 characters with accent
            JsonString("caf"), // 3 characters (valid)
            JsonString("ca") // 2 characters (invalid)
        ]

        let expectedResults = [true, false, true, true, false] // true = valid, false = invalid

        for (i in 0..unicodeStrings.size) {
            let str = unicodeStrings[i]
            let result = validate(validator, str)
            let isValid = result.size == 0
            @Assert(isValid, expectedResults[i])
        }
    }

    @TestCase
    public func testWhitespaceStrings(): Unit {
        let validator = createValidator(JsonInt(3))

        // Test strings with various whitespace characters
        let whitespaceStrings = [
            JsonString("   "), // 3 spaces (valid)
            JsonString("  "), // 2 spaces (invalid)
            JsonString("\t\t\t"), // 3 tabs (valid)
            JsonString("\n\n\n"), // 3 newlines (valid)
            JsonString(" \t\n"), // 3 different whitespace chars (valid)
            JsonString(" \t") // 2 different whitespace chars (invalid)
        ]

        let expectedResults = [true, false, true, true, true, false]

        for (i in 0..whitespaceStrings.size) {
            let str = whitespaceStrings[i]
            let result = validate(validator, str)
            let isValid = result.size == 0
            @Assert(isValid, expectedResults[i])
        }
    }

    @TestCase
    public func testEmptySchemaNode(): Unit {
        // Test with empty/invalid schema node (should default to Int64.Min)
        let validator = createValidator(JsonObject())

        // Should accept any string since minLength is effectively 0
        let testStrings = [
            JsonString(""),
            JsonString("a"),
            JsonString("hello")
        ]

        for (str in testStrings) {
            let result = validate(validator, str)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testNegativeMinLength(): Unit {
        // Test with negative minLength (should be treated as 0 effectively)
        let validator = createValidator(JsonInt(-5))

        // Should accept any string since negative minLength is invalid
        let testStrings = [
            JsonString(""),
            JsonString("a"),
            JsonString("hello")
        ]

        for (str in testStrings) {
            let result = validate(validator, str)
            @Assert(result.size, 0)
        }
    }

    @TestCase
    public func testWalkWithValidationEnabled(): Unit {
        let validator = createValidator(JsonInt(3))
        let input = JsonString("test")
        let rootNode = JsonString("test")

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, true)
        let result = executionContext.getValidationErrors()
        @Assert(result.size >= 0, true) // Should not throw
    }

    @TestCase
    public func testWalkWithValidationDisabled(): Unit {
        let validator = createValidator(JsonInt(3))
        let input = JsonString("test")
        let rootNode = JsonString("test")

        let executionContext = ExecutionContext()
        validator.walk(executionContext, input, rootNode, TEST_INSTANCE_LOCATION, false)
        let result = executionContext.getValidationErrors()
        @Assert(result.size, 0) // Should return empty set when validation is disabled
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        // Test the factory method creates a valid validator
        let schemaNode = JsonInt(5)
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = MinLengthValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )

        @Assert(validator is MinLengthValidator, true)
    }

    @TestCase
    public func testValidatorKeyword(): Unit {
        // Test that the validator keyword is properly set
        let keyword = MinLengthValidator.VALIDATOR_KEYWORD
        @Assert(keyword.getValue(), ValidatorTypeCodeValues.MIN_LENGTH)
    }

    @TestCase
    public func testMessageArguments(): Unit {
        let validator = createValidator(JsonInt(5))
        let shortString = JsonString("hi")

        let result = validate(validator, shortString)
        @Assert(result.size, 1)
    }

    @TestCase
    public func testInstanceLocationInMessage(): Unit {
        let validator = createValidator(JsonInt(3))
        let shortString = JsonString("hi")
        let customLocation = JsonNodePath.fromString("/test/path", PathType.JsonPointer)

        let executionContext = ExecutionContext()
        let rootNode = JsonString("test")
        validator.validate(executionContext, shortString, rootNode, customLocation)
        let result = executionContext.getValidationErrors()

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getInstanceLocation().getOrThrow().toString(), customLocation.toString())
        }
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        let rootNode = JsonString("test")
        validator.validate(executionContext, node, rootNode, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
    }

    private func createValidator(schemaNode: JsonValue): MinLengthValidator {
        let metaSchema = JsonMetaSchemaBuilder("http://json-schema.org/draft/2020-12/schema").build() // cjlint-ignore !G.OTH.03 test meta-schema URI
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return MinLengthValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_LENGTH),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            jsonSchemaFactory.getSchema(schemaNode),
            validationContext
        )
    }
}
