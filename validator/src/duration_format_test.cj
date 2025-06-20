package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.Matchers

@Test
public class DurationFormatTest {
    private let format = DurationFormat()

    private let mockConfig = mock<SchemaValidatorsConfig>()
    private let executionContext = ExecutionContext()

    private let validationContext = mock<ValidationContext>()

    init() {
        @On(validationContext.getConfig()).returns(Option.Some(mockConfig))
    }

    /**
     * Test format metadata
     */
    @TestCase
    public func testFormatMetadata(): Unit {
        @Assert(format.getName(), "duration")
        @Assert(format.getMessageKey(), "format.duration")
    }

    /**
     * Test valid ISO 8601 duration formats
     */
    @TestCase
    public func testValidDurations(): Unit {
        @On(mockConfig.isStrict("duration")).returns(true)

        // Basic duration formats
        @Assert(format.matches(executionContext, validationContext, "P"), true)
        @Assert(format.matches(executionContext, validationContext, "PT"), true)
        @Assert(format.matches(executionContext, validationContext, "P1Y"), true) // 1 year
        @Assert(format.matches(executionContext, validationContext, "P1M"), true) // 1 month
        @Assert(format.matches(executionContext, validationContext, "P1W"), true) // 1 week
        @Assert(format.matches(executionContext, validationContext, "P1D"), true) // 1 day
        @Assert(format.matches(executionContext, validationContext, "PT1H"), true) // 1 hour
        @Assert(format.matches(executionContext, validationContext, "PT1M"), true) // 1 minute
        @Assert(format.matches(executionContext, validationContext, "PT1S"), true) // 1 second

        // Combined duration formats
        @Assert(format.matches(executionContext, validationContext, "P1Y2M3DT4H5M6S"), true)
        @Assert(format.matches(executionContext, validationContext, "P1Y2M"), true)
        @Assert(format.matches(executionContext, validationContext, "P1DT2H"), true)
        @Assert(format.matches(executionContext, validationContext, "PT30M"), true)

        // Week format (exclusive)
        @Assert(format.matches(executionContext, validationContext, "P4W"), true)
        @Assert(format.matches(executionContext, validationContext, "P52W"), true)

        @On(mockConfig.isStrict("duration")).returns(false)

        @Assert(format.matches(executionContext, validationContext, "P"), true)
        @Assert(format.matches(executionContext, validationContext, "PT"), true)

        // Fractional seconds (lax format)
        @Assert(format.matches(executionContext, validationContext, "PT1.5S"), true)
        @Assert(format.matches(executionContext, validationContext, "PT1,5S"), true)
        @Assert(format.matches(executionContext, validationContext, "PT1.123456789S"), true)

        // With signs (lax format)
        @Assert(format.matches(executionContext, validationContext, "+P1Y"), true)
        @Assert(format.matches(executionContext, validationContext, "-P1Y"), true)
        @Assert(format.matches(executionContext, validationContext, "P+1Y"), true)
        @Assert(format.matches(executionContext, validationContext, "P-1Y"), true)
    }

    /**
     * Test invalid duration formats
     */
    @TestCase
    public func testInvalidDurations(): Unit {
        @On(mockConfig.isStrict("duration")).returns(true)

        // Missing P prefix
        @Assert(format.matches(executionContext, validationContext, "1Y"), false)
        @Assert(format.matches(executionContext, validationContext, "T1H"), false)

        // Invalid format
        @Assert(format.matches(executionContext, validationContext, "P1"), false)
        @Assert(format.matches(executionContext, validationContext, "P1X"), false)
        @Assert(format.matches(executionContext, validationContext, "PXY"), false)

        // Missing T before time components
        @Assert(format.matches(executionContext, validationContext, "P1H"), false)
        @Assert(format.matches(executionContext, validationContext, "P1M1S"), false)

        // Invalid time format
        @Assert(format.matches(executionContext, validationContext, "PTX"), false)

        // Empty string (should be invalid)
        @Assert(format.matches(executionContext, validationContext, ""), false)

        @On(mockConfig.isStrict("duration")).returns(false)

        // Completely invalid
        @Assert(format.matches(executionContext, validationContext, "not-a-duration"), false)
        @Assert(format.matches(executionContext, validationContext, "123"), false)
        @Assert(format.matches(executionContext, validationContext, "P-"), false)

        // Empty string (should be invalid)
        @Assert(format.matches(executionContext, validationContext, ""), false)
    }

    /**
     * Test edge cases
     */
    @TestCase
    public func testEdgeCases(): Unit {
        @On(mockConfig.isStrict("duration")).returns(true)

        // Zero values
        @Assert(format.matches(executionContext, validationContext, "P0Y"), true)
        @Assert(format.matches(executionContext, validationContext, "PT0S"), true)
        @Assert(format.matches(executionContext, validationContext, "P0Y0M0DT0H0M0S"), true)

        // Large values
        @Assert(format.matches(executionContext, validationContext, "P999Y"), true)
        @Assert(format.matches(executionContext, validationContext, "PT9999H"), true)

        // Case insensitive (should work with lowercase)
        @Assert(format.matches(executionContext, validationContext, "p1y"), true)
        @Assert(format.matches(executionContext, validationContext, "pt1h"), true)
        @Assert(format.matches(executionContext, validationContext, "p1dt1h"), true)
    }

    /**
     * Test fractional seconds precision
     */
    @TestCase
    public func testFractionalSeconds(): Unit {
        @On(mockConfig.isStrict("duration")).returns(true)

        // Various fractional formats
        @Assert(format.matches(executionContext, validationContext, "PT1.1S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1.12S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1.123S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1.123456S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1.123456789S"), false)

        // Comma as decimal separator
        @Assert(format.matches(executionContext, validationContext, "PT1,5S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1,123S"), false)

        // Invalid fractional formats
        @Assert(format.matches(executionContext, validationContext, "PT1.S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1..5S"), false)
        @Assert(format.matches(executionContext, validationContext, "PT1.5.5S"), false)
    }
}
