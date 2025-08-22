package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unicode.UnicodeRuneExtension

@Test
public class DomainValidatorTest {
    @TestCase
    public func testLowerCase(): Unit {
        let russianUpperCasedText = "бумЙтрЁ"
        @Assert("бумйтрё", russianUpperCasedText.toLowerCase())

        let germanUpperCasedText = "\u{00c4}\u{00d6}\u{00dc}"
        @Assert("äöü", germanUpperCasedText.toLowerCase())
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public static func testValidDomains(): Unit {
        let domainsTestData: Array<(Option<String>, Bool)> = [
            ("a.ch", true),
            ("9.ch", true),
            ("az.ch", true),
            ("09.ch", true),
            ("9-1.ch", true),
            ("www.b\u{00fc}cher.ch", true),
            ("xn--d1abbgf6aiiy.xn--p1ai", true),
            ("президент.рф", true),
            ("www.xn--bcher-kva.ch", true),
            ("91-.ch", false),
            ("-.ch", false),
            (".org", false),
            (" apache.org ", false),
            ("apa che.org", false),
            ("-testdomain.name", false),
            ("testdomain-.name", false),
            ("---c.com", false),
            ("c--.com", false),
            ("apache.rog", false),
            ("http://www.apache.org", false),
            (" ", false),
            ("www.\u{FFFD}.ch", false),
            (Option<String>.None, false)
        ]

        let domainValidator = DomainValidator.getInstance(false)

        for ((testDomain, validationResult) in domainsTestData) {
            @Assert(validationResult , domainValidator.isValid(testDomain))
        }
    }

    @TestCase
    public static func testAllowLocalDomains(): Unit {
        let noLocal = DomainValidator.getInstance(false)
        let allowLocal = DomainValidator.getInstance(true)

        @Assert(false, noLocal.isValid("localhost.localdomain"))
        @Assert(false, noLocal.isValid("localhost"))

        @Assert(true, allowLocal.isValid("localhost.localdomain"))
        @Assert(true, allowLocal.isValid("localhost"))
        @Assert(true, allowLocal.isValid("hostname"))
        @Assert(true, allowLocal.isValid("machinename"))

        @Assert(true, allowLocal.isValid("apache.org"))
        @Assert(false, allowLocal.isValid(" apache.org "))
    }

    @TestCase
    public static func testTopLevelDomains(): Unit {
        let dv = DomainValidator.getInstance()
        @Assert(true, dv.isValidInfrastructureTld(".arpa"))
        @Assert(false, dv.isValidInfrastructureTld(".com"))

        @Assert(true, dv.isValidGenericTld(".name"))
        @Assert(false, dv.isValidGenericTld(".us"))

        @Assert(true, dv.isValidCountryCodeTld(".uk"))
        @Assert(false, dv.isValidCountryCodeTld(".org"))

        @Assert(true, dv.isValidTld(".COM"))
        @Assert(true, dv.isValidTld(".BiZ"))

        @Assert(false, dv.isValid(".nope"))
        @Assert(false, dv.isValid(""))
        @Assert(false, dv.isValid("  "))
    }
    // cjlint-ignore -end !G.OTH.03
}
