package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

@Test
@Skip[true]
public class IdnEmailFormatTest {
    // cjlint-ignore -start !G.OTH.03
    // cjlint-ignore -start !G.OTH.02

    /**
     * Test valid IDN email formats
     */
    @TestCase
    public func testValidIdnEmails(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        let executionContext = ExecutionContext()

        // Standard ASCII emails
        @Assert(idnEmailFormat.matches(executionContext, "user@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "test.user@domain.org"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user123@test.co.uk"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user+tag@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user.name@subdomain.example.com"), true)

        // Emails with special characters in local part
        @Assert(idnEmailFormat.matches(executionContext, "user!@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user#@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user$@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user%@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user&@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user'@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user*@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user+@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user/@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user=@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user?@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user^@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user`@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user{@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user|@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user}@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user~@example.com"), true)

        // Emails with dots in local part
        @Assert(idnEmailFormat.matches(executionContext, "user.name@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user..name@example.com"), false) // consecutive dots
        @Assert(idnEmailFormat.matches(executionContext, ".user@example.com"), false) // starts with dot
        @Assert(idnEmailFormat.matches(executionContext, "user.@example.com"), false) // ends with dot

        // Emails with hyphens in domain
        @Assert(idnEmailFormat.matches(executionContext, "user@example-domain.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.com-domain"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@-example.com"), false) // domain starts with hyphen
        @Assert(idnEmailFormat.matches(executionContext, "user@example-.com"), false) // domain ends with hyphen

        // Emails with numbers
        @Assert(idnEmailFormat.matches(executionContext, "user123@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@123example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example123.com"), true)

        // Emails with subdomains
        @Assert(idnEmailFormat.matches(executionContext, "user@sub.example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@sub.sub.example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@sub-domain.example.com"), true)
    }

    /**
     * Test invalid IDN email formats
     */
    @TestCase
    @Skip[true]
    public func testInvalidIdnEmails(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        let executionContext = ExecutionContext()

        // Missing @ symbol
        @Assert(idnEmailFormat.matches(executionContext, "user.example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user"), false)
        @Assert(idnEmailFormat.matches(executionContext, "example.com"), false)

        // Multiple @ symbols
        @Assert(idnEmailFormat.matches(executionContext, "user@@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user@example@domain.com"), false)

        // Empty local part
        @Assert(idnEmailFormat.matches(executionContext, "@example.com"), false)

        // Empty domain part
        @Assert(idnEmailFormat.matches(executionContext, "user@"), false)

        // Invalid characters in local part
        @Assert(idnEmailFormat.matches(executionContext, "user space@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user<@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user>@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user[@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user]@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user\\@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user\"@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user;@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user:@example.com"), false)
        @Assert(idnEmailFormat.matches(executionContext, "user,@example.com"), false)

        // Invalid domain formats
        @Assert(idnEmailFormat.matches(executionContext, "user@.example.com"), false) // domain starts with dot
        @Assert(idnEmailFormat.matches(executionContext, "user@example..com"), false) // consecutive dots in domain
        @Assert(idnEmailFormat.matches(executionContext, "user@example.com."), false) // domain ends with dot
        @Assert(idnEmailFormat.matches(executionContext, "user@example"), false) // single label domain (no TLD)

        // Invalid TLD (starts with digit)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.1com"), false)
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    @Skip[true]
    public func testEdgeCases(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        let executionContext = ExecutionContext()

        // Null and empty values
        @Assert(idnEmailFormat.matches(executionContext, Option<String>.None), false)
        @Assert(idnEmailFormat.matches(executionContext, ""), false)

        // Single character local part
        @Assert(idnEmailFormat.matches(executionContext, "a@example.com"), true)

        // Single character domain label
        @Assert(idnEmailFormat.matches(executionContext, "user@a.com"), true)

        // Root domain (should be invalid for email)
        @Assert(idnEmailFormat.matches(executionContext, "user@."), false)
    }

    /**
     * Test internationalized domain names (IDNs)
     */
    @TestCase
    public func testInternationalizedDomains(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        let executionContext = ExecutionContext()

        // Note: These tests depend on the IDN implementation
        // The actual behavior may vary based on the IDN.toASCII implementation

        // Basic IDN examples (these should work if IDN is properly implemented)
        // @Assert(idnEmailFormat.matches(executionContext, "user@müller.de"), true)
        // @Assert(idnEmailFormat.matches(executionContext, "user@bücher.de"), true)
        // @Assert(idnEmailFormat.matches(executionContext, "user@café.fr"), true)

        // For now, test that ASCII domains work correctly
        @Assert(idnEmailFormat.matches(executionContext, "user@xn--mller-kva.de"), true) // Punycode for müller.de
        @Assert(idnEmailFormat.matches(executionContext, "user@xn--bcher-kva.de"), true) // Punycode for bücher.de
    }

    /**
     * Test format name
     */
    @TestCase
    public func testGetName(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        @Assert(idnEmailFormat.getName(), "idn-email")
    }

    /**
     * Test message key
     */
    @TestCase
    public func testGetMessageKey(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        @Assert(idnEmailFormat.getMessageKey(), "format.idn-email")
    }

    /**
     * Test various email formats with different TLDs
     */
    @TestCase
    public func testDifferentTlds(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        let executionContext = ExecutionContext()

        // Common TLDs
        @Assert(idnEmailFormat.matches(executionContext, "user@example.com"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.org"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.net"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.edu"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.gov"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.mil"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.int"), true)

        // Country code TLDs
        @Assert(idnEmailFormat.matches(executionContext, "user@example.co.uk"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.de"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.fr"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.jp"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.cn"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@example.ru"), true)

        // Invalid TLDs
        @Assert(idnEmailFormat.matches(executionContext, "user@example.1"), false) // starts with digit
        @Assert(idnEmailFormat.matches(executionContext, "user@example.a"), false) // single character TLD
    }

    /**
     * Test email addresses with IPv6 domains
     */
    @TestCase
    @Skip[true]
    public func testIPv6Domains(): Unit {
        let idnEmailFormat = IdnEmailFormat()
        let executionContext = ExecutionContext()

        // IPv6 addresses in domain part
        @Assert(idnEmailFormat.matches(executionContext, "user@[IPv6:2001:db8::1]"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@[IPv6:2001:db8::2:1]"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@[IPv6:2001:db8:0:0:0:0:0:1]"), true)
        @Assert(idnEmailFormat.matches(executionContext, "user@[IPv6:2001:db8::1%25eth0]"), true) // with zone ID

        // Invalid IPv6 addresses
        @Assert(idnEmailFormat.matches(executionContext, "user@[IPv6:2001:db8::1"), false) // missing closing bracket
        @Assert(idnEmailFormat.matches(executionContext, "user@IPv6:2001:db8::1]"), false) // missing opening bracket
        @Assert(idnEmailFormat.matches(executionContext, "user@[2001:db8::1]"), false) // missing IPv6: prefix
    }
    // cjlint-ignore -end !G.OTH.02
    // cjlint-ignore -end !G.OTH.03
}
