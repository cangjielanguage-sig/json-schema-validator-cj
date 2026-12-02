package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

@Test
public class PatternValidatorTest {
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("urn:test:schema", "/pattern")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/pattern", PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/test", PathType.JsonPointer)

    // cjlint-ignore -start !G.OTH.03
    private func createValidator(pattern: String): PatternValidator {
        let schemaNode = JsonString(pattern)
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return PatternValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }

    private func validate(validator: JsonValidator, value: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext(ExecutionConfig(), CollectorContext())
        validator.validate(executionContext, value, value, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
    }

    @TestCase
    public func testValidEmailPattern(): Unit {
        let validator = createValidator("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")

        // Valid email addresses
        let validEmails = [
            "test@example.com",
            "user.name@domain.co.uk",
            "user+tag@example.org"
        ]

        for (email in validEmails) {
            let result = validate(validator, JsonString(email))
            @Assert(result.isEmpty(), true)
        }
    }

    @TestCase
    public func testInvalidEmailPattern(): Unit {
        let validator = createValidator("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")

        // Invalid email addresses
        let invalidEmails = [
            "invalid-email",
            "@example.com",
            "user@",
            "user@.com"
        ]

        for (email in invalidEmails) {
            let result = validate(validator, JsonString(email))
            @Assert(result.isEmpty(), false)
            @Assert(result.size, 1)
        }
    }

    @TestCase
    public func testPhoneNumberPattern(): Unit {
        let validator = createValidator("^\\+?[1-9]\\d{1,14}$")

        // Valid phone numbers
        let validPhones = [
            "+1234567890",
            "1234567890",
            "+44123456789"
        ]

        for (phone in validPhones) {
            let result = validate(validator, JsonString(phone))
            @Assert(result.isEmpty(), true)
        }

        // Invalid phone numbers
        let invalidPhones = [
            "abc123",
            "+",
            "123abc456"
        ]

        for (phone in invalidPhones) {
            let result = validate(validator, JsonString(phone))
            @Assert(result.isEmpty(), false)
        }
    }

    @TestCase
    public func testDatePattern(): Unit {
        let validator = createValidator("^\\d{4}-\\d{2}-\\d{2}$")

        // Valid dates
        let validDates = [
            "2023-01-01",
            "1999-12-31",
            "2000-02-29"
        ]

        for (date in validDates) {
            let result = validate(validator, JsonString(date))
            @Assert(result.isEmpty(), true)
        }

        // Invalid dates
        let invalidDates = [
            "2023/01/01",
            "01-01-2023",
            "2023-1-1"
        ]

        for (date in invalidDates) {
            let result = validate(validator, JsonString(date))
            @Assert(result.isEmpty(), false)
        }
    }

    @TestCase
    public func testNonStringValues(): Unit {
        let validator = createValidator("^test$")

        // Non-string values should be ignored (return empty set)
        let nonStringValues: Array<JsonValue> = [
            JsonInt(123),
            JsonBool(true),
            JsonBool(false),
            JsonObject()
        ]

        for (value in nonStringValues) {
            let result = validate(validator, value)
            @Assert(result.isEmpty(), true)
        }
    }

    @TestCase
    public func testEmptyPattern(): Unit {
        let validator = createValidator("")

        // Empty pattern should match any string
        let testStrings = [
            "",
            "any string",
            "123",
            "!@#$%"
        ]

        for (str in testStrings) {
            let result = validate(validator, JsonString(str))
            @Assert(result.isEmpty(), true)
        }
    }

    @TestCase
    public func testComplexPattern(): Unit {
        let validator = createValidator("^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$")

        // Valid passwords (at least 8 chars, one lowercase, one uppercase, one digit, one special char)
        let validPasswords = [
            "Password1!",
            "MyP@ssw0rd"
        ]

        for (password in validPasswords) {
            let result = validate(validator, JsonString(password))
            @Assert(result.isEmpty(), true)
        }

        // Invalid passwords
        let invalidPasswords = [
            "password", // no uppercase, digit, or special char
            "PASSWORD", // no lowercase, digit, or special char
            "Password", // no digit or special char
            "Pass1", // too short
            "password1" // no uppercase or special char
        ]

        for (password in invalidPasswords) {
            let result = validate(validator, JsonString(password))
            @Assert(result.isEmpty(), false)
        }
    }

    @TestCase
    public func testUnicodePattern(): Unit {
        let validator = createValidator("^[\\p{L}\\s]+$")

        // Valid unicode strings (letters and spaces only)
        let validStrings = [
            "Hello World",
            "Привет мир",
            "こんにちは世界",
            "مرحبا بالعالم"
        ]

        for (str in validStrings) {
            let result = validate(validator, JsonString(str))
            @Assert(result.isEmpty(), true)
        }

        // Invalid strings (contain digits or special chars)
        let invalidStrings = [
            "Hello123",
            "Привет123",
            "こんにちは123",
            "مرحبا123"
        ]

        for (str in invalidStrings) {
            let result = validate(validator, JsonString(str))
            @Assert(result.isEmpty(), false)
        }
    }

    @TestCase
    public func testConstructorWithInvalidPattern(): Unit {
        let invalidPattern = "[unclosed bracket"
        let schemaNode = JsonString(invalidPattern)
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        @AssertThrows[JsonSchemaException]({
            let validator = PatternValidator(
                ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN),
                TEST_SCHEMA_LOCATION,
                TEST_EVALUATION_PATH,
                schemaNode,
                Option.None,
                validationContext
            )
        })
    }

    @TestCase
    public func testConstructorWithNonStringSchemaNode(): Unit {
        let schemaNode = JsonInt(123) // Not a string
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        // Should not throw, but pattern should be None
        let validator = PatternValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )

        let result = validate(validator, JsonString("any string"))
        @Assert(result.isEmpty(), false)
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        let validator = createValidator("^test$")
        let invalidValue = JsonString("invalid")
        let result = validate(validator, invalidValue)

        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getInstanceLocation(), TEST_INSTANCE_LOCATION)
            @Assert(message.getSchemaLocation(), TEST_SCHEMA_LOCATION)
            @Assert(message.getEvaluationPath(), TEST_EVALUATION_PATH)
            @Assert(message.getType(), ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN).getErrorCodeValue())
        }
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        let schemaNode = JsonString("^test$")
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = PatternValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )

        @Assert(validator is PatternValidator, true)

        // Test that the factory-created validator works
        let result = validate(validator, JsonString("test"))
        @Assert(result.isEmpty(), true)
    }
    // cjlint-ignore -end !G.OTH.03
}
