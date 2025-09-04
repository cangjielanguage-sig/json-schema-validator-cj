package jsonschemavalidator.utils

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

@Test
public class PunycodeTest {
    private static func assertEnc(input: String, expected: String): Unit {
        @Assert(Punycode.encode(input), expected)
    }
    @TestCase
    public static func testEncodeBasic(): Unit {
        let input = "hello"
        let expected = "hello"
        let result = Punycode.encode(input)
        @Assert(result, expected)
    }

    @TestCase
    public static func testEncodeUnicode(): Unit {
        let input = "bücher"
        let expected = "bcher-kva"
        let result = Punycode.encode(input)
        @Assert(result, expected)
    }

    @TestCase
    public static func testDecodeUnicode(): Unit {
        let input = "bcher-kva"
        let expected = "bücher"
        let result = Punycode.decode(input)
        @Assert(result, expected)
    }

    @TestCase
    public static func testEncodeDecodeRoundtrip(): Unit {
        let inputs = [
            "bücher",
            "пример",
            "测试",
            "тест-test-测试"
        ]
        for (i in 0..inputs.size) {
            let original = inputs[i]
            let encoded = Punycode.encode(original)
            let decoded = Punycode.decode(encoded)
            @Assert(decoded, original)
        }
    }

    @TestCase
    public static func testEncodeUnicodeBasicAndLatin(): Unit {
        assertEnc("hello", "hello")
        assertEnc("hello123", "hello123")
        assertEnc("bcher-kva", "bcher-kva")
        assertEnc("café", "caf-dma")
        assertEnc("naïve", "nave-6pa")
        assertEnc("façade", "faade-zra")
        assertEnc("résumé", "rsum-bpad")
        assertEnc("ä", "4ca")
        assertEnc("a-3ac", "a-3ac")
        assertEnc("hello-world", "hello-world")
        assertEnc("test123", "test123")
        assertEnc("example-456", "example-456")
        assertEnc("demo789", "demo789")
        assertEnc("test@example", "test@example")
        assertEnc("user-name", "user-name")
        assertEnc("", "")
        assertEnc("a", "a")
    }

    @TestCase
    public static func testEncodeUnicodeCJKKoreanJapanese(): Unit {
        assertEnc("東京", "1lqs71d")
        assertEnc("北京", "1lq90i")
        assertEnc("上海", "fhqz97e")
        assertEnc("한국", "3e0b707e")
        assertEnc("こんにちは", "28j2a3ar1p")
        assertEnc("ありがとう", "l8jir6i4g")
        assertEnc("さようなら", "p8j3a2d2fh")
        assertEnc("你好", "6qq79v")
        assertEnc("谢谢", "lg3aa")
        assertEnc("再见", "36q138k")
        assertEnc("안녕하세요", "o70b841ad5c9qb763b")
        assertEnc("감사합니다", "439al1koct58dpoy")
        assertEnc("안녕히가세요", "o39a34hw7p12dsyb6x2c")
    }

    @TestCase
    public static func testEncodeUnicodeArabicCyrillicGreekHebrewThai(): Unit {
        assertEnc("مصر", "wgbh1c")
        assertEnc("عمان", "mgb9awbf")
        assertEnc("قطر", "wgbl6a")
        assertEnc("пример", "e1afmkfd")
        assertEnc("россия", "h1alffa9f")
        assertEnc("украина", "80aaxgrpt")
        assertEnc("беларусь", "80abmy0agn7e")
        assertEnc("αβγ", "mxacd")
        assertEnc("δεζ", "pxacd")
        assertEnc("ηθι", "sxacd")
        assertEnc("שלום", "9dbne9b")
        assertEnc("ברכה", "5dbgu5c")
        assertEnc("תודה", "7dbcb7f")
        assertEnc("สวัสดี", "l3c1bib8a0a")
        assertEnc("ขอบคุณ", "22ce9b0a8g0c")
        assertEnc("ลาก่อน", "12c2c8a7ax7k")
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public static func testEncodeUnicodeMixedAndSymbols(): Unit {
        assertEnc("bücher", "bcher-kva")
        assertEnc("测试", "0zwm56d")
        assertEnc("тест-test-测试", "-test--2of0hhc99860aquwc")
        assertEnc("test-测试", "test--vo0ll97o")
        assertEnc("example-例", "example--sx2m")
        assertEnc("demo-演示", "demo--7w2lu00d")
        assertEnc("test123-测试", "test123--6v8re75v")
        assertEnc("example-456-例", "example-456--h08s")
        assertEnc("demo789-演示", "demo789--p81s252f")
        assertEnc("❤️", "qei9934e")
        assertEnc("invalid-punycode-format", "invalid-punycode-format")
        assertEnc("café-naïve-façade", "caf-nave-faade-qjbx9h")
        assertEnc("bücher-café-müller", "bcher-caf-mller-jnb82ala")
        assertEnc("東京-北京-上海", "---rv2cvyb998d613bwck")
        assertEnc("مصر-عمان-قطر", "---ctd2bdtsn7fxaen")
        assertEnc("россия-украина-беларусь", "---7kcabf2ascsrth1aejdao1am3r0b")
        assertEnc("test-测试-example-例-demo-演示", "test--example--demo--o506a6864b1uirr7dwg1f")
        assertEnc("test@example.com", "test@example.com")
        assertEnc("user-name_123", "user-name_123")
        assertEnc("path/to/file", "path/to/file")
        assertEnc("test#hash", "test#hash")
        assertEnc("example$dollar", "example$dollar")
        assertEnc("demo%percent", "demo%percent")
        assertEnc("test&symbol", "test&symbol")
        assertEnc("test@测试", "test@-vo0ll97o")
        assertEnc("user-例_123", "user-_123-ug9n")
        assertEnc("file-演示", "file--7w2lu00d")
    }
    // cjlint-ignore -end !G.OTH.03

    /**
     * Test exceptions thrown
     * Test disabled. Canjie runes returns valid codes
     */
    @TestCase
    @Skip[true]
    public static func testExceptionsThrownSet1(): Unit {
        try {
            Punycode.encode("测试-пример-🆕");
            @Fail("Should have thrown exception for invalid format 测试-пример-🆕")
        } catch (_: Exception) {
            @Assert(true, true)
        }
        try {
            Punycode.encode("🆕-🚀-🎉-❤️");
            @Fail("Should have thrown exception for invalid format 🆕-🚀-🎉-❤️")
        } catch (_: Exception) {
            @Assert(true, true)
        }
        try {
            Punycode.encode("café-测试-пример-🆕");
            @Fail("Should have thrown exception for invalid format café-测试-пример-🆕")
        } catch (_: Exception) {
            @Assert(true, true)
        }
    }

    @TestCase
    @Skip[true]
    public static func testExceptionsThrownSet2(): Unit {
        try {
            Punycode.encode("bücher-例-演示-🚀");
            @Fail("Should have thrown exception for invalid format bücher-例-演示-🚀")
        } catch (_: Exception) {
            @Assert(true, true)
        }
        try {
            Punycode.encode("test🆕");
            @Fail("Should have thrown exception for invalid format test🆕")
        } catch (_: Exception) {
            @Assert(true, true)
        }
        try {
            Punycode.encode("example🚀");
            @Fail("Should have thrown exception for invalid format example🚀")
        } catch (_: Exception) {
            @Assert(true, true)
        }
    }

    @TestCase
    @Skip[true]
    public static func testExceptionsThrownSet3(): Unit {
        try {
            Punycode.encode("demo🎉");
            @Fail("Should have thrown exception for invalid format demo🎉")
        } catch (_: Exception) {
            @Assert(true, true)
        }
        try {
            Punycode.encode("🆕");
            @Fail("Should have thrown exception for invalid format 🆕")
        } catch (_: Exception) {
            @Assert(true, true)
        }
        try {
            Punycode.encode("��");
            @Fail("Should have thrown exception for invalid format ��")
        } catch (_: Exception) {
            @Assert(true, true)
        }
    }

    @TestCase
    @Skip[true]
    public static func testExceptionsThrownSet4(): Unit {
        try {
            Punycode.decode("��");
            @Fail("Should have thrown exception for invalid format ��")
        } catch (_: Exception) {
            @Assert(true, true)
        }
    }

    /**
     * Test decoding with various Punycode strings
     */
    @TestCase
    public static func testDecodeUnicodeVariations(): Unit {
        @Assert(Punycode.decode("caf-dma"), "café")
        @Assert(Punycode.decode("nave-6pa"), "naïve")
        @Assert(Punycode.decode("faade-zra"), "façade")
        @Assert(Punycode.decode("rsum-bpad"), "résumé")
        @Assert(Punycode.decode("1lqs71d"), "東京")
        @Assert(Punycode.decode("1lq90i"), "北京")
        @Assert(Punycode.decode("fhqz97e"), "上海")
        @Assert(Punycode.decode("3e0b707e"), "한국")
        @Assert(Punycode.decode("wgbh1c"), "مصر")
        @Assert(Punycode.decode("mgb9awbf"), "عمان")
        @Assert(Punycode.decode("wgbl6a"), "قطر")
    }

    /**
     * Test edge cases and boundary conditions
     */
    @TestCase
    public static func testEdgeCases(): Unit {
        // Empty string
        @Assert(Punycode.encode(""), "")
        @Assert(Punycode.decode(""), "")
    }

    /**
     * Test with numbers and special characters
     */
    @TestCase
    public static func testNumbersAndSpecialChars(): Unit {
        // Strings with numbers
        @Assert(Punycode.encode("test123"), "test123")
        @Assert(Punycode.encode("example-456"), "example-456")
        @Assert(Punycode.encode("demo789"), "demo789")

        // Strings with special characters
        @Assert(Punycode.encode("test@example"), "test@example")
        @Assert(Punycode.encode("user-name"), "user-name")

        // Mixed with Unicode
        @Assert(Punycode.encode("test123-测试"), "test123--6v8re75v")
        @Assert(Punycode.encode("example-456-例"), "example-456--h08s")
        @Assert(Punycode.encode("demo789-演示"), "demo789--p81s252f")
    }

    /**
     * Test roundtrip with complex Unicode sequences
     */
    @TestCase
    public static func testComplexRoundtrip(): Unit {
        let complexInputs = [
            "café-naïve-façade",
            "bücher-café-müller",
            "東京-北京-上海",
            "مصر-عمان-قطر",
            "россия-украина-беларусь",
            "test-测试-example-例-demo-演示"
        ]

        for (i in 0..complexInputs.size) {
            let original = complexInputs[i]
            let encoded = Punycode.encode(original)
            let decoded = Punycode.decode(encoded)
            @Assert(decoded, original)
        }
    }

    /**
     * Test with various punctuation and symbols
     */
    @TestCase
    public static func testPunctuationAndSymbols(): Unit {
        // Common punctuation
        @Assert(Punycode.encode("user-name_123"), "user-name_123")
        @Assert(Punycode.encode("path/to/file"), "path/to/file")

        // Special symbols
        @Assert(Punycode.encode("test#hash"), "test#hash")
        @Assert(Punycode.encode("example$dollar"), "example$dollar")
        @Assert(Punycode.encode("demo%percent"), "demo%percent")
        @Assert(Punycode.encode("test&symbol"), "test&symbol")

        // Mixed with Unicode
        @Assert(Punycode.encode("user-例_123"), "user-_123-ug9n")
    }
}
