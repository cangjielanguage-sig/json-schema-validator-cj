package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.collection.HashMap
import std.collection.ArrayList
import stdx.encoding.json.JsonValue

@Test
public class SchemaValidatorsConfigTest {
    @TestCase
    public func testDefaultBuilder(): Unit {
        let config = SchemaValidatorsConfig.builder().build()

        // Test default values
        @Assert(config.getErrorMessageKeyword(), "message")
        @Assert(config.isFailFast(), false)
        @Assert(config.isFormatAssertionsEnabled(), true)
        @Assert(config.isLosslessNarrowing(), false)
        @Assert(config.isTypeLoose(), false)
        @Assert(config.isPreloadJsonSchemas(), true)
        @Assert(config.getPreloadJsonSchemaRefMaxNestingDepth(), Int64(40))
        @Assert(config.isReadOnly(), false)
        @Assert(config.isWriteOnly(), false)
        @Assert(config.isCrossDraftValidation(), false)
        @Assert(config.isOpenApi3DiscriminatorFailFast(), true)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFast(), true)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFastStrict(), false)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFastStrictStrict(), false)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFastStrictStrictStrict(), false)
        @Assert(config.isDiscriminatorKeywordEnabled(), false)
    }

    @TestCase
    public func testBuilderWithCustomValues(): Unit {
        let config = SchemaValidatorsConfig
            .builder()
            .errorMessageKeyword("customMessage")
            .failFast(true)
            .formatAssertionsEnabled(false)
            .losslessNarrowing(true)
            .typeLoose(true)
            .pathType(PathType.JSON_PATH)
            .preloadJsonSchemas(false)
            .preloadJsonSchemaRefMaxNestingDepth(100)
            .readOnly(true)
            .writeOnly(true)
            .crossDraftValidation(true)
            .openApi3DiscriminatorFailFast(false)
            .openApi3DiscriminatorLookupFailFast(false)
            .openApi3DiscriminatorLookupFailFastStrict(true)
            .openApi3DiscriminatorLookupFailFastStrictStrict(true)
            .openApi3DiscriminatorLookupFailFastStrictStrictStrict(true)
            .discriminatorKeywordEnabled(true)
            .build()

        // Test custom values
        @Assert(config.getErrorMessageKeyword(), "customMessage")
        @Assert(config.isFailFast(), true)
        @Assert(config.isFormatAssertionsEnabled(), false)
        @Assert(config.isLosslessNarrowing(), true)
        @Assert(config.isTypeLoose(), true)
        @Assert(config.isPreloadJsonSchemas(), false)
        @Assert(config.getPreloadJsonSchemaRefMaxNestingDepth(), Int64(100))
        @Assert(config.isReadOnly(), true)
        @Assert(config.isWriteOnly(), true)
        @Assert(config.isCrossDraftValidation(), true)
        @Assert(config.isOpenApi3DiscriminatorFailFast(), false)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFast(), false)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFastStrict(), true)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFastStrictStrict(), true)
        @Assert(config.isOpenApi3DiscriminatorLookupFailFastStrictStrictStrict(), true)
        @Assert(config.isDiscriminatorKeywordEnabled(), true)
    }

    @TestCase
    public func testStrictnessConfiguration(): Unit {
        let config = SchemaValidatorsConfig
            .builder()
            .strict("format", false)
            .strict("duration", true)
            .strict("email", false)
            .build()

        // Test strictness settings
        @Assert(config.isStrict("format"), false)
        @Assert(config.isStrict("duration"), true)
        @Assert(config.isStrict("email"), false)

        // Test default strictness for unknown keywords
        @Assert(config.isStrict("unknown"), true) // Default is true
        @Assert(config.isStrict("unknown", false), false) // Custom default
    }

    @TestCase
    public func testWalkListenersConfiguration(): Unit {
        let mockListener1 = TestWalkListener()
        let mockListener2 = TestWalkListener()

        let config = SchemaValidatorsConfig
            .builder()
            .walkListener("keyword1", mockListener1)
            .walkListener("keyword1", mockListener2) // Multiple listeners for same keyword
            .walkListener("keyword2", mockListener1)
            .build()

        // Test walk listeners
        let keyword1Listeners = config.getWalkListeners("keyword1")
        @Assert(keyword1Listeners.size, 2)

        let keyword2Listeners = config.getWalkListeners("keyword2")
        @Assert(keyword2Listeners.size, 1)

        let unknownListeners = config.getWalkListeners("unknown")
        @Assert(unknownListeners.size, 0)
    }

    @TestCase
    public func testFluentApiChaining(): Unit {
        let config = SchemaValidatorsConfig
            .builder()
            .errorMessageKeyword("test")
            .failFast(true)
            .typeLoose(true)
            .strict("test", false)
            .build()

        // Test that all configurations were applied
        @Assert(config.getErrorMessageKeyword(), "test")
        @Assert(config.isFailFast(), true)
        @Assert(config.isTypeLoose(), true)
        @Assert(config.isStrict("test"), false)
    }

    @TestCase
    public func testMultipleBuildsFromSameBuilder(): Unit {
        let builder = SchemaValidatorsConfig.builder().errorMessageKeyword("first").failFast(true)

        let config1 = builder.build()
        @Assert(config1.getErrorMessageKeyword(), "first")
        @Assert(config1.isFailFast(), true)

        // Modify builder and build again
        let config2 = builder.errorMessageKeyword("second").failFast(false).build()

        @Assert(config2.getErrorMessageKeyword(), "second")
        @Assert(config2.isFailFast(), false)

        // First config should remain unchanged
        @Assert(config1.getErrorMessageKeyword(), "first")
        @Assert(config1.isFailFast(), true)
    }
}

/**
 * Test implementation of JsonSchemaIdValidator for testing
 */
class TestSchemaIdValidator <: JsonSchemaIdValidator {
    public func validate(id: String, rootSchema: Bool, schemaLocation: SchemaLocation,
        resolvedSchemaLocation: SchemaLocation, validationContext: ValidationContext): Bool {
        // Test implementation
        return true
    }

    public func toString(): String {
        return "TestSchemaIdValidator"
    }
}

/**
 * Test implementation of MessageSource for testing
 */
class TestMessageSource <: MessageSource {
    public func getMessage(key: ?String, defaultMessage: ?() -> String, args: ?Array<ToString>): String {
        return "test_message_${key}"
    }

    public func toString(): String {
        return "TestMessageSource"
    }
}
