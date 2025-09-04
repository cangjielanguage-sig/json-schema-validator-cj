package jsonschemavalidator.utils

import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test

@Test
public class StringExtensionsTest {
    @TestCase
    public func testLowerCase1(): Unit {
        let upperCaseText = "бумЙтрЁ"
        let lowerCaseText = toLowerCase(upperCaseText)
        println("testLowerCase: ${upperCaseText} => ${lowerCaseText}")
        @Assert("бумйтрё", lowerCaseText)
    }

    @TestCase
    public func testLowerCase2(): Unit {
        let upperCaseText = "\u{00c4}\u{00d6}\u{00dc}"
        let lowerCaseText = toLowerCase(upperCaseText)
        println("testLowerCase: ${upperCaseText} => ${lowerCaseText}")
        @Assert("äöü", lowerCaseText)
    }
}
