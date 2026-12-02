package jsonschemavalidator.utils

import std.collection.ArrayList
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.Fail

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

    @TestCase
    func reversedRunesEmptyReturnsNone() {
        let iter = reversedRunes("")
        @Assert(Option<Rune>.None, iter.next())
    }

    @TestCase
    func reversedRunesSingleAscii() {
        let iter = reversedRunes("a")
        match (iter.next()) {
            case Option<Rune>.Some(r) => @Assert(r, r'a')
            case Option<Rune>.None => @Fail("Expected rune")
        }
        @Assert(iter.next(), Option<Rune>.None)
    }

    @TestCase
    func reversedRunesMixedUnicodeSequence() {
        // Mix ASCII, Cyrillic and emoji symbols to exercise multibyte UTF-8 boundaries.
        let s = "AbБ🙂猫"
        let iter = reversedRunes(s)
        let collected = ArrayList<Rune>()
        while (let Some(r) <- iter.next()) {
            collected.add(r)
        }
        let expected = [
            r'猫',
            r'🙂',
            r'Б',
            r'b',
            r'A'
        ]
        let runes = collected.toArray()
        let runesSize = runes.size
        let expectedSize = expected.size
        @Assert(runesSize, expectedSize)
        var i: Int = 0
        while (i < runesSize) {
            @Assert(runes[i], expected[i])
            i++
        }
        @Assert(iter.next(), Option<Rune>.None)
    }
}
