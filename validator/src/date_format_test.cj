package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

@Test
public class DateFormatTest {

    /**
     * Test valid date formats
     */
    @TestCase
    public func testValidDates(): Unit {
        let dateFormat = DateFormat()
        let executionContext = ExecutionContext()

        // Valid ISO date formats
        @Assert(dateFormat.matches(executionContext, "2024-01-01"), true)
        @Assert(dateFormat.matches(executionContext, "2024-12-31"), true)
        @Assert(dateFormat.matches(executionContext, "0000-01-01"), true)
        @Assert(dateFormat.matches(executionContext, "9999-12-31"), true)
        @Assert(dateFormat.matches(executionContext, "2024-02-29"), true) // leap year
        @Assert(dateFormat.matches(executionContext, "1970-01-01"), true) // Unix epoch
    }

    /**
     * Test invalid date formats
     */
    @TestCase
    public func testInvalidDates(): Unit {
        let dateFormat = DateFormat()
        let executionContext = ExecutionContext() // TODO: Replace with proper mock when available

        // Invalid formats
        @Assert(dateFormat.matches(executionContext, "2024/01/01"), false) // wrong separator
        @Assert(dateFormat.matches(executionContext, "24-01-01"), false) // 2-digit year
        @Assert(dateFormat.matches(executionContext, "2024-1-1"), false) // no zero padding
        @Assert(dateFormat.matches(executionContext, "01-01-2024"), false) // wrong order
        @Assert(dateFormat.matches(executionContext, "2024-01-01T00:00:00"), false) // includes time

        // Invalid values
        @Assert(dateFormat.matches(executionContext, "2024-13-01"), false) // invalid month
        @Assert(dateFormat.matches(executionContext, "2024-01-32"), false) // invalid day
        @Assert(dateFormat.matches(executionContext, "2023-02-29"), false) // not a leap year

        // Completely invalid
        @Assert(dateFormat.matches(executionContext, "invalid"), false)
        @Assert(dateFormat.matches(executionContext, ""), false)
        @Assert(dateFormat.matches(executionContext, "2024"), false)
    }

    /**
     * Test year boundary conditions
     */
    @TestCase
    public func testYearBoundaries(): Unit {
        let dateFormat = DateFormat()
        let executionContext = ExecutionContext() // TODO: Replace with proper mock when available

        // Valid year boundaries
        @Assert(dateFormat.matches(executionContext, "0000-01-01"), true)
        @Assert(dateFormat.matches(executionContext, "9999-12-31"), true)

        // Invalid year boundaries (years outside 0-9999 range should be invalid)
        // Note: This depends on DateTime.parse behavior - it might not reject these
        // but our DateFormat should validate the year range
    }

    /**
     * Test format name
     */
    @TestCase
    public func testGetName(): Unit {
        let dateFormat = DateFormat()
        @Assert(dateFormat.getName(), "date")
    }

    /**
     * Test message key
     */
    @TestCase
    public func testGetMessageKey(): Unit {
        let dateFormat = DateFormat()
        @Assert(dateFormat.getMessageKey(), "format.date")
    }

    /**
     * Test edge cases and special dates
     */
    @TestCase
    public func testEdgeCases(): Unit {
        let dateFormat = DateFormat()
        let executionContext = ExecutionContext() // TODO: Replace with proper mock when available

        // Special dates
        @Assert(dateFormat.matches(executionContext, "2000-02-29"), true) // leap year 2000
        @Assert(dateFormat.matches(executionContext, "1900-02-29"), false) // not leap year (divisible by 100)
        @Assert(dateFormat.matches(executionContext, "2004-02-29"), true) // leap year

        // Month boundaries
        @Assert(dateFormat.matches(executionContext, "2024-01-31"), true)
        @Assert(dateFormat.matches(executionContext, "2024-04-30"), true)
        @Assert(dateFormat.matches(executionContext, "2024-04-31"), false) // April has only 30 days
    }
}
