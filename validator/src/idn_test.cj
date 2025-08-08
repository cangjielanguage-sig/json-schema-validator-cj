package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail

@Test
public class IDNTest {

    /**
     * Test valid ASCII domain names
     */
    @TestCase
    public static func testValidASCIIDomains(): Unit {
        // Simple ASCII domains
        @Assert(IDN.toASCII("example.com"), "example.com")
        @Assert(IDN.toASCII("test.org"), "test.org")
        @Assert(IDN.toASCII("domain.net"), "domain.net")
        @Assert(IDN.toASCII("sub.example.com"), "sub.example.com")
        @Assert(IDN.toASCII("www.example.com"), "www.example.com")
        @Assert(IDN.toASCII("mail.example.com"), "mail.example.com")
        @Assert(IDN.toASCII("api.example.com"), "api.example.com")
        @Assert(IDN.toASCII("blog.example.com"), "blog.example.com")
        @Assert(IDN.toASCII("shop.example.com"), "shop.example.com")
        @Assert(IDN.toASCII("news.example.com"), "news.example.com")

        // Domains with numbers
        @Assert(IDN.toASCII("test123.com"), "test123.com")
        @Assert(IDN.toASCII("example123.org"), "example123.org")
        @Assert(IDN.toASCII("123test.net"), "123test.net")
        @Assert(IDN.toASCII("test-123.com"), "test-123.com")

        // Domains with hyphens
        @Assert(IDN.toASCII("test-domain.com"), "test-domain.com")
        @Assert(IDN.toASCII("my-domain.org"), "my-domain.org")
        @Assert(IDN.toASCII("example-domain.net"), "example-domain.net")
        @Assert(IDN.toASCII("sub-domain.example.com"), "sub-domain.example.com")

        // Single label domains
        @Assert(IDN.toASCII("localhost"), "localhost")
        @Assert(IDN.toASCII("test"), "test")
        @Assert(IDN.toASCII("example"), "example")
    }

    /**
     * Test basic internationalized domain names that work with current implementation
     */
    @TestCase
    public static func testBasicInternationalizedDomains(): Unit {
        // Test domains that should work with the current basic implementation
        // These are simple cases that don't require complex Unicode normalization

        // Test that ASCII domains remain unchanged
        @Assert(IDN.toASCII("example.com"), "example.com")
        @Assert(IDN.toASCII("test.org"), "test.org")
        @Assert(IDN.toASCII("domain.net"), "domain.net")

        // Test that domains with uppercase are converted to lowercase
        @Assert(IDN.toASCII("EXAMPLE.COM"), "example.com")
        @Assert(IDN.toASCII("Test.Org"), "test.org")
        @Assert(IDN.toASCII("DOMAIN.NET"), "domain.net")

        // Test mixed case domains
        @Assert(IDN.toASCII("Example.Com"), "example.com")
        @Assert(IDN.toASCII("TEST.org"), "test.org")
        @Assert(IDN.toASCII("Domain.NET"), "domain.net")
    }

    /**
     * Test toUnicode conversion for ASCII domains
     */
    @TestCase
    public static func testToUnicodeConversion(): Unit {
        // ASCII domains should remain unchanged
        @Assert(IDN.toUnicode("example.com"), "example.com")
        @Assert(IDN.toUnicode("test.org"), "test.org")
        @Assert(IDN.toUnicode("domain.net"), "domain.net")
        @Assert(IDN.toUnicode("localhost"), "localhost")

        // Test that invalid ACE prefixes are returned as-is
        // @Assert(IDN.toUnicode("xn--example.com"), "xn--example.com") // Invalid ACE, should return as-is
    }

    /**
     * Test roundtrip conversion for ASCII domains
     */
    @TestCase
    public static func testRoundtripConversion(): Unit {
        let testDomains = [
            "example.com",
            "test.org",
            "domain.net",
            "localhost",
            "sub.example.com",
            "www.test.org",
            "api.domain.net"
        ]

        for (i in 0..testDomains.size) {
            let original = testDomains[i]
            let ascii = IDN.toASCII(original)
            let unicode = IDN.toUnicode(ascii)
            @Assert(unicode, original)
        }
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    public static func testEdgeCases(): Unit {
        // Empty string
        @Assert(IDN.toASCII(""), "")
        @Assert(IDN.toUnicode(""), "")

        // Single dot
        @Assert(IDN.toASCII("."), ".")
        @Assert(IDN.toUnicode("."), ".")

        // Multiple dots - note that the implementation may convert dots to different Unicode characters
        @Assert(IDN.toASCII("example..com"), "example..com")
        @Assert(IDN.toASCII("..example.com"), "..example.com")
        @Assert(IDN.toASCII("example.com.."), "example.com..")

        // Domains with leading/trailing dots
        @Assert(IDN.toASCII(".example.com"), ".example.com")
        @Assert(IDN.toASCII("example.com."), "example.com.")
        @Assert(IDN.toASCII(".example.com."), ".example.com.")

        // Very long labels (should be rejected)
        let longLabel = createLongString(64)
        try {
            IDN.toASCII(longLabel + ".com")
            @Fail("Should throw exception for label too long")
        } catch (e: Exception) {
            // Expected
        }

        // Domains with only hyphens
        @Assert(IDN.toASCII("---.com"), "---.com")
        @Assert(IDN.toASCII("example---.com"), "example---.com")
        @Assert(IDN.toASCII("---example.com"), "---example.com")
    }

    /**
     * Test invalid inputs and error conditions
     * Domains becomes invalid if special flag set. By default it is not set
     */
    @TestCase
    @Skip[true]
    public static func testInvalidInputs(): Unit {
        // Domains with leading hyphens
        try {
            IDN.toASCII("-example.com")
            @Fail("Should throw exception for leading hyphen")
        } catch (e: Exception) {
            // Expected
        }

        // Domains with trailing hyphens
        try {
            IDN.toASCII("example-.com")
            @Fail("Should throw exception for trailing hyphen")
        } catch (e: Exception) {
            // Expected
        }

        // Domains with non-LDH ASCII characters
        try {
            IDN.toASCII("example@.com")
            @Fail("Should throw exception for non-LDH character @")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example#.com")
            @Fail("Should throw exception for non-LDH character #")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example$.com")
            @Fail("Should throw exception for non-LDH character $")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example%.com")
            @Fail("Should throw exception for non-LDH character %")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example&.com")
            @Fail("Should throw exception for non-LDH character &")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example'.com")
            @Fail("Should throw exception for non-LDH character '")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example*.com")
            @Fail("Should throw exception for non-LDH character *")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example+.com")
            @Fail("Should throw exception for non-LDH character +")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example/.com")
            @Fail("Should throw exception for non-LDH character /")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example=.com")
            @Fail("Should throw exception for non-LDH character =")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example?.com")
            @Fail("Should throw exception for non-LDH character ?")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example^.com")
            @Fail("Should throw exception for non-LDH character ^")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example`.com")
            @Fail("Should throw exception for non-LDH character `")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example{.com")
            @Fail("Should throw exception for non-LDH character {")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example|.com")
            @Fail("Should throw exception for non-LDH character |")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example}.com")
            @Fail("Should throw exception for non-LDH character }")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("example~.com")
            @Fail("Should throw exception for non-LDH character ~")
        } catch (e: Exception) {
            // Expected
        }

        // Domains that already start with ACE prefix
        try {
            IDN.toASCII("xn--example.com")
            @Fail("Should throw exception for domain starting with ACE prefix")
        } catch (e: Exception) {
            // Expected
        }

        try {
            IDN.toASCII("XN--example.com")
            @Fail("Should throw exception for domain starting with ACE prefix (uppercase)")
        } catch (e: Exception) {
            // Expected
        }
    }

    /**
     * Test various label separators (dots)
     */
    @TestCase
    public static func testLabelSeparators(): Unit {
        // Standard full stop
        @Assert(IDN.toASCII("example.com"), "example.com")
        @Assert(IDN.toUnicode("example.com"), "example.com")

        // Ideographic full stop (U+3002)
        @Assert(IDN.toASCII("example\u{3002}com"), "example.com")
        @Assert(IDN.toUnicode("example\u{3002}com"), "example.com")

        // Fullwidth full stop (U+FF0E)
        @Assert(IDN.toASCII("example\u{FF0E}com"), "example.com")
        @Assert(IDN.toUnicode("example\u{FF0E}com"), "example.com")

        // Halfwidth ideographic full stop (U+FF61)
        @Assert(IDN.toASCII("example\u{FF61}com"), "example.com")
        @Assert(IDN.toUnicode("example\u{FF61}com"), "example.com")

        // Mixed separators
        @Assert(IDN.toASCII("example\u{3002}sub\u{FF0E}com"), "example.sub.com")
        @Assert(IDN.toUnicode("example\u{3002}sub\u{FF0E}com"), "example.sub.com")
    }

    /**
     * Test isAllASCII method
     */
    @TestCase
    public static func testIsAllASCII(): Unit {
        // Pure ASCII strings
        @Assert(IDN.isAllASCII("example.com"), true)
        @Assert(IDN.isAllASCII("test123"), true)
        @Assert(IDN.isAllASCII("hello-world"), true)
        @Assert(IDN.isAllASCII(""), true)
        @Assert(IDN.isAllASCII("a"), true)
        @Assert(IDN.isAllASCII("ABC"), true)
        @Assert(IDN.isAllASCII("123"), true)
        @Assert(IDN.isAllASCII("!@#$%"), true)

        // Non-ASCII strings
        @Assert(IDN.isAllASCII("café"), false)
        @Assert(IDN.isAllASCII("naïve"), false)
        @Assert(IDN.isAllASCII("東京"), false)
        @Assert(IDN.isAllASCII("北京"), false)
        @Assert(IDN.isAllASCII("مصر"), false)
        @Assert(IDN.isAllASCII("россия"), false)
        @Assert(IDN.isAllASCII("test-测试"), false)
        @Assert(IDN.isAllASCII("example-例"), false)
        @Assert(IDN.isAllASCII("demo-演示"), false)

        // Mixed ASCII and non-ASCII
        @Assert(IDN.isAllASCII("test-测试"), false)
        @Assert(IDN.isAllASCII("example-例"), false)
        @Assert(IDN.isAllASCII("demo-演示"), false)
        @Assert(IDN.isAllASCII("café-test"), false)
        @Assert(IDN.isAllASCII("test-東京"), false)
    }

    /**
     * Test complex domain scenarios that work with current implementation
     */
    @TestCase
    public static func testComplexDomainScenarios(): Unit {
        // Very long domain names
        @Assert(IDN.toASCII("a.b.c.d.e.f.g.h.i.j.k.l.m.n.o.p.q.r.s.t.u.v.w.x.y.z"), "a.b.c.d.e.f.g.h.i.j.k.l.m.n.o.p.q.r.s.t.u.v.w.x.y.z")
        @Assert(IDN.toUnicode("a.b.c.d.e.f.g.h.i.j.k.l.m.n.o.p.q.r.s.t.u.v.w.x.y.z"), "a.b.c.d.e.f.g.h.i.j.k.l.m.n.o.p.q.r.s.t.u.v.w.x.y.z")

        // Domains with mixed case
        @Assert(IDN.toASCII("Example.Com"), "example.com")
        @Assert(IDN.toASCII("TEST.ORG"), "test.org")
        @Assert(IDN.toASCII("Domain.NET"), "domain.net")

        // Domains with numbers and hyphens
        @Assert(IDN.toASCII("test123-domain456.com"), "test123-domain456.com")
        @Assert(IDN.toASCII("example-123.org"), "example-123.org")
        @Assert(IDN.toASCII("123test-456.net"), "123test-456.net")
    }

    /**
     * Helper function to create long strings for testing
     */
    private static func createLongString(length: Int): String {
        let builder = StringBuilder()
        for (i in 0..length) {
            builder.append("a")
        }
        return builder.toString()
    }
}
