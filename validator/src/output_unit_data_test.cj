package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.TestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase

@Test
public class OutputUnitDataTest {
    @TestCase
    public func testFormat(): Unit {
        match (OutputUnitData.formatMessage("hello:")) {
            case AsString(value) => @Assert(value, "")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello: ")) {
            case AsString(value) => @Assert(value, "")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello:     ")) {
            case AsString(value) => @Assert(value, "")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello:     world")) {
            case AsString(value) => @Assert(value, "world")
            case _ => @Fail("Not a string!")
        }
    }
}
