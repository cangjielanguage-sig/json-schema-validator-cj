package hash_smith

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class HashingTest {

    @TestCase
    public func testSmearDeterministic(): Unit {
        let h1 = Hashing.smear(0)
        let h2 = Hashing.smear(0)
        @Assert(h1, h2)
    }

    @TestCase
    public func testSmearDifferentInputs(): Unit {
        let h0 = Hashing.smear(0)
        let h1 = Hashing.smear(1)
        let h42 = Hashing.smear(42)
        @Assert(h0 != h1, true)
        @Assert(h0 != h42, true)
        @Assert(h1 != h42, true)
    }

    @TestCase
    public func testSmearedHashString(): Unit {
        let h1 = Hashing.smearedHash("hello")
        let h2 = Hashing.smearedHash("hello")
        @Assert(h1, h2)
        let h3 = Hashing.smearedHash("world")
        @Assert(h1 != h3, true)
    }

    @TestCase
    public func testSmearedHashInt(): Unit {
        let h1 = Hashing.smearedHash(100)
        let h2 = Hashing.smearedHash(100)
        @Assert(h1, h2)
        @Assert(Hashing.smearedHash(101) != h1, true)
    }
}
