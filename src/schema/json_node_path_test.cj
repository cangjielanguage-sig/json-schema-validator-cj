package jsonschemavalidator.schema

import std.collection.List
import std.collection.ArrayList
import std.unittest.*
import std.unittest.testmacro.*
@Test
public class JsonNodePathTest {
    
    @TestCase
    public func testRoot(): Unit {
        // Test JSON Pointer root
        let pointerRoot = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(pointerRoot.isRoot(), true)
        @Assert(pointerRoot.size(), 0)
        @Assert(pointerRoot.toString(), "/")

        // Test JSON Path root
        let pathRoot = JsonNodePath.root(PathType.JSON_PATH)
        @Assert(pathRoot.isRoot(), true)
        @Assert(pathRoot.size(), 0)
        @Assert(pathRoot.toString(), "$")

        // Test URI Reference root
        let uriRoot = JsonNodePath.root(PathType.URI_REFERENCE)
        @Assert(uriRoot.isRoot(), true)
        @Assert(uriRoot.size(), 0)
        @Assert(uriRoot.toString(), "#")
    }

    @TestCase
    public func testAppend(): Unit {
        // Test appending to JSON Pointer
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo")
            .append("bar")
            .append("baz")
        @Assert(pointerPath.size(), 3)
        @Assert(pointerPath.toString(), "/foo/bar/baz")
        @Assert(pointerPath.getSegments().get(0), "foo")
        @Assert(pointerPath.getSegments().get(1), "bar")
        @Assert(pointerPath.getSegments().get(2), "baz")

        // Test appending to JSON Path
        let pathPath = JsonNodePath.root(PathType.JSON_PATH)
            .append("foo")
            .append("bar")
            .append("baz")
        @Assert(pathPath.size(), 3)
        @Assert(pathPath.toString(), "$.foo.bar.baz")

        // Test appending to URI Reference
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE)
            .append("foo")
            .append("bar")
            .append("baz")
        @Assert(uriPath.size(), 3)
        @Assert(uriPath.toString(), "#/foo/bar/baz")
        @Assert(uriPath.getSegments().get(0), "foo")
        @Assert(uriPath.getSegments().get(1), "bar")
        @Assert(uriPath.getSegments().get(2), "baz")
    }

    @TestCase
    public func testParent(): Unit {
        // Test parent for JSON Pointer
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo")
            .append("bar")
        let parent = pointerPath.parent()
        @Assert(parent.size(), 1)
        @Assert(parent.toString(), "/foo")

        // Test parent of root
        let rootParent = JsonNodePath.root(PathType.JSON_POINTER).parent()
        @Assert(rootParent.isRoot(), true)
        @Assert(rootParent.toString(), "/")

        // Test parent for JSON Path
        let pathPath = JsonNodePath.root(PathType.JSON_PATH)
            .append("foo")
            .append("bar")
        let pathParent = pathPath.parent()
        @Assert(pathParent.size(), 1)
        @Assert(pathParent.toString(), "$.foo")

        // Test parent for URI Reference
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE)
            .append("foo")
            .append("bar")
        let uriParent = uriPath.parent()
        @Assert(uriParent.size(), 1)
        @Assert(uriParent.toString(), "#/foo")
    }

    @TestCase
    public func testLast(): Unit {
        // Test last segment for JSON Pointer
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo")
            .append("bar")
        @Assert(pointerPath.last(), "bar")

        // Test last segment for root
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(root.last(), "")

        // Test last segment for JSON Path
        let pathPath = JsonNodePath.root(PathType.JSON_PATH)
            .append("foo")
            .append("bar")
        @Assert(pathPath.last(), "bar")

        // Test last segment for URI Reference
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE)
            .append("foo")
            .append("bar")
        @Assert(uriPath.last(), "bar")
    }

    @TestCase
    public func testFromString(): Unit {
        // Test creating from JSON Pointer string
        let pointerPath = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        @Assert(pointerPath.size(), 3)
        @Assert(pointerPath.toString(), "/foo/bar/baz")

        // Test creating from JSON Path string
        let pathPath = JsonNodePath.fromString("$.foo.bar.baz", PathType.JSON_PATH)
        @Assert(pathPath.size(), 3)
        @Assert(pathPath.toString(), "$.foo.bar.baz")

        // Test creating from empty string
        let emptyPath = JsonNodePath.fromString("", PathType.JSON_POINTER)
        @Assert(emptyPath.isRoot(), true)
        @Assert(emptyPath.toString(), "/")

        // Test creating from URI Reference string
        let uriPath = JsonNodePath.fromString("#/foo/bar/baz", PathType.URI_REFERENCE)
        @Assert(uriPath.size(), 3)
        @Assert(uriPath.toString(), "#/foo/bar/baz")

        // Test creating from URI Reference with empty fragment
        let emptyUriPath = JsonNodePath.fromString("#", PathType.URI_REFERENCE)
        @Assert(emptyUriPath.isRoot(), true)
        @Assert(emptyUriPath.toString(), "#")
    }

    @TestCase
    public func testEquality(): Unit {
        // Test equal paths
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(path1 == path2)

        // Test different paths
        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
        @Assert(path1 == path3, false)

        // Test different path types
        let path4 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
        @Assert(path1 == path4, false)

        // Test URI Reference equality
        let uriPath1 = JsonNodePath.fromString("#/foo/bar", PathType.URI_REFERENCE)
        let uriPath2 = JsonNodePath.fromString("#/foo/bar", PathType.URI_REFERENCE)
        @Assert(uriPath1 == uriPath2)

        // Test URI Reference with different path type
        let uriPath3 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(uriPath1 == uriPath3, false)
    }

    @TestCase
    public func testCompare(): Unit {
        // Test comparing paths of same type
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let path2 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
        @Assert(path1.compare(path2), Ordering.LT)

        // Test comparing paths of different types
        let path3 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
        @Assert(path1.compare(path3) != Ordering.EQ, true)

        // Test comparing equal paths
        let path4 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(path1.compare(path4), Ordering.EQ)

        // Test comparing URI Reference paths
        let uriPath1 = JsonNodePath.fromString("#/foo/bar", PathType.URI_REFERENCE)
        let uriPath2 = JsonNodePath.fromString("#/foo/baz", PathType.URI_REFERENCE)
        @Assert(uriPath1.compare(uriPath2), Ordering.LT)

        // Test comparing URI Reference with different path type
        let uriPath3 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(uriPath1.compare(uriPath3) != Ordering.EQ, true)
    }

    @TestCase
    public func testSpecialCharacters(): Unit {
        // Test JSON Pointer with special characters
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo/bar")
            .append("baz~qux")
        @Assert(pointerPath.toString(), "/foo~1bar/baz~0qux")

        // Test JSON Path with special characters
        let pathPath = JsonNodePath.root(PathType.JSON_PATH)
            .append("foo.bar")
            .append("baz[0]")
        @Assert(pathPath.toString(), "$.foo\\.bar.baz\\[0\\]")

        // Test URI Reference with special characters
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE)
            .append("foo/bar")
            .append("baz~qux")
        @Assert(uriPath.toString(), "#/foo~1bar/baz~0qux")

        // Test URI Reference with percent-encoded characters
        let uriPath2 = JsonNodePath.root(PathType.URI_REFERENCE)
            .append("foo%20bar")
            .append("baz%2Fqux")
        @Assert(uriPath2.toString(), "#/foo~220bar/baz~22Fqux")
    }
} 