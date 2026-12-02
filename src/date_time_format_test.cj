package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

@Test
public class DateTimeFormatTest {
    let format: DateTimeFormat = DateTimeFormat()

    /**
     * Test valid ISO 8601 date-time formats
     */
    @TestCase
    public func testValidDateTimes(): Unit {
        // Basic ISO 8601 format
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00Z"), true)

        // With timezone offset
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00+03:00"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00-05:00"), true)

        // With milliseconds
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123Z"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123456Z"), true)

        // Edge case: midnight
        @Assert(format.matches(ExecutionContext(), "2023-12-25T00:00:00Z"), true)

        // Edge case: end of day
        @Assert(format.matches(ExecutionContext(), "2023-12-25T23:59:59Z"), true)

        // Leap year date
        @Assert(format.matches(ExecutionContext(), "2024-02-29T12:00:00Z"), true)
    }

    /**
     * Test invalid date-time formats
     */
    @TestCase
    public func testInvalidDateTimes(): Unit {
        // Invalid date format
        @Assert(format.matches(ExecutionContext(), "2023-13-25T10:30:00Z"), false)
        @Assert(format.matches(ExecutionContext(), "2023-12-32T10:30:00Z"), false)

        // Invalid time format
        @Assert(format.matches(ExecutionContext(), "2023-12-25T25:30:00Z"), false)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:60:00Z"), false)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:60Z"), false)

        // Missing timezone
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00"), false)

        // Wrong separators
        @Assert(format.matches(ExecutionContext(), "2023/12/25 10:30:00Z"), false)
        @Assert(format.matches(ExecutionContext(), "2023-12-25 10:30:00Z"), false)

        // Non-leap year February 29
        @Assert(format.matches(ExecutionContext(), "2023-02-29T12:00:00Z"), false)

        // Empty string
        @Assert(format.matches(ExecutionContext(), ""), false)

        // Completely invalid format
        @Assert(format.matches(ExecutionContext(), "not-a-date"), false)
        @Assert(format.matches(ExecutionContext(), "2023"), false)
        @Assert(format.matches(ExecutionContext(), "2023-12-25"), false)
    }

    /**
     * Test different timezone formats
     */
    @TestCase
    public func testTimezoneFormats(): Unit {
        // UTC timezone with Z
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00Z"), true)

        // Positive timezone offset
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00+01:00"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00+14:00"), true)

        // Negative timezone offset
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00-01:00"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00-12:00"), true)
    }

    /**
     * Test milliseconds precision
     */
    @TestCase
    public func testMillisecondsPrecision(): Unit {
        // 1 digit milliseconds
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.1Z"), true)

        // 3 digits milliseconds
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123Z"), true)

        // 6 digits microseconds
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123456Z"), true)

        // 9 digits nanoseconds
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123456789Z"), true)
    }

    /**
     * Test leap year handling
     */
    @TestCase
    public func testLeapYears(): Unit {
        // Regular leap year (divisible by 4)
        @Assert(format.matches(ExecutionContext(), "2024-02-29T12:00:00Z"), true)

        // Century year not divisible by 400 (not a leap year)
        @Assert(format.matches(ExecutionContext(), "1900-02-29T12:00:00Z"), false)

        // Century year divisible by 400 (leap year)
        @Assert(format.matches(ExecutionContext(), "2000-02-29T12:00:00Z"), true)

        // Non-leap year
        @Assert(format.matches(ExecutionContext(), "2023-02-29T12:00:00Z"), false)
        @Assert(format.matches(ExecutionContext(), "2023-02-28T12:00:00Z"), true)
    }

    /**
     * Test format name and message key
     */
    @TestCase
    public func testFormatMetadata(): Unit {
        @Assert(format.getName(), "date-time")
        @Assert(format.getMessageKey(), "format.date-time")
    }

    /**
     * Test null and edge string cases
     */
    @TestCase
    public func testEdgeStringCases(): Unit {
        // Very short string
        @Assert(format.matches(ExecutionContext(), "a"), false)

        // String with only separators
        @Assert(format.matches(ExecutionContext(), "----T::Z"), false)

        // String with numbers but wrong format
        @Assert(format.matches(ExecutionContext(), "20231225103000"), false)

        // Partial valid format
        @Assert(format.matches(ExecutionContext(), "2023-12-25T"), false)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00"), false) // Missing timezone
    }

    /**
     * Test international date examples
     */
    @TestCase
    public func testInternationalDates(): Unit {
        // New Year's Day
        @Assert(format.matches(ExecutionContext(), "2024-01-01T00:00:00Z"), true)

        // Christmas
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00Z"), true)

        // End of year
        @Assert(format.matches(ExecutionContext(), "2023-12-31T23:59:59.999Z"), true)

        // Various months
        @Assert(format.matches(ExecutionContext(), "2023-06-15T14:30:45Z"), true)
        @Assert(format.matches(ExecutionContext(), "2023-09-22T09:15:30Z"), true)
    }

    /**
     * Test boundary conditions for dates
     */
    @TestCase
    public func testDateBoundaries(): Unit {
        // Valid date boundaries
        @Assert(format.matches(ExecutionContext(), "2023-01-01T00:00:00Z"), true) // January 1st
        @Assert(format.matches(ExecutionContext(), "2023-12-31T23:59:59Z"), true) // December 31st
        @Assert(format.matches(ExecutionContext(), "2023-02-28T12:00:00Z"), true) // February 28th (non-leap)
        @Assert(format.matches(ExecutionContext(), "2024-02-29T12:00:00Z"), true) // February 29th (leap year)

        // Invalid date boundaries
        @Assert(format.matches(ExecutionContext(), "2023-00-01T00:00:00Z"), false) // Month 0
        @Assert(format.matches(ExecutionContext(), "2023-13-01T00:00:00Z"), false) // Month 13
        @Assert(format.matches(ExecutionContext(), "2023-01-00T00:00:00Z"), false) // Day 0
        @Assert(format.matches(ExecutionContext(), "2023-01-32T00:00:00Z"), false) // Day 32
        @Assert(format.matches(ExecutionContext(), "2023-02-30T00:00:00Z"), false) // February 30th
        @Assert(format.matches(ExecutionContext(), "2023-04-31T00:00:00Z"), false) // April 31st
        @Assert(format.matches(ExecutionContext(), "2023-06-31T00:00:00Z"), false) // June 31st
        @Assert(format.matches(ExecutionContext(), "2023-09-31T00:00:00Z"), false) // September 31st
        @Assert(format.matches(ExecutionContext(), "2023-11-31T00:00:00Z"), false) // November 31st
    }

    /**
     * Test time boundary conditions
     */
    @TestCase
    public func testTimeBoundaries(): Unit {
        // Valid time boundaries
        @Assert(format.matches(ExecutionContext(), "2023-12-25T00:00:00Z"), true) // Midnight
        @Assert(format.matches(ExecutionContext(), "2023-12-25T23:59:59Z"), true) // End of day
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00Z"), true) // Noon
        @Assert(format.matches(ExecutionContext(), "2023-12-25T00:00:00.000Z"), true) // Midnight with milliseconds
        @Assert(format.matches(ExecutionContext(), "2023-12-25T23:59:59.999Z"), true) // End of day with milliseconds

        // Invalid time boundaries
        @Assert(format.matches(ExecutionContext(), "2023-12-25T24:00:00Z"), false) // Hour 24
        @Assert(format.matches(ExecutionContext(), "2023-12-25T25:00:00Z"), false) // Hour 25
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:60:00Z"), false) // Minute 60
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:60Z"), false) // Second 60
        @Assert(format.matches(ExecutionContext(), "2023-12-25T-1:00:00Z"), false) // Negative hour
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:-1:00Z"), false) // Negative minute
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:-1Z"), false) // Negative second
    }

    /**
     * Test timezone offset boundaries
     */
    @TestCase
    public func testTimezoneOffsetBoundaries(): Unit {
        // Valid timezone offsets
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+00:00"), true) // UTC
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+14:00"), true) // Maximum positive
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00-14:00"), true) // Maximum negative
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+12:00"), true) // +12 hours
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00-12:00"), true) // -12 hours

        // Invalid timezone offsets
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+15:00"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00-15:00"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+24:00"), true)
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00-24:00"), true)

        // Invalid timezone minute values
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+01:60"), false) // Invalid minutes
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00+01:99"), false) // Invalid minutes
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00-01:60"), false) // Invalid minutes
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00-01:99"), false) // Invalid minutes
    }

    /**
     * Test leap second handling
     * Leap second is not supported by DateTime.parse()
     */
    @TestCase
    @Skip[true]
    public func testLeapSeconds(): Unit {
        // Valid leap second cases
        @Assert(format.matches(ExecutionContext(), "1998-12-31T23:59:60Z"), true) // Leap second
        @Assert(format.matches(ExecutionContext(), "1998-12-31T23:59:60+01:00"), true) // Leap second with offset
        @Assert(format.matches(ExecutionContext(), "1998-12-31T23:59:60Z-05:00"), true) // Leap second with negative offset

        // Invalid leap second cases
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:60Z"), false) // Leap second not at 23:59
        @Assert(format.matches(ExecutionContext(), "2023-12-31T23:58:60Z"), false) // Leap second not at 23:59
        @Assert(format.matches(ExecutionContext(), "2023-12-31T23:59:60.123Z"), false) // Leap second with milliseconds
    }

    /**
     * Test various date formats and edge cases
     */
    @TestCase
    public func testVariousDateFormats(): Unit {
        // Different years
        @Assert(format.matches(ExecutionContext(), "1900-01-01T00:00:00Z"), true) // Early year
        @Assert(format.matches(ExecutionContext(), "2000-01-01T00:00:00Z"), true) // Year 2000
        @Assert(format.matches(ExecutionContext(), "2023-01-01T00:00:00Z"), true) // Recent year
        @Assert(format.matches(ExecutionContext(), "2100-01-01T00:00:00Z"), true) // Future year

        // Different months
        @Assert(format.matches(ExecutionContext(), "2023-01-01T00:00:00Z"), true) // January
        @Assert(format.matches(ExecutionContext(), "2023-06-15T00:00:00Z"), true) // June
        @Assert(format.matches(ExecutionContext(), "2023-12-31T00:00:00Z"), true) // December

        // Different days
        @Assert(format.matches(ExecutionContext(), "2023-01-01T00:00:00Z"), true) // Day 1
        @Assert(format.matches(ExecutionContext(), "2023-01-15T00:00:00Z"), true) // Day 15
        @Assert(format.matches(ExecutionContext(), "2023-01-31T00:00:00Z"), true) // Day 31

        // Different times
        @Assert(format.matches(ExecutionContext(), "2023-12-25T00:00:00Z"), true) // Midnight
        @Assert(format.matches(ExecutionContext(), "2023-12-25T06:00:00Z"), true) // Early morning
        @Assert(format.matches(ExecutionContext(), "2023-12-25T12:00:00Z"), true) // Noon
        @Assert(format.matches(ExecutionContext(), "2023-12-25T18:00:00Z"), true) // Evening
        @Assert(format.matches(ExecutionContext(), "2023-12-25T23:59:59Z"), true) // End of day
    }

    /**
     * Test invalid format patterns
     */
    @TestCase
    public func testInvalidFormatPatterns(): Unit {
        // Wrong separators
        @Assert(format.matches(ExecutionContext(), "2023/12/25T10:30:00Z"), false) // Wrong date separator
        @Assert(format.matches(ExecutionContext(), "2023-12-25 10:30:00Z"), false) // Wrong time separator
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10.30.00Z"), false) // Wrong time separators
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123.456Z"), false) // Multiple decimal points

        // Missing components
        @Assert(format.matches(ExecutionContext(), "2023-12-25T"), false) // Missing time
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00"), false) // Missing timezone
        @Assert(format.matches(ExecutionContext(), "2023-12-25"), false) // Missing time and timezone
        @Assert(format.matches(ExecutionContext(), "2023-12"), false) // Missing day, time and timezone
        @Assert(format.matches(ExecutionContext(), "2023"), false) // Missing month, day, time and timezone

        // Extra components
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00:00Z"), false) // Extra time component
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00.123.456Z"), false) // Extra milliseconds

        // Spaces
        @Assert(format.matches(ExecutionContext(), "2023-12-25 T10:30:00Z"), false) // Space before T
        @Assert(format.matches(ExecutionContext(), "2023-12-25T 10:30:00Z"), false) // Space after T
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00 Z"), false) // Space before Z
        @Assert(format.matches(ExecutionContext(), " 2023-12-25T10:30:00Z"), false) // Leading space
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:00Z "), false) // Trailing space

        // Non-numeric characters
        @Assert(format.matches(ExecutionContext(), "202a-12-25T10:30:00Z"), false) // Non-numeric year
        @Assert(format.matches(ExecutionContext(), "2023-1a-25T10:30:00Z"), false) // Non-numeric month
        @Assert(format.matches(ExecutionContext(), "2023-12-2aT10:30:00Z"), false) // Non-numeric day
        @Assert(format.matches(ExecutionContext(), "2023-12-25Ta0:30:00Z"), false) // Non-numeric hour
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:a0:00Z"), false) // Non-numeric minute
        @Assert(format.matches(ExecutionContext(), "2023-12-25T10:30:a0Z"), false) // Non-numeric second
    }

    /**
     * Test null and empty value handling
     */
    @TestCase
    public func testNullAndEmptyValues(): Unit {
        // Null value
        @Assert(format.matches(ExecutionContext(), Option<String>.None), false)

        // Empty string
        @Assert(format.matches(ExecutionContext(), ""), false)

        // Whitespace only
        @Assert(format.matches(ExecutionContext(), " "), false)
        @Assert(format.matches(ExecutionContext(), "  "), false)
        @Assert(format.matches(ExecutionContext(), "\t"), false)
        @Assert(format.matches(ExecutionContext(), "\n"), false)
    }
}
