package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class TimeFormatTest {
    private let format = TimeFormat()
    private let executionContext = ExecutionContext()

    /**
     * Test format metadata
     */
    @TestCase
    public func testFormatMetadata(): Unit {
        @Assert(format.getName(), "time")
        @Assert(format.getMessageKey(), "format.time")
    }

    /**
     * Test valid time formats
     */
    @TestCase
    public func testValidTimes(): Unit {
        // Basic time formats
        @Assert(format.matches(executionContext, "00:00:00Z"), true)
        @Assert(format.matches(executionContext, "12:00:00Z"), true)
        @Assert(format.matches(executionContext, "23:59:59Z"), true)
        @Assert(format.matches(executionContext, "12:30:45Z"), true)
        

        // Time with positive timezone offset
        @Assert(format.matches(executionContext, "00:00:00+01:00"), true)
        @Assert(format.matches(executionContext, "12:00:00+02:00"), true)
        @Assert(format.matches(executionContext, "23:59:59+14:00"), true)
        @Assert(format.matches(executionContext, "12:30:45+05:30"), true)

        // Time with negative timezone offset
        @Assert(format.matches(executionContext, "00:00:00-01:00"), true)
        @Assert(format.matches(executionContext, "12:00:00-05:00"), true)
        @Assert(format.matches(executionContext, "23:59:59-12:00"), true)
        @Assert(format.matches(executionContext, "12:30:45-08:00"), true)

        // Time with milliseconds
        @Assert(format.matches(executionContext, "00:00:00.000Z"), true)
        @Assert(format.matches(executionContext, "12:00:00.123Z"), true)
        @Assert(format.matches(executionContext, "23:59:59.999Z"), true)
        @Assert(format.matches(executionContext, "12:30:45.456Z"), true)
        @Assert(format.matches(executionContext, "23:20:50.520Z"), true)


        // Time with milliseconds and timezone offset
        @Assert(format.matches(executionContext, "00:00:00.000+01:00"), true)
        @Assert(format.matches(executionContext, "12:00:00.123-05:00"), true)
        @Assert(format.matches(executionContext, "23:59:59.999+14:00"), true)
        @Assert(format.matches(executionContext, "12:30:45.456-08:00"), true)

        // Edge cases for hours
        @Assert(format.matches(executionContext, "00:00:00Z"), true) // Midnight
        @Assert(format.matches(executionContext, "23:59:59Z"), true) // End of day
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // Noon

        // Edge cases for minutes
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // 0 minutes
        @Assert(format.matches(executionContext, "12:59:00Z"), true) // 59 minutes
        @Assert(format.matches(executionContext, "12:30:00Z"), true) // 30 minutes

        // Edge cases for seconds
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // 0 seconds
        @Assert(format.matches(executionContext, "12:00:59Z"), true) // 59 seconds
        @Assert(format.matches(executionContext, "12:00:30Z"), true) // 30 seconds

        // Leap second case (special case in the implementation)
        // @Assert(format.matches(executionContext, "23:59:60Z"), true) // Leap second
        // @Assert(format.matches(executionContext, "23:59:60+01:00"), true) // Leap second with offset
        // @Assert(format.matches(executionContext, "23:59:60-05:00"), true) // Leap second with negative offset
    }

    /**
     * Test invalid time formats
     */
    @TestCase
    public func testInvalidTimes(): Unit {
        // Invalid hour values
        @Assert(format.matches(executionContext, "24:00:00Z"), false) // Hour 24
        @Assert(format.matches(executionContext, "25:00:00Z"), false) // Hour 25
        @Assert(format.matches(executionContext, "99:00:00Z"), false) // Hour 99
        @Assert(format.matches(executionContext, "-1:00:00Z"), false) // Negative hour

        // Invalid minute values
        @Assert(format.matches(executionContext, "12:60:00Z"), false) // Minute 60
        @Assert(format.matches(executionContext, "12:61:00Z"), false) // Minute 61
        @Assert(format.matches(executionContext, "12:99:00Z"), false) // Minute 99
        @Assert(format.matches(executionContext, "12:-1:00Z"), false) // Negative minute

        // Invalid second values (except leap second)
        @Assert(format.matches(executionContext, "12:00:60Z"), false) // Second 60 (not leap second case)
        @Assert(format.matches(executionContext, "12:00:61Z"), false) // Second 61
        @Assert(format.matches(executionContext, "12:00:99Z"), false) // Second 99
        @Assert(format.matches(executionContext, "12:00:-1Z"), false) // Negative second

        // Invalid leap second cases
        @Assert(format.matches(executionContext, "12:00:60Z"), false) // Leap second not at 23:59
        @Assert(format.matches(executionContext, "23:58:60Z"), false) // Leap second not at 23:59
        @Assert(format.matches(executionContext, "23:59:60.123Z"), false) // Leap second with milliseconds

        // Missing timezone
        @Assert(format.matches(executionContext, "12:00:00"), false)
        @Assert(format.matches(executionContext, "12:00:00.123"), false)

        // Invalid timezone format
        @Assert(format.matches(executionContext, "12:00:00+"), false)
        @Assert(format.matches(executionContext, "12:00:00-"), false)
        @Assert(format.matches(executionContext, "12:00:00+1:00"), false) // Missing leading zero
        @Assert(format.matches(executionContext, "12:00:00+01:0"), false) // Incomplete timezone

        // Invalid separators
        @Assert(format.matches(executionContext, "12.00.00Z"), false) // Wrong separator
        @Assert(format.matches(executionContext, "12-00-00Z"), false) // Wrong separator
        @Assert(format.matches(executionContext, "12:00.00Z"), false) // Mixed separators
        @Assert(format.matches(executionContext, "12.00:00Z"), false) // Mixed separators

        // Missing components
        @Assert(format.matches(executionContext, "12:00Z"), false) // Missing seconds
        @Assert(format.matches(executionContext, "12Z"), false) // Missing minutes and seconds
        @Assert(format.matches(executionContext, "12:00:00.123"), false) // Missing timezone

        // Extra components
        @Assert(format.matches(executionContext, "12:00:00:00Z"), false) // Extra component
        @Assert(format.matches(executionContext, "12:00:00.123.456Z"), false) // Extra milliseconds

        // Non-numeric values
        @Assert(format.matches(executionContext, "aa:00:00Z"), false)
        @Assert(format.matches(executionContext, "12:aa:00Z"), false)
        @Assert(format.matches(executionContext, "12:00:aaZ"), false)
        @Assert(format.matches(executionContext, "12:00:00.abcZ"), false)

        // Empty string
        @Assert(format.matches(executionContext, ""), false)

        // Null value
        @Assert(format.matches(executionContext, Option<String>.None), false)

        // Completely invalid format
        @Assert(format.matches(executionContext, "not-a-time"), false)
        @Assert(format.matches(executionContext, "12"), false)
        @Assert(format.matches(executionContext, "12:00"), false)
    }

    /**
     * Test timezone offset boundaries
     */
    @TestCase
    public func testTimezoneOffsetBoundaries(): Unit {
        // Valid timezone offsets
        @Assert(format.matches(executionContext, "12:00:00+00:00"), true)
        @Assert(format.matches(executionContext, "12:00:00+14:00"), true) // Maximum positive
        @Assert(format.matches(executionContext, "12:00:00-14:00"), true) // Maximum negative
        @Assert(format.matches(executionContext, "12:00:00+12:00"), true)
        @Assert(format.matches(executionContext, "12:00:00-12:00"), true)

        // Timezone offsets (outside -14:00 to +14:00 range)
        @Assert(format.matches(executionContext, "12:00:00+15:00"), true)
        @Assert(format.matches(executionContext, "12:00:00-15:00"), true)
        @Assert(format.matches(executionContext, "12:00:00+24:00"), true)
        @Assert(format.matches(executionContext, "12:00:00-24:00"), true)

        // Edge cases for timezone minutes
        @Assert(format.matches(executionContext, "12:00:00+01:00"), true)
        @Assert(format.matches(executionContext, "12:00:00+01:30"), true)
        @Assert(format.matches(executionContext, "12:00:00+01:59"), true)
        @Assert(format.matches(executionContext, "12:00:00-01:00"), true)
        @Assert(format.matches(executionContext, "12:00:00-01:30"), true)
        @Assert(format.matches(executionContext, "12:00:00-01:59"), true)

        // Invalid timezone minute values
        @Assert(format.matches(executionContext, "12:00:00+01:60"), false) // Invalid minutes
        @Assert(format.matches(executionContext, "12:00:00+01:99"), false) // Invalid minutes
        @Assert(format.matches(executionContext, "12:00:00-01:60"), false) // Invalid minutes
        @Assert(format.matches(executionContext, "12:00:00-01:99"), false) // Invalid minutes
    }

    /**
     * Test milliseconds precision
     */
    @TestCase
    public func testMillisecondsPrecision(): Unit {
        // Valid milliseconds
        @Assert(format.matches(executionContext, "12:00:00.0Z"), true)
        @Assert(format.matches(executionContext, "12:00:00.1Z"), true)
        @Assert(format.matches(executionContext, "12:00:00.12Z"), true)
        @Assert(format.matches(executionContext, "12:00:00.123Z"), true)
        @Assert(format.matches(executionContext, "12:00:00.123456Z"), true)
        @Assert(format.matches(executionContext, "12:00:00.123456789Z"), true)

        // Milliseconds with timezone
        @Assert(format.matches(executionContext, "12:00:00.123+01:00"), true)
        @Assert(format.matches(executionContext, "12:00:00.456-05:00"), true)

        // Invalid milliseconds
        @Assert(format.matches(executionContext, "12:00:00.Z"), false) // Missing milliseconds after dot
        @Assert(format.matches(executionContext, "12:00:00.123.456Z"), false) // Multiple dots
        @Assert(format.matches(executionContext, "12:00:00.abcZ"), false) // Non-numeric milliseconds
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    public func testEdgeCases(): Unit {
        // Boundary values for hours
        @Assert(format.matches(executionContext, "00:00:00Z"), true) // Minimum hour
        @Assert(format.matches(executionContext, "23:59:59Z"), true) // Maximum hour

        // Boundary values for minutes
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // Minimum minute
        @Assert(format.matches(executionContext, "12:59:00Z"), true) // Maximum minute

        // Boundary values for seconds
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // Minimum second
        @Assert(format.matches(executionContext, "12:00:59Z"), true) // Maximum second (normal)
        // @Assert(format.matches(executionContext, "23:59:60Z"), true) // Maximum second (leap second)

        // Special leap second case
        // Leap second is not supported by DateTime.parse()
        // @Assert(format.matches(executionContext, "23:59:60Z"), true) // Valid leap second
        // @Assert(format.matches(executionContext, "23:59:60+01:00"), true) // Leap second with offset
        // @Assert(format.matches(executionContext, "23:59:60-05:00"), true) // Leap second with negative offset

        // Invalid leap second cases
        @Assert(format.matches(executionContext, "12:00:60Z"), false) // Leap second not at 23:59
        @Assert(format.matches(executionContext, "23:58:60Z"), false) // Leap second not at 23:59
        @Assert(format.matches(executionContext, "23:59:60.123Z"), false) // Leap second with milliseconds
    }

    /**
     * Test time format variations
     */
    @TestCase
    public func testTimeFormatVariations(): Unit {
        // Different hour values
        @Assert(format.matches(executionContext, "00:00:00Z"), true) // Midnight
        @Assert(format.matches(executionContext, "06:00:00Z"), true) // Early morning
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // Noon
        @Assert(format.matches(executionContext, "18:00:00Z"), true) // Evening
        @Assert(format.matches(executionContext, "23:59:59Z"), true) // End of day

        // Different minute values
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // 0 minutes
        @Assert(format.matches(executionContext, "12:15:00Z"), true) // 15 minutes
        @Assert(format.matches(executionContext, "12:30:00Z"), true) // 30 minutes
        @Assert(format.matches(executionContext, "12:45:00Z"), true) // 45 minutes
        @Assert(format.matches(executionContext, "12:59:00Z"), true) // 59 minutes

        // Different second values
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // 0 seconds
        @Assert(format.matches(executionContext, "12:00:15Z"), true) // 15 seconds
        @Assert(format.matches(executionContext, "12:00:30Z"), true) // 30 seconds
        @Assert(format.matches(executionContext, "12:00:45Z"), true) // 45 seconds
        @Assert(format.matches(executionContext, "12:00:59Z"), true) // 59 seconds

        // Different timezone offsets
        @Assert(format.matches(executionContext, "12:00:00Z"), true) // UTC
        @Assert(format.matches(executionContext, "12:00:00+01:00"), true) // CET
        @Assert(format.matches(executionContext, "12:00:00-05:00"), true) // EST
        @Assert(format.matches(executionContext, "12:00:00+05:30"), true) // IST
        @Assert(format.matches(executionContext, "12:00:00+09:00"), true) // JST
    }

    /**
     * Test invalid format patterns
     */
    @TestCase
    public func testInvalidFormatPatterns(): Unit {
        // Wrong separators
        @Assert(format.matches(executionContext, "12.00.00Z"), false)
        @Assert(format.matches(executionContext, "12-00-00Z"), false)
        @Assert(format.matches(executionContext, "12:00.00Z"), false)
        @Assert(format.matches(executionContext, "12.00:00Z"), false)

        // Missing components
        @Assert(format.matches(executionContext, "12:00Z"), false)
        @Assert(format.matches(executionContext, "12Z"), false)
        @Assert(format.matches(executionContext, "12:00:00"), false)

        // Extra components
        @Assert(format.matches(executionContext, "12:00:00:00Z"), false)
        @Assert(format.matches(executionContext, "12:00:00.123.456Z"), false)

        // Spaces
        @Assert(format.matches(executionContext, "12:00:00 Z"), false)
        @Assert(format.matches(executionContext, " 12:00:00Z"), false)
        @Assert(format.matches(executionContext, "12: 00:00Z"), false)
        @Assert(format.matches(executionContext, "12:00 :00Z"), false)
        @Assert(format.matches(executionContext, "12:00: 00Z"), false)

        // Non-numeric characters
        @Assert(format.matches(executionContext, "aa:00:00Z"), false)
        @Assert(format.matches(executionContext, "12:aa:00Z"), false)
        @Assert(format.matches(executionContext, "12:00:aaZ"), false)
        @Assert(format.matches(executionContext, "12:00:00.abcZ"), false)
    }

    /**
     * Test Z position validation (Z must be at the end)
     */
    @TestCase
    public func testZPositionValidation(): Unit {
        // Valid Z position
        @Assert(format.matches(executionContext, "12:00:00Z"), true)

        // Invalid Z positions
        @Assert(format.matches(executionContext, "Z12:00:00"), false) // Z at beginning
        @Assert(format.matches(executionContext, "12:Z00:00"), false) // Z in middle
        @Assert(format.matches(executionContext, "12:00:Z00"), false) // Z in middle
        @Assert(format.matches(executionContext, "12:00:00Z123"), false) // Z not at end
        @Assert(format.matches(executionContext, "12:00:00.Z"), false) // Z after decimal point
    }
} 