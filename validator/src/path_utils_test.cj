package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert

// cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

@Test
public class PathUtilsTest {
    @TestCase
    public func testParseJsonPointer(): Unit {
        // Test basic JSON Pointer parsing
        let path = "/foo/bar/baz"
        let segments = PathUtils.parsePath(PathType.JSON_POINTER, path)
        @Assert(segments.size, 3)
        @Assert(segments.get(0), "foo")
        @Assert(segments.get(1), "bar")
        @Assert(segments.get(2), "baz")

        // Test empty path
        let emptyPath = ""
        let emptySegments = PathUtils.parsePath(PathType.JSON_POINTER, emptyPath)
        @Assert(emptySegments.size, 0)

        // Test root path
        let rootPath = "/"
        let rootSegments = PathUtils.parsePath(PathType.JSON_POINTER, rootPath)
        @Assert(rootSegments.size, 0)
    }

    @TestCase
    public func testParseJsonPath(): Unit {
        // Test basic JSON Path parsing
        let path = "$.foo.bar.baz"
        let segments = PathUtils.parsePath(PathType.JSON_PATH, path)
        @Assert(segments.size, 3)
        @Assert(segments.get(0), "foo")
        @Assert(segments.get(1), "bar")
        @Assert(segments.get(2), "baz")

        // Test array access
        let arrayPath = "$.foo[0].bar[1]"
        let arraySegments = PathUtils.parsePath(PathType.JSON_PATH, arrayPath)
        @Assert(arraySegments.size, 4)
        @Assert(arraySegments.get(0), "foo")
        @Assert(arraySegments.get(1), "0")
        @Assert(arraySegments.get(2), "bar")
        @Assert(arraySegments.get(3), "1")
    }

    @TestCase
    public func testFormatJsonPointer(): Unit {
        let segments = ArrayList<String>()
        segments.add("foo")
        segments.add("bar")
        segments.add("baz")

        let formatted = PathUtils.formatPath(PathType.JSON_POINTER, segments)
        @Assert(formatted, "/foo/bar/baz")

        // Test empty segments
        let emptySegments = ArrayList<String>()
        let emptyFormatted = PathUtils.formatPath(PathType.JSON_POINTER, emptySegments)
        @Assert(emptyFormatted, "/")
    }

    @TestCase
    public func testFormatJsonPath(): Unit {
        let segments = ArrayList<String>()
        segments.add("foo")
        segments.add("bar")
        segments.add("baz")

        let formatted = PathUtils.formatPath(PathType.JSON_PATH, segments)
        @Assert(formatted, "$.foo.bar.baz")

        // Test array segments
        let arraySegments = ArrayList<String>()
        arraySegments.add("foo")
        arraySegments.add("0")
        arraySegments.add("bar")
        arraySegments.add("1")
        let arrayFormatted = PathUtils.formatPath(PathType.JSON_PATH, arraySegments)
        @Assert(arrayFormatted, "$.foo[0].bar[1]")
    }

    @TestCase
    public func testSpecialCharacters(): Unit {
        // Test JSON Pointer escaping
        let segments = ArrayList<String>()
        segments.add("foo/bar")
        segments.add("baz~qux")
        let formatted = PathUtils.formatPath(PathType.JSON_POINTER, segments)
        @Assert(formatted, "/foo~1bar/baz~0qux")

        // Test JSON Path special characters
        let pathSegments = ArrayList<String>()
        pathSegments.add("foo.bar")
        pathSegments.add("baz[0]")
        let pathFormatted = PathUtils.formatPath(PathType.JSON_PATH, pathSegments)
        @Assert(pathFormatted, "$.foo\\.bar.baz\\[0\\]")
    }

    @TestCase
    public func testInvalidPaths(): Unit {
        // Test invalid JSON Pointer
        let invalidPointer = "foo/bar" // Missing leading slash
        let pointerSegments = PathUtils.parsePath(PathType.JSON_POINTER, invalidPointer)
        @Assert(pointerSegments.size, 0)

        // Test invalid JSON Path
        let invalidPath = "foo.bar" // Missing leading $
        let pathSegments = PathUtils.parsePath(PathType.JSON_PATH, invalidPath)
        @Assert(pathSegments.size, 0)
    }
    @TestCase
    public func testParseJsonPathWithArray(): Unit {
        let segments = PathUtils.parsePath(PathType.JSON_PATH, "$.store.book[0].title")
        @Assert(segments.size, 4)
        @Assert(segments.get(0), "store")
        @Assert(segments.get(1), "book")
        @Assert(segments.get(2), "0")
        @Assert(segments.get(3), "title")

        let segments2 = PathUtils.parsePath(PathType.JSON_PATH, "$.a[1].b[2].c")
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
}

// cjlint-ignore -end
