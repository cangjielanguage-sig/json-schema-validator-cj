package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class OutputUnitDataTest {
    @TestCase
    public func testFormat(): Unit {
        var result = OutputUnitData.formatMessage("hello:")
        @Assert(result, "")

        result = OutputUnitData.formatMessage("hello: ")
        @Assert(result, "")

        result = OutputUnitData.formatMessage("hello:     ")
        @Assert(result, "")

        result = OutputUnitData.formatMessage("hello:     world")
        @Assert(result, "world")
    }
}
