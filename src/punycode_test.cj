package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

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
    public static func testDecodeBasic(): Unit {
        let input = "hello"
        let expected = "hello"
        let result = Punycode.decode(input)
        @Assert(result, expected)
    }

    @TestCase
    public static func testDecodeBasicWithDigits(): Unit {
        let input = "hello123"
        let expected = "hello123"
        let result = Punycode.decode(input)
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
            "hello",
            "bücher",
            "пример",
            "测试",
            "тест-test-测试",
            "🆕.json"
        ]
        for (i in 0..inputs.size) {
            let original = inputs[i]
            let encoded = Punycode.encode(original)
            let decoded = Punycode.decode(encoded)
            @Assert(decoded, original)
        }
    }
}
