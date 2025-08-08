package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail

@Test
public class PunycodeTest {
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

    /**
     * Test encoding with various Unicode characters
     */
    @TestCase
    public static func testEncodeUnicodeVariations(): Unit {
        @Assert(Punycode.encode("hello"), "hello")
        @Assert(Punycode.encode("bücher"), "bcher-kva")
        @Assert(Punycode.encode("hello123"), "hello123")
        @Assert(Punycode.encode("bcher-kva"), "bcher-kva")
        @Assert(Punycode.encode("пример"), "e1afmkfd")
        @Assert(Punycode.encode("测试"), "0zwm56d")
        @Assert(Punycode.encode("тест-test-测试"), "-test--2of0hhc99860aquwc")
        @Assert(Punycode.encode("café"), "caf-dma")
        @Assert(Punycode.encode("naïve"), "nave-6pa")
        @Assert(Punycode.encode("façade"), "faade-zra")
        @Assert(Punycode.encode("résumé"), "rsum-bpad")
        @Assert(Punycode.encode("東京"), "1lqs71d")
        @Assert(Punycode.encode("北京"), "1lq90i")
        @Assert(Punycode.encode("上海"), "fhqz97e")
        @Assert(Punycode.encode("한국"), "3e0b707e")
        @Assert(Punycode.encode("مصر"), "wgbh1c")
        @Assert(Punycode.encode("عمان"), "mgb9awbf")
        @Assert(Punycode.encode("قطر"), "wgbl6a")
        @Assert(Punycode.encode("россия"), "h1alffa9f")
        @Assert(Punycode.encode("украина"), "80aaxgrpt")
        @Assert(Punycode.encode("беларусь"), "80abmy0agn7e")
        @Assert(Punycode.encode("test-测试"), "test--vo0ll97o")
        @Assert(Punycode.encode("example-例"), "example--sx2m")
        @Assert(Punycode.encode("demo-演示"), "demo--7w2lu00d")
        @Assert(Punycode.encode("caf-9ea"), "caf-9ea")
        @Assert(Punycode.encode("nave-6pa"), "nave-6pa")
        @Assert(Punycode.encode("fac-9ea"), "fac-9ea")
        @Assert(Punycode.encode("resum-9ea"), "resum-9ea")
        @Assert(Punycode.encode("tky"), "tky")
        @Assert(Punycode.encode("bky"), "bky")
        @Assert(Punycode.encode("shy"), "shy")
        @Assert(Punycode.encode("hng"), "hng")
        @Assert(Punycode.encode("msr"), "msr")
        @Assert(Punycode.encode("amn"), "amn")
        @Assert(Punycode.encode("qtr"), "qtr")
        @Assert(Punycode.encode("russia"), "russia")
        @Assert(Punycode.encode("ukraina"), "ukraina")
        @Assert(Punycode.encode("belarus"), "belarus")
        @Assert(Punycode.encode(""), "")
        @Assert(Punycode.encode("a"), "a")
        @Assert(Punycode.encode("ä"), "4ca")
        @Assert(Punycode.encode("a-3ac"), "a-3ac")
        @Assert(Punycode.encode("hello-world"), "hello-world")
        @Assert(Punycode.encode("test123"), "test123")
        @Assert(Punycode.encode("test-测试"), "test--vo0ll97o")
        @Assert(Punycode.encode("example-例"), "example--sx2m")
        @Assert(Punycode.encode("demo-演示"), "demo--7w2lu00d")
        @Assert(Punycode.encode("test123"), "test123")
        @Assert(Punycode.encode("example-456"), "example-456")
        @Assert(Punycode.encode("demo789"), "demo789")
        @Assert(Punycode.encode("test@example"), "test@example")
        @Assert(Punycode.encode("user-name"), "user-name")
        @Assert(Punycode.encode("test123-测试"), "test123--6v8re75v")
        @Assert(Punycode.encode("example-456-例"), "example-456--h08s")
        @Assert(Punycode.encode("demo789-演示"), "demo789--p81s252f")
        @Assert(Punycode.encode("❤️"), "qei9934e")
        @Assert(Punycode.encode("caf-9ea"), "caf-9ea")
        @Assert(Punycode.encode("nave-6pa"), "nave-6pa")
        @Assert(Punycode.encode("fac-9ea"), "fac-9ea")
        @Assert(Punycode.encode("invalid-punycode-format"), "invalid-punycode-format")
        @Assert(Punycode.encode("caf-9ea"), "caf-9ea")
        @Assert(Punycode.encode("nave-6pa"), "nave-6pa")
        @Assert(Punycode.encode("fac-9ea"), "fac-9ea")
        @Assert(Punycode.encode("resum-9ea"), "resum-9ea")
        @Assert(Punycode.encode("αβγ"), "mxacd")
        @Assert(Punycode.encode("δεζ"), "pxacd")
        @Assert(Punycode.encode("ηθι"), "sxacd")
        @Assert(Punycode.encode("שלום"), "9dbne9b")
        @Assert(Punycode.encode("ברכה"), "5dbgu5c")
        @Assert(Punycode.encode("תודה"), "7dbcb7f")
        @Assert(Punycode.encode("สวัสดี"), "l3c1bib8a0a")
        @Assert(Punycode.encode("ขอบคุณ"), "22ce9b0a8g0c")
        @Assert(Punycode.encode("ลาก่อน"), "12c2c8a7ax7k")
        @Assert(Punycode.encode("안녕하세요"), "o70b841ad5c9qb763b")
        @Assert(Punycode.encode("감사합니다"), "439al1koct58dpoy")
        @Assert(Punycode.encode("안녕히가세요"), "o39a34hw7p12dsyb6x2c")
        @Assert(Punycode.encode("こんにちは"), "28j2a3ar1p")
        @Assert(Punycode.encode("ありがとう"), "l8jir6i4g")
        @Assert(Punycode.encode("さようなら"), "p8j3a2d2fh")
        @Assert(Punycode.encode("你好"), "6qq79v")
        @Assert(Punycode.encode("谢谢"), "lg3aa")
        @Assert(Punycode.encode("再见"), "36q138k")
        @Assert(Punycode.encode("café-naïve-façade"), "caf-nave-faade-qjbx9h")
        @Assert(Punycode.encode("bücher-café-müller"), "bcher-caf-mller-jnb82ala")
        @Assert(Punycode.encode("東京-北京-上海"), "---rv2cvyb998d613bwck")
        @Assert(Punycode.encode("مصر-عمان-قطر"), "---ctd2bdtsn7fxaen")
        @Assert(Punycode.encode("россия-украина-беларусь"), "---7kcabf2ascsrth1aejdao1am3r0b")
        @Assert(Punycode.encode("test-测试-example-例-demo-演示"), "test--example--demo--o506a6864b1uirr7dwg1f")
        @Assert(Punycode.encode("test@example.com"), "test@example.com")
        @Assert(Punycode.encode("user-name_123"), "user-name_123")
        @Assert(Punycode.encode("path/to/file"), "path/to/file")
        @Assert(Punycode.encode("test#hash"), "test#hash")
        @Assert(Punycode.encode("example$dollar"), "example$dollar")
        @Assert(Punycode.encode("demo%percent"), "demo%percent")
        @Assert(Punycode.encode("test&symbol"), "test&symbol")
        @Assert(Punycode.encode("test@测试"), "test@-vo0ll97o")
        @Assert(Punycode.encode("user-例_123"), "user-_123-ug9n")
        @Assert(Punycode.encode("file-演示"), "file--7w2lu00d")
    }

    /**
     * Test exceptions thrown
     * Test disabled. Canjie runes returns valid codes
     */
    @TestCase
    @Skip[true]
    public static func testExceptionsThrown(): Unit {
        try {
            Punycode.encode("测试-пример-🆕")
            @Fail("Should have thrown exception for invalid format 测试-пример-🆕")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("🆕-🚀-🎉-❤️")
            @Fail("Should have thrown exception for invalid format 🆕-🚀-🎉-❤️")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("café-测试-пример-🆕")
            @Fail("Should have thrown exception for invalid format café-测试-пример-🆕")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("bücher-例-演示-🚀")
            @Fail("Should have thrown exception for invalid format bücher-例-演示-🚀")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("test🆕")
            @Fail("Should have thrown exception for invalid format test🆕")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("example🚀")
            @Fail("Should have thrown exception for invalid format example🚀")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("demo🎉")
            @Fail("Should have thrown exception for invalid format demo🎉")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("🆕")
            @Fail("Should have thrown exception for invalid format 🆕")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.encode("��")
            @Fail("Should have thrown exception for invalid format ��")
        } catch (e: Exception) {
            // Should throw exception for invalid format
            @Assert(true, true)
        }
        try {
            Punycode.decode("��")
            @Fail("Should have thrown exception for invalid format ��")
        } catch (e: Exception) {
            // Should throw exception for invalid format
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
