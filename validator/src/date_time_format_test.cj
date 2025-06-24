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
}
