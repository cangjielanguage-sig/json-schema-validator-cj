package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class UriReferenceFormatTest {
    // cjlint-ignore -start !G.OTH.03

    private let format = UriReferenceFormat()
    private let executionContext = ExecutionContext()

    @TestCase
    public func testUriShouldPass(): Unit {
        @Assert(format.matches(executionContext, Option.Some("https://test.com/assets/product.pdf")), true)
    }

    @TestCase
    public func testQueryWithBracketsShouldFail(): Unit {
        @Assert(format.matches(executionContext, Option.Some("https://test.com/assets/product.pdf?filter[test]=1")), false)
    }

    @TestCase
    public func testQueryWithEncodedBracketsShouldPass(): Unit {
        @Assert(format.matches(executionContext, Option.Some("https://test.com/assets/product.pdf?filter%5Btest%5D=1")), true)
    }

    @TestCase
    public func testIriShouldFail(): Unit {
        @Assert(format.matches(executionContext, Option.Some("https://test.com/assets/produktdatenblätter.pdf")), false)
    }

    @TestCase
    public func testNoAuthorityShouldPass(): Unit {
        @Assert(format.matches(executionContext, Option.Some("http://")), true)
    }

    @TestCase
    public func testNoSchemeNoAuthorityShouldPass(): Unit {
        @Assert(format.matches(executionContext, Option.Some("//")), true)
    }

    @TestCase
    public func testNoPathShouldPass(): Unit {
        @Assert(format.matches(executionContext, Option.Some("about:")), true)
    }

    // cjlint-ignore -end !G.OTH.03
}
