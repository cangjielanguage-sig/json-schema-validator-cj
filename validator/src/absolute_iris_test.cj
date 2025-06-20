package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import stdx.encoding.url.URL

@Test
public class AbsoluteIrisTest {
    // cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

    @TestCase
    public static func testUri(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("https://www.example.org/test"))
        @Assert(result, "https://www.example.org/test")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "www.example.org")
        @Assert(url.path, "/test")
    }

    @TestCase
    public static func testUriWithQueryString(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("https://www.example.org/test/?filter[test]=hello"))
        @Assert(result, "https://www.example.org/test/?filter%5Btest%5D=hello")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "www.example.org")
        @Assert(url.path, "/test/")
        @Assert(url.query.getOrThrow(), "filter[test]=hello")
    }

    @TestCase
    public static func testIriDomain(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("https://Bücher.example"))
        @Assert(result, "https://xn--bcher-kva.example")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "xn--bcher-kva.example")
        @Assert(url.path, "")
    }

    @TestCase
    public static func testIriDomainWithPath(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("https://Bücher.example/assets/produktdatenblätter.pdf"))
        @Assert(result, "https://xn--bcher-kva.example/assets/produktdatenbl%C3%A4tter.pdf")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "xn--bcher-kva.example")
        @Assert(url.path, "/assets/produktdatenblätter.pdf")
    }

    @TestCase
    public static func testUriDomainWithPath(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("https://www.example.org/assets/produktdatenblätter.pdf"))
        @Assert(result, "https://www.example.org/assets/produktdatenbl%C3%A4tter.pdf")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "www.example.org")
        @Assert(url.path, "/assets/produktdatenblätter.pdf")
    }

    @TestCase
    public static func testIriDomainWithPathTrailingSlash(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("https://Bücher.example/assets/produktdatenblätter/"))
        @Assert(result, "https://xn--bcher-kva.example/assets/produktdatenbl%C3%A4tter/")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "xn--bcher-kva.example")
        @Assert(url.path, "/assets/produktdatenblätter/")
    }

    @TestCase
    public static func testIriDomainWithQueryString(): Unit {
        let result = AbsoluteIris.toUri(
            AbsoluteIri.of("https://Bücher.example/assets/produktdatenblätter/?filter[test]=hello"))
        @Assert(result, "https://xn--bcher-kva.example/assets/produktdatenbl%C3%A4tter/?filter%5Btest%5D=hello")
        let url = URL.parse(result)
        @Assert(url.scheme, "https")
        @Assert(url.host, "xn--bcher-kva.example")
        @Assert(url.path, "/assets/produktdatenblätter/")
        @Assert(url.query.getOrThrow(), "filter[test]=hello")
    }

    @TestCase
    public static func testInvalid(): Unit {
        let result = AbsoluteIris.toUri(AbsoluteIri.of("www.example.org/test"))
        @Assert(result, "www.example.org/test")
    }

    // cjlint-ignore -end
}
