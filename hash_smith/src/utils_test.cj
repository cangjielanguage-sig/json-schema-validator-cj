package hash_smith

import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class UtilsTest {

    @TestCase
    public func testCeilPow2(): Unit {
        @Assert(Utils.ceilPow2(0), 1)
        @Assert(Utils.ceilPow2(1), 1)
        @Assert(Utils.ceilPow2(2), 2)
        @Assert(Utils.ceilPow2(3), 4)
        @Assert(Utils.ceilPow2(4), 4)
        @Assert(Utils.ceilPow2(5), 8)
        @Assert(Utils.ceilPow2(7), 8)
        @Assert(Utils.ceilPow2(8), 8)
        @Assert(Utils.ceilPow2(9), 16)
        @Assert(Utils.ceilPow2(16), 16)
        @Assert(Utils.ceilPow2(17), 32)
    }

    @TestCase
    public func testCalcMaxLoad(): Unit {
        @Assert(Utils.calcMaxLoad(16, 0.5), 8)
        @Assert(Utils.calcMaxLoad(16, 0.875), 14)
        @Assert(Utils.calcMaxLoad(8, 0.75), 6)
        @Assert(Utils.calcMaxLoad(1, 0.5), 1)
    }

    @TestCase
    public func testValidateLoadFactorOk(): Unit {
        Utils.validateLoadFactor(0.5)
        Utils.validateLoadFactor(0.01)
        Utils.validateLoadFactor(0.99)
    }

    @TestCase
    public func testValidateLoadFactorZero(): Unit {
        @AssertThrows[IllegalArgumentException]({ Utils.validateLoadFactor(0.0) })
    }

    @TestCase
    public func testValidateLoadFactorOne(): Unit {
        @AssertThrows[IllegalArgumentException]({ Utils.validateLoadFactor(1.0) })
    }

    @TestCase
    public func testRandomCycle(): Unit {
        let cycle = RandomCycle(8)
        @Assert(cycle.start, 0)
        @Assert(cycle.step, 1)
        @Assert(cycle.mask, 7)
        @Assert(cycle.indexAt(0), 0)
        @Assert(cycle.indexAt(1), 1)
        @Assert(cycle.indexAt(7), 7)
        @Assert(cycle.indexAt(8), 0)
    }

    @TestCase
    public func testRandomCycleInvalidCapacity(): Unit {
        @AssertThrows[IllegalArgumentException]({ let _ = RandomCycle(7) })
    }
}
