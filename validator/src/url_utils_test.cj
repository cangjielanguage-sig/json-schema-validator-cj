package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail

@Test
public class UrlUtilsTest {
    @TestCase
    public func testToHexStringZero(): Unit {
        @Assert(UrlUtils.toHexString(0), "00")
    }

    @TestCase
    public func testToHexStringSingleDigit(): Unit {
        @Assert(UrlUtils.toHexString(5), "05")
        @Assert(UrlUtils.toHexString(10), "0A")
        @Assert(UrlUtils.toHexString(15), "0F")
    }

    @TestCase
    public func testToHexStringTwoDigits(): Unit {
        @Assert(UrlUtils.toHexString(16), "10")
        @Assert(UrlUtils.toHexString(32), "20")
        @Assert(UrlUtils.toHexString(255), "FF")
    }

    @TestCase
    public func testToHexStringLargeNumbers(): Unit {
        @Assert(UrlUtils.toHexString(256), "100")
        @Assert(UrlUtils.toHexString(4095), "FFF")
    }

    @TestCase
    public func testEncodeAsciiLetters(): Unit {
        @Assert(UrlUtils.encode("abc"), "abc")
        @Assert(UrlUtils.encode("ABC"), "ABC")
        @Assert(UrlUtils.encode("aZ"), "aZ")
    }

    @TestCase
    public func testEncodeDigits(): Unit {
        @Assert(UrlUtils.encode("123"), "123")
        @Assert(UrlUtils.encode("0"), "0")
        @Assert(UrlUtils.encode("9"), "9")
    }

    @TestCase
    public func testEncodeUnreservedCharacters(): Unit {
        @Assert(UrlUtils.encode("-"), "-")
        @Assert(UrlUtils.encode("."), ".")
        @Assert(UrlUtils.encode("_"), "_")
        @Assert(UrlUtils.encode("~"), "~")
        @Assert(UrlUtils.encode("-._~"), "-._~")
    }

    @TestCase
    public func testEncodeSpecialCharacters(): Unit {
        @Assert(UrlUtils.encode("*"), "%2A")
        @Assert(UrlUtils.encode(" "), "%20")
        @Assert(UrlUtils.encode("!"), "%21")
        @Assert(UrlUtils.encode("@"), "%40")
        @Assert(UrlUtils.encode("#"), "%23")
        @Assert(UrlUtils.encode("$"), "%24")
        @Assert(UrlUtils.encode("%"), "%25")
        @Assert(UrlUtils.encode("&"), "%26")
        @Assert(UrlUtils.encode("'"), "%27")
        @Assert(UrlUtils.encode("("), "%28")
        @Assert(UrlUtils.encode(")"), "%29")
        @Assert(UrlUtils.encode("+"), "%2B")
        @Assert(UrlUtils.encode(","), "%2C")
        @Assert(UrlUtils.encode("/"), "%2F")
        @Assert(UrlUtils.encode(":"), "%3A")
        @Assert(UrlUtils.encode(";"), "%3B")
        @Assert(UrlUtils.encode("="), "%3D")
        @Assert(UrlUtils.encode("?"), "%3F")
    }

    @TestCase
    public func testEncodeBrackets(): Unit {
        @Assert(UrlUtils.encode("["), "%5B")
        @Assert(UrlUtils.encode("]"), "%5D")
        @Assert(UrlUtils.encode("[]"), "%5B%5D")
    }

    @TestCase
    public func testEncodeMixedString(): Unit {
        @Assert(UrlUtils.encode("hello world"), "hello%20world")
        @Assert(UrlUtils.encode("user@test.local"), "user%40test.local")
        @Assert(UrlUtils.encode("path/to/file"), "path%2Fto%2Ffile")
    }

    @TestCase
    public func testEncodeQueryParameters(): Unit {
        @Assert(UrlUtils.encode("name=value"), "name%3Dvalue")
        @Assert(UrlUtils.encode("param1&param2"), "param1%26param2")
        @Assert(UrlUtils.encode("key=hello world"), "key%3Dhello%20world")
    }

    @TestCase
    public func testEncodeEmptyString(): Unit {
        @Assert(UrlUtils.encode(""), "")
    }

    @TestCase
    public func testEncodeUnicodeCharacters(): Unit {
        // Test 2-byte UTF-8 sequence (ñ = U+00F1)
        @Assert(UrlUtils.encode("ñ"), "%C3%B1")

        // Test 3-byte UTF-8 sequence (€ = U+20AC)
        @Assert(UrlUtils.encode("€"), "%E2%82%AC")

        // Test mixed ASCII and Unicode
        @Assert(UrlUtils.encode("café"), "caf%C3%A9")
    }

    @TestCase
    public func testEncodeComplexUrl(): Unit {
        let input = "https://test.local/path?name=John Doe&age=30"
        let expected = "https%3A%2F%2Ftest.local%2Fpath%3Fname%3DJohn%20Doe%26age%3D30"
        @Assert(UrlUtils.encode(input), expected)
    }

    @TestCase
    public func testEncodeRfc3986Examples(): Unit {
        // Examples from RFC 3986
        @Assert(UrlUtils.encode("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"), 
                "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
    }
}
