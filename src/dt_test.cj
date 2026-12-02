package jsonschemavalidator

import std.collection.ArrayList
import std.unittest.testmacro.{Test, Assert, AssertThrows, Tag}
import jsonschemavalidator.utils.IDN
import jsonschemavalidator.utils.PathType as UPathType
import jsonschemavalidator.utils.Punycode
import jsonschemavalidator.utils.RFC5892
import jsonschemavalidator.utils.UrlUtils

/**
 * DT (design test) suite covering low-level utility classes that the
 * functional validator tests do not exercise: Punycode, IDN, RFC5892,
 * UrlUtils, PathType, LazyHashSet, JsonType, RegexValidator and
 * DomainValidator override APIs.
 */
@Test
public class DtTest {
    // cjlint-ignore -start !G.OTH.03

    @TestCase
    @Tag[dt]
    public func testPunycodeEncode(): Unit {
        @Assert(Punycode.encode("example"), "example")
        @Assert(Punycode.encode("b\u{00fc}cher"), "bcher-kva")
        // python3 reference: 'a\U0001F600b'.encode('punycode') == b'ab-no82a'
        @Assert(Punycode.encode("a\u{1f600}b"), "ab-no82a")
        @Assert(Punycode.encode("\u{1f600}"), "e28h")
        @Assert(Punycode.encode(String.empty), String.empty)
        var tooLong = StringBuilder()
        for (_ in 0..501) {
            tooLong.append("\u{00fc}")
        }
        @AssertThrows[Exception]({ Punycode.encode(tooLong.toString()) })
    }

    @TestCase
    @Tag[dt]
    public func testPunycodeDecode(): Unit {
        @Assert(Punycode.decode("bcher-kva"), "b\u{00fc}cher")
        // Supplementary-plane decode (U >= 0x10000)：dest 现按码点直存，
        // 不再经 UTF-16 代理对拆分（旧实现 Rune(lead) 抛 OverflowException）
        @Assert(Punycode.decode("ab-no82a"), "a\u{1f600}b")
        // 输出容量与输入上限（2000）对齐：超过旧 1000 缓冲的合法 basic 序列可解码。
        // delta 段 "a"（digit 0）在位置 0 插入 U+0080（INITIAL_N）。
        var longBasic = StringBuilder()
        for (_ in 0..1500) {
            longBasic.append("a")
        }
        longBasic.append("-a")
        let longInput = longBasic.toString()
        let expected = StringBuilder()
        expected.append("\u{0080}")
        for (_ in 0..1500) {
            expected.append("a")
        }
        @Assert(Punycode.decode(longInput), expected.toString())
        @Assert(Punycode.decode(String.empty), String.empty)
        @AssertThrows[Exception]({ Punycode.decode("a\u{00e4}cher-kva") })
        @AssertThrows[Exception]({ Punycode.decode("bcher-kv$") })
        @AssertThrows[Exception]({ Punycode.decode("bcher-o") })
    }

    @TestCase
    @Tag[dt]
    public func testIdnToAscii(): Unit {
        @Assert(IDN.toASCII(String.empty), String.empty)
        @Assert(IDN.toASCII("example.com"), "example.com")
        @Assert(IDN.toASCII("b\u{00fc}cher.example"), "xn--bcher-kva.example")
        @Assert(IDN.toASCII("a..b"), "a..b")
        @AssertThrows[IllegalArgumentException]({ IDN.toASCII("xn--b\u{00fc}cher") })
        var tooLong = StringBuilder()
        for (_ in 0..501) {
            tooLong.append("\u{00fc}")
        }
        @AssertThrows[IllegalArgumentException]({ IDN.toASCII(tooLong.toString()) })
        @Assert(IDN.isAllASCII("example"), true)
        @Assert(IDN.isAllASCII("b\u{00fc}cher"), false)
    }

    @TestCase
    @Tag[dt]
    public func testIdnToUnicode(): Unit {
        @Assert(IDN.toUnicode("xn--bcher-kva"), "b\u{00fc}cher")
        @Assert(IDN.toUnicode("xn--bcher-kva.example"), "b\u{00fc}cher.example")
        @Assert(IDN.toUnicode("b\u{00fc}cher.example"), "b\u{00fc}cher.example")
        @Assert(IDN.toUnicode("xn--bcher-kv$"), "xn--bcher-kv$")
        @Assert(IDN.toUnicode("\u{202e}"), "\u{202e}")
        @Assert(IDN.toUnicode(String.empty), String.empty)
    }

    @TestCase
    @Tag[dt]
    public func testRfc5892Email(): Unit {
        @Assert(RFC5892.isValid(String.empty), false)
        @Assert(RFC5892.isValid("user@example.com"), true)
        @Assert(RFC5892.isValidEmail(String.empty), false)
        @Assert(RFC5892.isValidEmail("a@b@c.com"), false)
        @Assert(RFC5892.isValidEmail("@example.com"), false)
        var longLocal = StringBuilder()
        for (_ in 0..65) {
            longLocal.append("a")
        }
        @Assert(RFC5892.isValidEmail(longLocal.toString() + "@example.com"), false)
        @Assert(RFC5892.isValidEmail("us er@example.com"), false)
        @Assert(RFC5892.isValidEmail(".us@example.com"), false)
        @Assert(RFC5892.isValidEmail("us..er@example.com"), false)
        @Assert(RFC5892.isValidEmail("us.er@example.com"), true)
    }

    @TestCase
    @Tag[dt]
    public func testRfc5892Hostname(): Unit {
        @Assert(RFC5892.isValidHostname(String.empty), false)
        @Assert(RFC5892.isValidHostname("."), true)
        @Assert(RFC5892.isValidHostname("example.com."), true)
        @Assert(RFC5892.isValidHostname("example..com"), false)
        var longHost = StringBuilder()
        for (_ in 0..300) {
            longHost.append("a")
        }
        @Assert(RFC5892.isValidHostname(longHost.toString()), false)
        var longLabel = StringBuilder()
        for (_ in 0..64) {
            longLabel.append("a")
        }
        @Assert(RFC5892.isValidHostname(longLabel.toString() + ".com"), false)
        @Assert(RFC5892.isValidHostname("-abc.com"), false)
        @Assert(RFC5892.isValidHostname("abc-.com"), false)
        @Assert(RFC5892.isValidHostname("b\u{00fc}cher.example"), true)
        // NamePrep has no RFC3454 C.8 prohibited table, so RLO U+202E passes
        // NamePrep and encodes to "zvg" which is LDH-legal (upstream Java IDN
        // would reject; current implementation accepts).
        @Assert(RFC5892.isValidHostname("\u{202e}.com"), true)
        @Assert(RFC5892.isValidHostname("example.c"), false)
        @Assert(RFC5892.isValidHostname("example.1com"), false)
    }

    @TestCase
    @Tag[dt]
    public func testUrlUtilsEncode(): Unit {
        @Assert(UrlUtils.encode(String.empty), String.empty)
        @Assert(UrlUtils.encode("a\u{1f600}b"), "a%F0%9F%98%80b")
        @Assert(UrlUtils.encode("*._~"), "%2A._~")
        @Assert(UrlUtils.encode("A-z09"), "A-z09")
        @Assert(UrlUtils.encode(" "), "%20")
        @Assert(UrlUtils.encode("\u{00e9}"), "%C3%A9")
        @Assert(UrlUtils.encode("\u{4e2d}"), "%E4%B8%AD")
    }

    @TestCase
    @Tag[dt]
    public func testUtilsPathType(): Unit {
        @Assert(UPathType.JsonPointer.getPrefix(), "/")
        @Assert(UPathType.JsonPath.getPrefix(), "$")
        @Assert(UPathType.UriReference.getPrefix(), "#")
        @Assert(UPathType.JsonPointer.getRootToken(), String.empty)
        @Assert(UPathType.JsonPath.getRootToken(), "$")
        @Assert(UPathType.UriReference.getRootToken(), String.empty)
        @Assert(UPathType.JsonPointer.getSeparator(), "/")
        @Assert(UPathType.JsonPath.getSeparator(), ".")
        @Assert(UPathType.UriReference.getSeparator(), "/")
        @Assert(UPathType.JsonPointer.getArrayStart(), "/")
        @Assert(UPathType.JsonPath.getArrayStart(), "[")
        @Assert(UPathType.UriReference.getArrayStart(), "/")
        @Assert(UPathType.JsonPointer.getArrayEnd(), "/")
        @Assert(UPathType.JsonPath.getArrayEnd(), "]")
        @Assert(UPathType.UriReference.getArrayEnd(), "/")
        @Assert(UPathType.JsonPointer.append(String.empty, "a"), "/a")
        @Assert(UPathType.JsonPointer.append("/", "b"), "/b")
        @Assert(UPathType.JsonPointer.append("/x", "c"), "/x/c")
        @Assert(UPathType.UriReference.append(String.empty, "a"), "/a")
        @Assert(UPathType.UriReference.append("/", "b"), "/b")
        @Assert(UPathType.UriReference.append("/x", "c"), "/x/c")
        @Assert(UPathType.JsonPath.append(String.empty, "a"), "$a")
        @Assert(UPathType.JsonPath.append("$", "b"), "$b")
        @Assert(UPathType.JsonPath.append("$.x", "c"), "$.x.c")
        @Assert(UPathType.JsonPointer.getRoot(), String.empty)
        @Assert(UPathType.JsonPath.getRoot(), "$")
        @Assert(UPathType.UriReference.getRoot(), String.empty)
        @Assert(UPathType.JsonPointer.toString(), "JSON_POINTER")
        @Assert(UPathType.JsonPath.toString(), "JSON_PATH")
        @Assert(UPathType.UriReference.toString(), "URI_REFERENCE")
    }

    @TestCase
    @Tag[dt]
    public func testRootPathType(): Unit {
        @Assert(PathType.JsonPointer.getArrayEnd(), "/")
        @Assert(PathType.UriReference.getArrayEnd(), "/")
        @Assert(PathType.JsonPointer.append(String.empty, "a"), "/a")
        @Assert(PathType.JsonPointer.append("/", "b"), "/b")
        @Assert(PathType.JsonPointer.append("/x", "c"), "/x/c")
        @Assert(PathType.UriReference.append(String.empty, "a"), "/a")
        @Assert(PathType.UriReference.append("/", "b"), "/b")
        @Assert(PathType.UriReference.append("/x", "c"), "/x/c")
        @Assert(PathType.JsonPath.append(String.empty, "a"), "$a")
        @Assert(PathType.JsonPath.append("$", "b"), "$b")
        @Assert(PathType.JsonPath.append("$.x", "c"), "$.x.c")
        @Assert(PathType.JsonPath.getRoot(), "$")
        @Assert(PathType.UriReference.getRoot(), String.empty)
    }

    @TestCase
    @Tag[dt]
    public func testLazyHashSet(): Unit {
        let empty1 = LazyHashSet<String>()
        let empty2 = LazyHashSet<String>(4)
        let empty3 = LazyHashSet<String>(ArrayList<String>())
        @Assert(empty1.isEmpty(), true)
        @Assert(empty2.isEmpty(), true)
        @Assert(empty3.isEmpty(), true)
        @Assert(empty1.size, 0)
        @Assert(empty1.contains("a"), false)
        @Assert(empty1.contains(all: ["a"]), false)
        @Assert(empty1.contains(all: ArrayList<String>()), true)
        @Assert(empty1.subsetOf(empty1), true)
        let nonEmpty = LazyHashSet<String>(["a", "b"])
        @Assert(empty1.subsetOf(nonEmpty), false)
        @Assert(empty1.remove("a"), false)
        empty1.remove(all: ["a"])
        empty1.removeIf({x => true})
        empty1.clear()
        @Assert(empty1 == empty2, true)
        @Assert(empty1 == nonEmpty, false)
        @Assert(empty1.hashCode(), 0)
        @Assert(empty1.iterator().next(), Option<String>.None)
        @Assert(empty1.toArray().size, 0)

        let s = LazyHashSet<String>()
        @Assert(s.add("a"), true)
        @Assert(s.add("a"), false)
        @Assert(s.size, 1)
        @Assert(s.contains("a"), true)
        s.add(all: ["b", "c"])
        @Assert(s.size, 3)
        @Assert(s.contains(all: ["a", "b"]), true)
        @Assert(s.subsetOf(nonEmpty), false)
        @Assert(nonEmpty.subsetOf(s), true)
        @Assert(s.remove("c"), true)
        @Assert(s.remove("c"), false)
        s.remove(all: ["b"])
        @Assert(s.size, 1)
        s.add(all: ["x", "y"])
        s.retain(all: nonEmpty)
        @Assert(s.size, 1)
        @Assert(s.contains("a"), true)
        @Assert(s.toArray().size, 1)
        s.clear()
        @Assert(s.isEmpty(), true)
        @Assert(s == empty1, false)

        let s2 = LazyHashSet<String>(["a", "b"])
        let s3 = LazyHashSet<String>(["a", "b"])
        @Assert(s2 == s3, true)
        @Assert(s2.hashCode() == s3.hashCode(), true)
        @Assert(s2 == nonEmpty, true)
        @Assert(s2 == LazyHashSet<String>(["a"]), false)
    }

    @TestCase
    @Tag[dt]
    public func testJsonType(): Unit {
        let pairs: Array<(JsonType, String)> = [
            (JsonType.OBJECT, "object"),
            (JsonType.ARRAY, "array"),
            (JsonType.STRING, "string"),
            (JsonType.NUMBER, "number"),
            (JsonType.INTEGER, "integer"),
            (JsonType.BOOLEAN, "boolean"),
            (JsonType.NULL, "null"),
            (JsonType.ANY, "any"),
            (JsonType.UNION, "union")
        ]
        for (pair in pairs) {
            @Assert(pair[0].toString(), pair[1])
            @Assert(JsonType.fromString(pair[1]) == pair[0], true)
        }
        @Assert(JsonType.fromString("bogus") == JsonType.UNKNOWN, true)
        @Assert(JsonType.UNKNOWN.toString(), "unknown")
        @Assert(JsonType.OBJECT == JsonType.OBJECT, true)
        @Assert(JsonType.OBJECT == JsonType.ARRAY, false)
        @Assert(JsonType.OBJECT != JsonType.ARRAY, true)
    }

    @TestCase
    @Tag[dt]
    public func testRegexValidator(): Unit {
        let v = RegexValidator("(h)ello")
        @Assert(v.isValid(Option<String>.Some("hello")), true)
        @Assert(v.isValid(Option<String>.Some("world")), false)
        @Assert(v.isValid(Option<String>.None), false)
        @Assert(v.validate(Option<String>.Some("hello")), Option<String>.Some("hello"))
        @Assert(v.validate(Option<String>.Some("world")), Option<String>.None)
        @Assert(v.validate(Option<String>.None), Option<String>.None)
        let str = v.toString()
        @Assert(str.startsWith("RegexValidator{patterns="), true)
        @Assert(str.endsWith("}"), true)
        let ci = RegexValidator(["HELLO"], caseSensitive: false)
        @Assert(ci.isValid(Option<String>.Some("hello")), true)
        let cs = RegexValidator(["HELLO"], caseSensitive: true)
        @Assert(cs.isValid(Option<String>.Some("hello")), false)
        let multi = RegexValidator(["hello"], caseSensitive: true)
        @Assert(multi.isValid(Option<String>.Some("hello")), true)
    }

    @TestCase
    @Tag[dt]
    public func testDomainValidator(): Unit {
        let v1 = DomainValidator.getInstance()
        @Assert(v1.isAllowLocal(), false)
        @AssertThrows[IllegalStateException]({ DomainValidator.updateTLDOverride(DomainValidatorArrayType.GenericPlus, ["zz"]) })

        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.GenericPlus).size, 0)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.GenericMinus).size, 0)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.CountryCodePlus).size, 0)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.CountryCodeMinus).size, 0)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.LocalPlus).size, 0)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.LocalMinus).size, 0)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.GenericRo).size > 0, true)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.CountryCodeRo).size > 0, true)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.InfrastructureRo).size > 0, true)
        @Assert(DomainValidator.getTLDEntries(DomainValidatorArrayType.LocalRo).size > 0, true)

        @Assert(v1.isValid(Option<String>.Some("google.com")), true)
        @Assert(v1.isValid(Option<String>.None), false)
        @Assert(v1.isValid(Option<String>.Some("localhost")), false)
        var longDomain = StringBuilder()
        for (_ in 0..254) {
            longDomain.append("a")
        }
        @Assert(v1.isValid(Option<String>.Some(longDomain.toString() + ".com")), false)
        // 1002-byte UTF-8 label exceeds the 1000-byte IDN limit, so
        // unicodeToASCII catches IllegalArgumentException and returns the
        // input unchanged, which then fails TLD validation.
        var longLabelDe = StringBuilder()
        for (_ in 0..501) {
            longLabelDe.append("\u{00fc}")
        }
        @Assert(v1.isValid(Option<String>.Some(longLabelDe.toString() + ".de")), false)

        let items = ArrayList<DomainValidatorItem>()
        items.add(DomainValidatorItem(DomainValidatorArrayType.GenericPlus, ["zzzzz"]))
        items.add(DomainValidatorItem(DomainValidatorArrayType.GenericMinus, ["biz"]))
        items.add(DomainValidatorItem(DomainValidatorArrayType.CountryCodePlus, ["QQ"]))
        items.add(DomainValidatorItem(DomainValidatorArrayType.CountryCodeMinus, ["de"]))
        items.add(DomainValidatorItem(DomainValidatorArrayType.LocalPlus, ["mypc"]))
        items.add(DomainValidatorItem(DomainValidatorArrayType.LocalMinus, ["localdomain"]))
        let v2 = DomainValidator.getInstance(true, items)
        @Assert(v2.isAllowLocal(), true)
        @Assert(v2.isValidTld("zzzzz"), true)
        @Assert(v2.isValidTld("com"), true)
        @Assert(v2.isValidTld("qq"), true)
        @Assert(v2.isValidTld("mypc"), true)
        @Assert(v2.isValidTld("biz"), false)
        @Assert(v2.isValidTld("de"), false)
        @Assert(v2.isValidTld("localhost"), true)
        @Assert(v2.isValidTld("localdomain"), false)
        @Assert(v2.isValidTld("arpa"), true)
        @Assert(v2.isValidTld(String.empty), false)
        @Assert(v2.isValidTld("zzzzzz"), false)
        @Assert(v2.isValidLocalTld("localhost"), true)
        @Assert(v2.isValidLocalTld("com"), false)
        @Assert(v2.isValidCountryCodeTld("qq"), true)
        @Assert(v2.isValidCountryCodeTld("de"), false)
        @Assert(v2.isValidGenericTld("zzzzz"), true)
        @Assert(v2.isValidInfrastructureTld("arpa"), true)
        @Assert(v2.getOverrides(DomainValidatorArrayType.GenericPlus).size, 1)
        @Assert(v2.getOverrides(DomainValidatorArrayType.GenericMinus).size, 1)
        @Assert(v2.getOverrides(DomainValidatorArrayType.CountryCodePlus).size, 1)
        @Assert(v2.getOverrides(DomainValidatorArrayType.CountryCodeMinus).size, 1)
        @Assert(v2.getOverrides(DomainValidatorArrayType.LocalPlus).size, 1)
        @Assert(v2.getOverrides(DomainValidatorArrayType.LocalMinus).size, 1)
        @AssertThrows[IllegalArgumentException]({ v2.getOverrides(DomainValidatorArrayType.GenericRo) })
    }

    // cjlint-ignore -end
}
