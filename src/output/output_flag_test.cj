package jsonschemavalidator.output

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class OutputFlagTest {
    @TestCase
    public func isValidReturnsConstructorValue(): Unit {
        let ofTrue = OutputFlag(true)
        let ofFalse = OutputFlag(false)

        @Assert(true, ofTrue.isValid())
        @Assert(false, ofFalse.isValid())
    }

    @TestCase
    public func equalityAndInequality(): Unit {
        let a1 = OutputFlag(true)
        let a2 = OutputFlag(true)
        let b = OutputFlag(false)

        @Assert(true, a1 == a2)
        @Assert(false, a1 == b)
        @Assert(false, b == a1)
    }

    @TestCase
    public func hashCodeConsistencyForEqualObjects(): Unit {
        let a1 = OutputFlag(true)
        let a2 = OutputFlag(true)
        let b = OutputFlag(false)

        @Assert(a1.hashCode(), a2.hashCode())
        @Assert(false, a1.hashCode() == b.hashCode())
    }

    @TestCase
    public func toStringFormat(): Unit {
        let a = OutputFlag(true)
        let b = OutputFlag(false)

        @Assert("OutputFlag [valid=true]", a.toString())
        @Assert("OutputFlag [valid=false]", b.toString())
    }
}
