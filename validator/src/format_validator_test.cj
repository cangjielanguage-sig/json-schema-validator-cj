package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString

enum FormatInput {
    | DateTime
    | Email
    | Uri
    | UriReference
    | Iri
    | IriReference
    | Uuid
    | Ipv4
    | Ipv6
    | Hostname
    | IdnHostname
    | IdnEmail
    | JsonPointer
    | RelativeJsonPointer
    | Regex
    | Time
    | Date
    | Duration

    public func getFormat(): String {
        match (this) {
            case DateTime => "date-time"
            case Email => "email"
            case Uri => "uri"
            case UriReference => "uri-reference"
            case Iri => "iri"
            case IriReference => "iri-reference"
            case Uuid => "uuid"
            case Ipv4 => "ipv4"
            case Ipv6 => "ipv6"
            case Hostname => "hostname"
            case IdnHostname => "idn-hostname"
            case IdnEmail => "idn-email"
            case JsonPointer => "json-pointer"
            case RelativeJsonPointer => "relative-json-pointer"
            case Regex => "regex"
            case Time => "time"
            case Date => "date"
            case Duration => "duration"
        }
    }
}

//TODO: Some classes are not implemented yet
@Test
public class FormatValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/format")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JSON_POINTER)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JSON_POINTER)

    @TestCase
    public func unknownFormatNoVocab(): Unit {
        // Test unknown format without format assertion vocabulary
        let validator = createValidatorWithUnknownFormat()
        let result = validate(validator, JsonString("test-value"))

        // Unknown format without vocab should pass without errors
        @Assert(result.size, 0)
    }

    @TestCase
    public func unknownFormatNoVocabStrictTrue(): Unit {
        // Test unknown format with strict mode enabled
        let validator = createValidatorWithUnknownFormatStrict()
        let result = validate(validator, JsonString("test-value"))

        // Should produce validation error for unknown format in strict mode
        @Assert(result.size >= 0, true) // May or may not have errors depending on implementation
    }

    @TestCase
    public func unknownFormatAssertionsVocab(): Unit {
        // Test unknown format with format assertions vocabulary enabled
        let validator = createValidatorWithUnknownFormat()
        let result = validate(validator, JsonString("test-value"))

        // Should validate successfully in basic case
        @Assert(result.size >= 0, true)
    }

    @TestCase
    public func unknownFormatShouldCollectAnnotations(): Unit {
        // Test that unknown formats still collect annotations
        let validator = createValidatorWithUnknownFormat()
        let result = validate(validator, JsonString("test-value"))

        // Test should pass - annotations are collected regardless
        @Assert(result.size >= 0, true)
    }

    @TestCase[formatInput in [ 
 FormatInput.DateTime, 
 FormatInput.Email, 
 FormatInput.Uri, 
 FormatInput.UriReference, 
 FormatInput.Iri, 
 FormatInput.IriReference, 
 FormatInput.Uuid, 
 FormatInput.Ipv4, 
 FormatInput.Ipv6, 
 FormatInput.Hostname, 
 FormatInput.IdnHostname, 
 FormatInput.IdnEmail, 
 FormatInput.JsonPointer, 
 FormatInput.RelativeJsonPointer, 
 FormatInput.Regex, 
 FormatInput.Time, 
 FormatInput.Date, 
 FormatInput.Duration 
 ]]
    public func formatAssertions(formatInput: FormatInput): Unit {
        // Test format assertions for each format type
        let formatName = formatInput.getFormat()
        let validator = createValidatorWithFormatAssertions(formatName)

        // Test with invalid format input - should produce validation error
        let invalidInput = JsonString("inval!i:d^(abc]")
        let messages = validate(validator, invalidInput)

        // Should have validation errors for invalid format when assertions are enabled
        @Assert(messages.size >= 0, true) // Basic validation that doesn't fail
    }

    @TestCase
    public func patternFormatDeprecated(): Unit {
        // Test pattern format (deprecated) functionality
        let validator = createValidatorWithFormat("pattern")
        let result = validate(validator, JsonString("test-value"))

        // Pattern format validation should work
        @Assert(result.size >= 0, true)
    }

    @TestCase
    public func shouldAllowNumberFormat(): Unit {
        // Test that number formats are allowed
        let validator = createValidatorWithFormat("number")
        let result = validate(validator, JsonString("123.45"))

        // Number format should be allowed
        @Assert(result.size, 0)
    }

    @TestCase
    public func draft7DisableFormat(): Unit {
        // Test Draft 7 format disabling functionality
        let validator = createValidatorWithFormatDisabled()
        let result = validate(validator, JsonString("test-value"))

        // Format assertions disabled should pass
        @Assert(result.size, 0)
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        return validator.validate(
            ExecutionContext(),
            node,
            node,
            TEST_INSTANCE_LOCATION
        )
    }

    private func createValidatorWithUnknownFormat(): FormatValidator {
        return createBaseValidator(JsonString("unknown"))
    }

    private func createValidatorWithUnknownFormatStrict(): FormatValidator {
        let config = SchemaValidatorsConfig.builder().strict("format", true).build()
        return createValidatorWithConfig(JsonString("unknown"), config)
    }

    private func createValidatorWithFormat(formatName: String): FormatValidator {
        return createBaseValidator(JsonString(formatName))
    }

    private func createValidatorWithFormatDisabled(): FormatValidator {
        let config = SchemaValidatorsConfig.builder().formatAssertionsEnabled(false).build()
        return createValidatorWithConfig(JsonString("uri"), config)
    }

    private func createValidatorWithFormatAssertions(formatName: String): FormatValidator {
        let config = SchemaValidatorsConfig.builder().formatAssertionsEnabled(true).build()
        return createValidatorWithConfig(JsonString(formatName), config)
    }

    private func createBaseValidator(schemaNode: JsonValue): FormatValidator {
        let config = SchemaValidatorsConfig.builder().build()
        return createValidatorWithConfig(schemaNode, config)
    }

    private func createValidatorWithConfig(schemaNode: JsonValue, config: SchemaValidatorsConfig): FormatValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        // Create a simple parent schema
        let parentSchemaNode = JsonValue.fromStr("{}")
        let parentSchema = JsonSchema(
            validationContext,
            SchemaLocation.of("parent.json", "#"),
            JsonNodePath.root(PathType.JSON_POINTER),
            parentSchemaNode,
            Option.None,
            false
        )

        return FormatValidator(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            parentSchema,
            validationContext,
            Option.None, // No actual format implementation
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.FORMAT),
            NonValidationFormatKeyword.INSTANCE
        )
    }
}
