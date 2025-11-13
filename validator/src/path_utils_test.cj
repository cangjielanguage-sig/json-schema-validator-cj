package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

@Test
public class PathUtilsTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testParseJsonPointer(): Unit {
        // Test basic JSON Pointer parsing
        let path = "/foo/bar/baz"
        let segments = PathUtils.parsePath(PathType.JsonPointer, path)
        @Assert(segments.size, 3)
        @Assert(segments.get(0), "foo")
        @Assert(segments.get(1), "bar")
        @Assert(segments.get(2), "baz")

        // Test empty path
        let emptyPath = ""
        let emptySegments = PathUtils.parsePath(PathType.JsonPointer, emptyPath)
        @Assert(emptySegments.size, 0)

        // Test root path
        let rootPath = "/"
        let rootSegments = PathUtils.parsePath(PathType.JsonPointer, rootPath)
        @Assert(rootSegments.size, 0)
    }

    @TestCase
    public func testParseJsonPath(): Unit {
        // Test basic JSON Path parsing
        let path = "$.foo.bar.baz"
        let segments = PathUtils.parsePath(PathType.JsonPath, path)
        @Assert(segments.size, 3)
        @Assert(segments.get(0), "foo")
        @Assert(segments.get(1), "bar")
        @Assert(segments.get(2), "baz")

        // Test array access
        let arrayPath = "$.foo[0].bar[1]"
        let arraySegments = PathUtils.parsePath(PathType.JsonPath, arrayPath)
        @Assert(arraySegments.size, 4)
        @Assert(arraySegments.get(0), "foo")
        @Assert(arraySegments.get(1), "0")
        @Assert(arraySegments.get(2), "bar")
        @Assert(arraySegments.get(3), "1")
    }

    @TestCase
    public func testFormatJsonPointer(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("foo").append("bar").append("baz")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/foo/bar/baz")

        // Test empty segments
        let emptyPath = JsonNodePath.root(PathType.JsonPointer)
        let emptyFormatted = PathUtils.formatPath(emptyPath)
        @Assert(emptyFormatted, String.empty)
    }

    @TestCase
    public func testFormatJsonPath(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("foo").append("bar").append("baz")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.foo.bar.baz")

        // Test array segments
        let arrayPath = JsonNodePath.root(PathType.JsonPath).append("foo").append("0").append("bar").append("1")
        let arrayFormatted = PathUtils.formatPath(arrayPath)
        @Assert(arrayFormatted, "$.foo[0].bar[1]")
    }

    @TestCase
    public func testSpecialCharacters(): Unit {
        // Test JSON Pointer escaping
        let path = JsonNodePath.root(PathType.JsonPointer).append("foo/bar").append("baz~qux")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/foo~1bar/baz~0qux")

        // Test JSON Path special characters
        let pathArr = JsonNodePath.root(PathType.JsonPath).append("foo.bar").append("baz[0]")
        let pathFormatted = PathUtils.formatPath(pathArr)
        @Assert(pathFormatted, "$.foo\\.bar.baz\\[0\\]")
    }

    @TestCase
    public func testParseJsonPathWithArray(): Unit {
        let segments = PathUtils.parsePath(PathType.JsonPath, "$.store.book[0].title")
        @Assert(segments.size, 4)
        @Assert(segments.get(0), "store")
        @Assert(segments.get(1), "book")
        @Assert(segments.get(2), "0")
        @Assert(segments.get(3), "title")

        let segments2 = PathUtils.parsePath(PathType.JsonPath, "$.a[1].b[2].c")
        @Assert(segments2.size, 5)
        @Assert(segments2.get(0), "a")
        @Assert(segments2.get(1), "1")
        @Assert(segments2.get(2), "b")
        @Assert(segments2.get(3), "2")
        @Assert(segments2.get(4), "c")
    }

    @TestCase
    public func testExtractFragment(): Unit {
        @Assert(PathUtils.extractFragment("http://example.com/schema#/foo/bar"), "/foo/bar")
        @Assert(PathUtils.extractFragment("http://example.com/schema"), "")
        @Assert(PathUtils.extractFragment("#fragment"), "fragment")
        @Assert(PathUtils.extractFragment("") , "")
    }

    @TestCase
    public func testRemoveFragment(): Unit {
        @Assert(PathUtils.removeFragment("http://example.com/schema#/foo/bar"), "http://example.com/schema")
        @Assert(PathUtils.removeFragment("http://example.com/schema"), "http://example.com/schema")
        @Assert(PathUtils.removeFragment("#fragment"), "")
        @Assert(PathUtils.removeFragment("") , "")
    }

    @TestCase
    public func testJoinFragment(): Unit {
        @Assert(PathUtils.joinFragment("http://example.com/schema", "foo/bar"), "http://example.com/schema#foo/bar")
        @Assert(PathUtils.joinFragment("http://example.com/schema#old", "foo/bar"), "http://example.com/schema#foo/bar")
        @Assert(PathUtils.joinFragment("http://example.com/schema", ""), "http://example.com/schema")
    }

    @TestCase
    public func testIsFragment(): Unit {
        @Assert(PathUtils.isFragment("http://example.com/schema#/foo/bar"), true)
        @Assert(PathUtils.isFragment("http://example.com/schema"), false)
        @Assert(PathUtils.isFragment("#fragment"), true)
        @Assert(PathUtils.isFragment("") , false)
    }

    @TestCase
    public func testFragmentToPointer(): Unit {
        @Assert(PathUtils.fragmentToPointer("#foo/bar"), "foo/bar")
        @Assert(PathUtils.fragmentToPointer("/foo/bar"), "/foo/bar")
        @Assert(PathUtils.fragmentToPointer("foo/bar"), "foo/bar")
        @Assert(PathUtils.fragmentToPointer(""), "/")
    }

    @TestCase
    public func testPointerToFragment(): Unit {
        @Assert(PathUtils.pointerToFragment("/foo/bar"), "#/foo/bar")
        @Assert(PathUtils.pointerToFragment("foo/bar"), "#/foo/bar")
        @Assert(PathUtils.pointerToFragment(""), "#/")
    }

    @TestCase
    public func testAppendFragment(): Unit {
        @Assert(PathUtils.appendFragment("/foo", "bar"), "/foo/bar")
        @Assert(PathUtils.appendFragment("/", "bar"), "/bar")
        @Assert(PathUtils.appendFragment("", "bar"), "/bar")
    }

    @TestCase
    public func testParentFragment(): Unit {
        @Assert(PathUtils.parentFragment("/foo/bar"), "/foo")
        @Assert(PathUtils.parentFragment("/foo"), "/")
        @Assert(PathUtils.parentFragment("/"), "/")
        @Assert(PathUtils.parentFragment(""), "/")
    }

    @TestCase
    public func testIsRootFragment(): Unit {
        @Assert(PathUtils.isRootFragment("/"), true)
        @Assert(PathUtils.isRootFragment(""), true)
        @Assert(PathUtils.isRootFragment("/foo"), false)
    }

    @TestCase
    public func testIsJsonPointerFragment(): Unit {
        @Assert(PathUtils.isJsonPointerFragment("#/foo/bar"), true)
        @Assert(PathUtils.isJsonPointerFragment("#"), false)
        @Assert(PathUtils.isJsonPointerFragment("/foo/bar"), false)
        @Assert(PathUtils.isJsonPointerFragment(""), false)
    }

    @TestCase
    public func testIsDocumentFragment(): Unit {
        @Assert(PathUtils.isDocumentFragment("#"), true)
        @Assert(PathUtils.isDocumentFragment("#/"), false)
        @Assert(PathUtils.isDocumentFragment(""), false)
        @Assert(PathUtils.isDocumentFragment("#/foo"), false)
    }

    @TestCase
    public func testIsAnchorFragment(): Unit {
        @Assert(PathUtils.isAnchorFragment("#anchor"), true)
        @Assert(PathUtils.isAnchorFragment("#foo"), true)
        @Assert(PathUtils.isAnchorFragment("#"), false)
        @Assert(PathUtils.isAnchorFragment("#/"), false)
        @Assert(PathUtils.isAnchorFragment(""), false)
    }

    // ==================== formatPath(JsonNodePath) Tests ====================

    @TestCase
    public func testFormatPathJsonPointerRoot(): Unit {
        let root = JsonNodePath.root(PathType.JsonPointer)
        let formatted = PathUtils.formatPath(root)
        @Assert(formatted, String.empty)
    }

    @TestCase
    public func testFormatPathJsonPathRoot(): Unit {
        let root = JsonNodePath.root(PathType.JsonPath)
        let formatted = PathUtils.formatPath(root)
        @Assert(formatted, "$")
    }

    @TestCase
    public func testFormatPathUriReferenceRoot(): Unit {
        let root = JsonNodePath.root(PathType.UriReference)
        let formatted = PathUtils.formatPath(root)
        @Assert(formatted, String.empty)
    }

    @TestCase
    public func testFormatPathJsonPointerSimple(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("foo").append("bar").append("baz")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/foo/bar/baz")
    }

    @TestCase
    public func testFormatPathJsonPathSimple(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("foo").append("bar").append("baz")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.foo.bar.baz")
    }

    @TestCase
    public func testFormatPathUriReferenceSimple(): Unit {
        let path = JsonNodePath.root(PathType.UriReference).append("foo").append("bar").append("baz")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#foo/bar/baz")
    }

    @TestCase
    public func testFormatPathJsonPointerWithNumericSegments(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("items").append("0").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/items/0/name")
    }

    @TestCase
    public func testFormatPathJsonPathWithNumericSegments(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("items").append("0").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.items[0].name")
    }

    @TestCase
    public func testFormatPathUriReferenceWithNumericSegments(): Unit {
        let path = JsonNodePath.root(PathType.UriReference).append("items").append("0").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#items/0/name")
    }

    @TestCase
    public func testFormatPathJsonPointerWithMultipleNumericSegments(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append("data")
            .append("0")
            .append("items")
            .append("1")
            .append("value")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/data/0/items/1/value")
    }

    @TestCase
    public func testFormatPathJsonPathWithMultipleNumericSegments(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPath)
            .append("data")
            .append("0")
            .append("items")
            .append("1")
            .append("value")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.data[0].items[1].value")
    }

    @TestCase
    public func testFormatPathJsonPointerWithSpecialCharacters(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("foo/bar").append("baz~qux")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/foo~1bar/baz~0qux")
    }

    @TestCase
    public func testFormatPathJsonPathWithSpecialCharacters(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("foo.bar").append("baz[0]")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.foo\\.bar.baz\\[0\\]")
    }

    @TestCase
    public func testFormatPathUriReferenceWithSpecialCharacters(): Unit {
        let path = JsonNodePath.root(PathType.UriReference).append("foo/bar").append("baz~qux")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#foo~1bar/baz~0qux")
    }

    @TestCase
    public func testFormatPathUriReferenceWithPercentEncoding(): Unit {
        let path = JsonNodePath.root(PathType.UriReference).append("foo%20bar").append("baz%2Fqux")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#foo~220bar/baz~22Fqux")
    }

    @TestCase
    public func testFormatPathJsonPointerSingleSegment(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("foo")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/foo")
    }

    @TestCase
    public func testFormatPathJsonPathSingleSegment(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("foo")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.foo")
    }

    @TestCase
    public func testFormatPathUriReferenceSingleSegment(): Unit {
        let path = JsonNodePath.root(PathType.UriReference).append("foo")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#foo")
    }

    @TestCase
    public func testFormatPathJsonPointerNumericFirstSegment(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("0").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/0/name")
    }

    @TestCase
    public func testFormatPathJsonPathNumericFirstSegment(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("0").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$[0].name")
    }

    @TestCase
    public func testFormatPathJsonPointerLargeNumericIndex(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("items").append("12345").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/items/12345/name")
    }

    @TestCase
    public func testFormatPathJsonPathLargeNumericIndex(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("items").append("12345").append("name")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.items[12345].name")
    }

    @TestCase
    public func testFormatPathJsonPointerMixedSegments(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("store").append("book").append("0").append("title")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/store/book/0/title")
    }

    @TestCase
    public func testFormatPathJsonPathMixedSegments(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("store").append("book").append("0").append("title")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.store.book[0].title")
    }

    @TestCase
    public func testFormatPathUriReferenceMixedSegments(): Unit {
        let path = JsonNodePath.root(PathType.UriReference).append("store").append("book").append("0").append("title")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#store/book/0/title")
    }

    @TestCase
    public func testFormatPathJsonPointerLongPath(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append("level1")
            .append("level2")
            .append("level3")
            .append("level4")
            .append("level5")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/level1/level2/level3/level4/level5")
    }

    @TestCase
    public func testFormatPathJsonPathLongPath(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("level1").append("level2").append("level3")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.level1.level2.level3")
    }

    @TestCase
    public func testFormatPathJsonPointerAllNumeric(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("0").append("1").append("2")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/0/1/2")
    }

    @TestCase
    public func testFormatPathJsonPathAllNumeric(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("0").append("1").append("2")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$[0][1][2]")
    }

    @TestCase
    public func testFormatPathJsonPointerUnicodeCharacters(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append("café").append("résumé")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/café/résumé")
    }

    @TestCase
    public func testFormatPathJsonPathUnicodeCharacters(): Unit {
        let path = JsonNodePath.root(PathType.JsonPath).append("café").append("résumé")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.café.résumé")
    }

    @TestCase
    public func testFormatPathJsonPointerFromString(): Unit {
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "/foo/bar/baz")
    }

    @TestCase
    public func testFormatPathJsonPathFromString(): Unit {
        let path = JsonNodePath.fromString("$.foo.bar.baz", PathType.JsonPath)
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "$.foo.bar.baz")
    }

    @TestCase
    public func testFormatPathUriReferenceFromString(): Unit {
        let path = JsonNodePath.fromString("foo/bar/baz", PathType.UriReference)
        println("!!!!! ${path.size()} path: ${path.toString()}")
        let formatted = PathUtils.formatPath(path)
        @Assert(formatted, "#foo/bar/baz")
    }
    // cjlint-ignore -end
}
