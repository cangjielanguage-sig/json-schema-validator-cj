package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

// cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

@Test
public class AbsoluteIriTest {
    @TestCase
    public func testAbsolute(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("pkg:resource").toString(), "pkg:resource")
    }

    @TestCase
    public func testResolveEmpty(): Unit {
        let iri = AbsoluteIri("")
        @Assert(iri.resolve("test.json").toString(), "test.json")
    }

    @TestCase
    public func testRelativeColonDotPathSegment(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("./foo:bar").toString(), "http://www.example.org/foo/foo:bar")
    }

    @TestCase
    public func testRelativeColonSecondSegment(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("bar/foo:bar").toString(), "http://www.example.org/foo/bar/foo:bar")
    }

    @TestCase
    public func testRelativeColonQueryString(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("test.json?queryParam=foo:bar").toString(), "http://www.example.org/foo/test.json?queryParam=foo:bar")
    }

    @TestCase
    public func testRelativeColonAnchor(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("test.json#foo:bar").toString(), "http://www.example.org/foo/test.json#foo:bar")
    }

    @TestCase
    public func testRelativeAtDocument(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("test.json").toString(), "http://www.example.org/foo/test.json")
    }

    @TestCase
    public func testRelativeAtDirectory(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/")
        @Assert(iri.resolve("test.json").toString(), "http://www.example.org/foo/test.json")
    }

    @TestCase
    public func testRelativeAtRoot(): Unit {
        let iri = AbsoluteIri("http://www.example.org")
        @Assert(iri.resolve("test.json").toString(), "http://www.example.org/test.json")
    }

    @TestCase
    public func testRelativeAtRootWithTrailingSlash(): Unit {
        let iri = AbsoluteIri("http://www.example.org/")
        @Assert(iri.resolve("test.json").toString(), "http://www.example.org/test.json")
    }

    @TestCase
    public func testRelativeAtRootWithSchemeSpecificPart(): Unit {
        let iri = AbsoluteIri("pkg:resource")
        @Assert(iri.resolve("test.json").toString(), "pkg:test.json")
    }

    @TestCase
    public func testRelativeAtRootWithSchemeSpecificPartNoPath(): Unit {
        let iri = AbsoluteIri("cjres:")
        @Assert(iri.resolve("test.json").toString(), "cjres:test.json")
    }

    @TestCase
    public func testRelativeAtRootWithSchemeSpecificPartSlash(): Unit {
        let iri = AbsoluteIri("cjres:/resource")
        @Assert(iri.resolve("test.json").toString(), "cjres:/test.json")
    }

    @TestCase
    public func testRelativeAtRootWithSchemeSpecificPartNoPathTrailingSlash(): Unit {
        let iri = AbsoluteIri("cjres:/")
        @Assert(iri.resolve("test.json").toString(), "cjres:/test.json")
    }

    @TestCase
    public func testRelativeAtRootWithSchemeSpecificPartTrailingSlash(): Unit {
        let iri = AbsoluteIri("pkg:resource/")
        @Assert(iri.resolve("test.json").toString(), "pkg:resource/test.json")
    }

    @TestCase
    public func testRelativeParentWithSchemeSpecificPart(): Unit {
        let iri = AbsoluteIri("pkg:resource/hello/world/testing.json")
        @Assert(iri.resolve("../../test.json").toString(), "pkg:resource/test.json")
    }

    @TestCase
    public func testRootColonDotPathSegment(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("/foo:bar").toString(), "http://www.example.org/foo:bar")
    }

    @TestCase
    public func testRootColonSecondSegment(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("/bar/foo:bar").toString(), "http://www.example.org/bar/foo:bar")
    }

    @TestCase
    public func testRootAbsoluteAtDocument(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/bar.json")
        @Assert(iri.resolve("/test.json").toString(), "http://www.example.org/test.json")
    }

    @TestCase
    public func testRootAbsoluteAtDirectory(): Unit {
        let iri = AbsoluteIri("http://www.example.org/foo/")
        @Assert(iri.resolve("/test.json").toString(), "http://www.example.org/test.json")
    }

    @TestCase
    public func testRootAbsoluteAtRoot(): Unit {
        let iri = AbsoluteIri("http://www.example.org")
        @Assert(iri.resolve("/test.json").toString(), "http://www.example.org/test.json")
    }

    @TestCase
    public func testRootAbsoluteAtRootWithTrailingSlash(): Unit {
        let iri = AbsoluteIri("http://www.example.org/")
        @Assert(iri.resolve("/test.json").toString(), "http://www.example.org/test.json")
    }

    @TestCase
    public func testRootAbsoluteAtRootSchemeSpecificPart(): Unit {
        let iri = AbsoluteIri("pkg:resource")
        @Assert(iri.resolve("/test.json").toString(), "pkg:resource/test.json")
    }

    @TestCase
    public func testSchemePackage(): Unit {
        @Assert(AbsoluteIri.of("pkg:resource/test.json").getScheme(), "pkg")
    }

    @TestCase
    public func testSchemeHttps(): Unit {
        @Assert(AbsoluteIri.of("https://www.example.org").getScheme(), "https")
    }

    @TestCase
    public func testSchemeNone(): Unit {
        @Assert(AbsoluteIri.of("relative").getScheme(), "")
    }

    @TestCase
    public func testSchemeUrn(): Unit {
        @Assert(AbsoluteIri.of("urn:isbn:1234567890").getScheme(), "urn")
    }

    @TestCase
    public func testUnicodeDomainCyrillic(): Unit {
        let iri = AbsoluteIri("http://пример.рф/тест/файл.json")
        @Assert(iri.resolve("новый.json").toString(), "http://пример.рф/тест/новый.json")
    }

    @TestCase
    public func testUnicodeDomainChinese(): Unit {
        let iri = AbsoluteIri("https://测试.中国/路径/文件.json")
        @Assert(iri.resolve("../другой.json").toString(), "https://测试.中国/другой.json")
    }

    @TestCase
    public func testUnicodeDomainArabic(): Unit {
        let iri = AbsoluteIri("http://اختبار.السعودية/مسار/ملف.json")
        @Assert(iri.resolve("ملف_جديد.json").toString(), "http://اختبار.السعودية/مسار/ملف_جديد.json")
    }

    @TestCase
    public func testUnicodeDomainMixed(): Unit {
        let iri = AbsoluteIri("https://тест-example-测试.org/path/файл.json")
        @Assert(iri.resolve("./новый-test-文件.json").toString(), "https://тест-example-测试.org/path/новый-test-文件.json")
    }

    @TestCase
    public func testUnicodeDomainEmoji(): Unit {
        let iri = AbsoluteIri("http://🌐.example/📁/📄.json")
        @Assert(iri.resolve("🆕.json").toString(), "http://🌐.example/📁/🆕.json")
    }

    @TestCase
    public func testUnicodeDomainJapanese(): Unit {
        let iri = AbsoluteIri("https://テスト.日本/パス/ファイル.json")
        @Assert(iri.resolve("../新しいファイル.json").toString(), "https://テスト.日本/新しいファイル.json")
    }

    @TestCase
    public func testUnicodeDomainKorean(): Unit {
        let iri = AbsoluteIri("http://테스트.한국/경로/파일.json")
        @Assert(iri.resolve("새로운파일.json").toString(), "http://테스트.한국/경로/새로운파일.json")
    }

    @TestCase
    public func testUnicodeDomainGreek(): Unit {
        let iri = AbsoluteIri("https://δοκιμή.ελ/διαδρομή/αρχείο.json")
        @Assert(iri.resolve("νέο_αρχείο.json").toString(), "https://δοκιμή.ελ/διαδρομή/νέο_αρχείο.json")
    }

    @TestCase
    public func testUnicodeDomainHindi(): Unit {
        let iri = AbsoluteIri("http://परीक्षण.भारत/पथ/फाइल.json")
        @Assert(iri.resolve("नई_फाइल.json").toString(), "http://परीक्षण.भारत/पथ/नई_फाइल.json")
    }

    @TestCase
    public func testUnicodeSchemeParsing(): Unit {
        @Assert(AbsoluteIri.of("https://тест.рф/файл.json").getScheme(), "https")
        @Assert(AbsoluteIri.of("http://测试.中国").getScheme(), "http")
        @Assert(AbsoluteIri.of("ftp://🌐.example").getScheme(), "ftp")
    }
}

// cjlint-ignore -end
