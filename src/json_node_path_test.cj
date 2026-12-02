package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.AssertThrows
import stdxlocal.StringCacheManager

@Test
public class JsonNodePathTest {

    // ==================== Constructor and Root Tests ====================

    @TestCase
    public func testRoot(): Unit {
        // Test JSON Pointer root
        let pointerRoot = JsonNodePath.root(PathType.JsonPointer)
        @Assert(pointerRoot.isRoot(), true)
        @Assert(pointerRoot.size(), 0)
        @Assert(pointerRoot.toString(), String.empty)

        // Test JSON Path root
        let pathRoot = JsonNodePath.root(PathType.JsonPath)
        @Assert(pathRoot.isRoot(), true)
        @Assert(pathRoot.size(), 0)
        @Assert(pathRoot.toString(), "$")

        // Test URI Reference root
        let uriRoot = JsonNodePath.root(PathType.UriReference)
        @Assert(uriRoot.isRoot(), true)
        @Assert(uriRoot.size(), 0)
        @Assert(uriRoot.toString(), String.empty)
    }

    @TestCase
    public func testConstructorWithSegments(): Unit {
        let segments = ArrayList<String>()
        segments.add("foo")
        segments.add("bar")
        segments.add("baz")

        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)
        @Assert(path.size(), 3)
        @Assert(path.toString(), "/foo/bar/baz")
        @Assert(path.getElement(0).value, "foo")
        @Assert(path.getElement(1).value, "bar")
        @Assert(path.getElement(2).value, "baz")
    }

    // ==================== Append Tests ====================

    @TestCase
    public func testAppend(): Unit {
        // Test appending to JSON Pointer
        let pointerPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
            .append(StringCacheManager.intern("baz"))
        @Assert(pointerPath.size(), 3)
        @Assert(pointerPath.toString(), "/foo/bar/baz")
        @Assert(pointerPath.getElement(0).value, "foo")
        @Assert(pointerPath.getElement(1).value, "bar")
        @Assert(pointerPath.getElement(2).value, "baz")

        // Test appending to JSON Path
        let pathPath = JsonNodePath
            .root(PathType.JsonPath)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
            .append(StringCacheManager.intern("baz"))
        @Assert(pathPath.size(), 3)
        @Assert(pathPath.toString(), "$.foo.bar.baz")

        // Test appending to URI Reference
        let uriPath = JsonNodePath
            .root(PathType.UriReference)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
            .append(StringCacheManager.intern("baz"))
        @Assert(uriPath.size(), 3)
        @Assert(uriPath.toString(), "foo/bar/baz")
        @Assert(uriPath.getElement(0).value, "foo")
        @Assert(uriPath.getElement(1).value, "bar")
        @Assert(uriPath.getElement(2).value, "baz")
    }

    @TestCase
    public func testAppendEmptyString(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern(""))
        @Assert(path.size(), 1)
        @Assert(path.toString(), "/")
        @Assert(path.isRoot(), true)
    }

    @TestCase
    public func testAppendSpecialCharacters(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
            .append(StringCacheManager.intern("test~1escape"))
        @Assert(path.size(), 3)
        @Assert(path.getElement(0).value, "foo/bar")
        @Assert(path.getElement(1).value, "baz~qux")
        @Assert(path.getElement(2).value, "test~1escape")
    }

    // ==================== Parent Tests ====================

    @TestCase
    public func testParent(): Unit {
        // Test parent for JSON Pointer
        let pointerPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        let parent = pointerPath.parent()
        @Assert(parent.size(), 1)
        @Assert(parent.toString(), "/foo")

        // Test parent of root
        let rootParent = JsonNodePath.root(PathType.JsonPointer).parent()
        @Assert(rootParent.isRoot(), true)
        @Assert(rootParent.toString(), String.empty)

        // Test parent for JSON Path
        let pathPath = JsonNodePath
            .root(PathType.JsonPath)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        let pathParent = pathPath.parent()
        @Assert(pathParent.size(), 1)
        @Assert(pathParent.toString(), "$.foo")

        // Test parent for URI Reference
        let uriPath = JsonNodePath
            .root(PathType.UriReference)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        let uriParent = uriPath.parent()
        @Assert(uriParent.size(), 1)
        // 对齐上游 URI_REFERENCE append 语义：根路径为空时直接拼接裸 token，无 "#" 前缀
        @Assert(uriParent.toString(), "foo")
    }

    @TestCase
    public func testParentChain(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
            .append(StringCacheManager.intern("baz"))
            .append(StringCacheManager.intern("qux"))

        let parent1 = path.parent()
        @Assert(parent1.toString(), "/foo/bar/baz")

        let parent2 = parent1.parent()
        @Assert(parent2.toString(), "/foo/bar")

        let parent3 = parent2.parent()
        @Assert(parent3.toString(), "/foo")

        let parent4 = parent3.parent()
        @Assert(parent4.toString(), String.empty)

        let parent5 = parent4.parent()
        @Assert(parent5.toString(), String.empty)
        @Assert(parent5.isRoot(), true)
    }

    // ==================== Last Tests ====================

    @TestCase
    public func testLast(): Unit {
        // Test last segment for JSON Pointer
        let pointerPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        @Assert(pointerPath.last().value, "bar")

        // Test last segment for root
        let root = JsonNodePath.root(PathType.JsonPointer)
        @Assert(root.last().value, "")

        // Test last segment for JSON Path
        let pathPath = JsonNodePath
            .root(PathType.JsonPath)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        @Assert(pathPath.last().value, "bar")

        // Test last segment for URI Reference
        let uriPath = JsonNodePath
            .root(PathType.UriReference)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        @Assert(uriPath.last().value, "bar")
    }

    @TestCase
    public func testLastWithEmptySegments(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern(""))
            .append(StringCacheManager.intern("bar"))
        @Assert(path.last().value, "bar")

        let path2 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern(""))
        @Assert(path2.last().value, String.empty)
    }

    // ==================== Size and Root Tests ====================

    @TestCase
    public func testSize(): Unit {
        let root = JsonNodePath.root(PathType.JsonPointer)
        @Assert(root.size(), 0)

        let path1 = root.append(StringCacheManager.intern("foo"))
        @Assert(path1.size(), 1)

        let path2 = path1.append(StringCacheManager.intern("bar"))
        @Assert(path2.size(), 2)

        let path3 = path2.append(StringCacheManager.intern("baz"))
        @Assert(path3.size(), 3)
    }

    @TestCase
    public func testIsRoot(): Unit {
        let root = JsonNodePath.root(PathType.JsonPointer)
        @Assert(root.isRoot(), true)

        let path = root.append(StringCacheManager.intern("foo"))
        @Assert(path.isRoot(), false)

        let emptyPath = JsonNodePath.root(PathType.JsonPath)
        @Assert(emptyPath.isRoot(), true)
    }

    // ==================== GetSegments Tests ====================

    @TestCase
    public func testGetSegments(): Unit {
        let segments = ArrayList<String>()
        segments.add("foo")
        segments.add("bar")
        segments.add("baz")

        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)

        @Assert(path.size(), 3)
        @Assert(path.getElement(0).value, "foo")
        @Assert(path.getElement(1).value, "bar")
        @Assert(path.getElement(2).value, "baz")
    }

    // ==================== GetElement Tests ====================

    @TestCase
    public func testGetElement(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
            .append(StringCacheManager.intern("baz"))

        @Assert(path.getElement(0).value, "foo")
        @Assert(path.getElement(1).value, "bar")
        @Assert(path.getElement(2).value, "baz")
    }

    @TestCase
    public func testGetElementOutOfBounds(): Unit {
        let path = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("foo"))

        // Test negative index
        @AssertThrows[IllegalArgumentException]({
            path.getElement(-1)
           })

        // Test index beyond size
        @AssertThrows[IllegalArgumentException]({
            path.getElement(5)
           })

        // Test index equal to size
        @AssertThrows[IllegalArgumentException]({
            path.getElement(1)
           })
    }

    // ==================== Array Index Tests ====================

    @TestCase
    public func testIsElementArrayIndex(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("items"))
            .append(StringCacheManager.intern("0"))
            .append(StringCacheManager.intern("name"))
            .append(StringCacheManager.intern("123"))
            .append(StringCacheManager.intern("test"))

        @Assert(path.isElementArrayIndex(0), false) // "items" is not an array index
        @Assert(path.isElementArrayIndex(1), true) // "0" is an array index
        @Assert(path.isElementArrayIndex(2), false) // "name" is not an array index
        @Assert(path.isElementArrayIndex(3), true) // "123" is an array index
        @Assert(path.isElementArrayIndex(4), false) // "test" is not an array index
    }

    @TestCase
    public func testTryElementAsArrayIndex(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("items"))
            .append(StringCacheManager.intern("0"))
            .append(StringCacheManager.intern("name"))
            .append(StringCacheManager.intern("123"))
            .append(StringCacheManager.intern("test"))

        // Test successful parsing
        if (let Some(arrayIndex) <- path.tryElementAsArrayIndex(1)) {
            @Assert(arrayIndex, 0)
        } else {
            @Fail("Expected Some(0) for index 1")
        }

        if (let Some(arrayIndex) <- path.tryElementAsArrayIndex(3)) {
            @Assert(arrayIndex, 123)
        } else {
            @Fail("Expected Some(123) for index 3")
        }

        // Test failed parsing
        let result1 = path.tryElementAsArrayIndex(0)
        @Assert(result1.isNone(), true)

        let result2 = path.tryElementAsArrayIndex(2)
        @Assert(result2.isNone(), true)

        let result3 = path.tryElementAsArrayIndex(4)
        @Assert(result3.isNone(), true)
    }

    // ==================== ToString Tests ====================

    @TestCase
    public func testToString(): Unit {
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))

        // Test toString() with current path type
        @Assert(path.toString(), "/foo/bar")
    }

    @TestCase
    public func testToStringWithSpecialCharacters(): Unit {
        // Test JSON Pointer with special characters
        let pointerPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
        @Assert(pointerPath.toString(), "/foo~1bar/baz~0qux")

        // Test JSON Path with special characters
        let pathPath = JsonNodePath
            .root(PathType.JsonPath)
            .append(StringCacheManager.intern("foo.bar"))
            .append(StringCacheManager.intern("baz[0]"))
        @Assert(pathPath.toString(), "$.foo\\.bar.baz\\[0\\]")

        // Test URI Reference with special characters
        let uriPath = JsonNodePath
            .root(PathType.UriReference)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
        @Assert(uriPath.toString(), "foo~1bar/baz~0qux")
    }

    // ==================== FromString Tests ====================

    @TestCase
    public func testFromString(): Unit {
        // Test creating from JSON Pointer string
        let pointerPath = JsonNodePath.fromString("foo/bar/baz", PathType.JsonPointer)
        @Assert(pointerPath.size(), 3)
        @Assert(pointerPath.toString(), "/foo/bar/baz")

        // Test creating from JSON Path string
        let pathPath = JsonNodePath.fromString("foo.bar.baz", PathType.JsonPath)
        @Assert(pathPath.size(), 3)
        @Assert(pathPath.toString(), "$.foo.bar.baz")

        // Test creating from empty string
        let emptyPath = JsonNodePath.fromString("", PathType.JsonPointer)
        @Assert(emptyPath.isRoot(), true)
        @Assert(emptyPath.toString(), String.empty)

        // Test creating from URI Reference string
        let uriPath = JsonNodePath.fromString("foo/bar/baz", PathType.UriReference)
        @Assert(uriPath.size(), 3)
        @Assert(uriPath.toString(), "foo/bar/baz")

        // Test creating from URI Reference with literal "#"（2 参 fromString 按字面解析，"#" 属于首段）
        let emptyUriPath = JsonNodePath.fromString("#", PathType.UriReference)
        @Assert(emptyUriPath.isRoot(), false)
        @Assert(emptyUriPath.toString(), "#")
    }

    @TestCase
    public func testFromStringAutoDetection(): Unit {
        // Test JSON Pointer format (starts with /)
        let pointerPath = JsonNodePath.fromString("/foo/bar/baz")
        @Assert(pointerPath.toString(), "/foo/bar/baz")

        // Test URI fragment format (starts with #)
        let fragmentPath = JsonNodePath.fromString("#/foo/bar/baz")
        @Assert(fragmentPath.toString(), "/foo/bar/baz")

        // Test URI Reference format (no leading /)
        let uriPath = JsonNodePath.fromString("foo/bar/baz")
        @Assert(uriPath.toString(), "foo/bar/baz")
    }

    @TestCase
    public func testFromStringEdgeCases(): Unit {
        // Test single slash
        let singleSlash = JsonNodePath.fromString("/", PathType.JsonPointer)
        @Assert(singleSlash.isRoot(), true)
        @Assert(singleSlash.toString(), String.empty)

        // Test single dot
        let singleDot = JsonNodePath.fromString(".", PathType.JsonPath)
        @Assert(singleDot.size(), 0)
        @Assert(singleDot.toString(), "$")

        // Test empty segments
        let emptySegments = JsonNodePath.fromString("//", PathType.JsonPointer)
        @Assert(emptySegments.size(), 0)
        @Assert(emptySegments.toString(), String.empty)
    }

    // ==================== Equality Tests ====================

    @TestCase
    public func testEquality(): Unit {
        // Test equal paths
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(path1 == path2, true)

        // Test different paths
        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JsonPointer)
        @Assert(path1 == path3, false)

        // Test different path types
        let path4 = JsonNodePath.fromString("$.foo.bar", PathType.JsonPath)
        @Assert(path1 == path4, false)

        // Test URI Reference equality
        let uriPath1 = JsonNodePath.fromString("#/foo/bar", PathType.UriReference)
        @Assert(uriPath1 == path2, false) // Different path types

        // Test root paths
        let root1 = JsonNodePath.root(PathType.JsonPointer)
        let root2 = JsonNodePath.root(PathType.JsonPointer)
        @Assert(root1 == root2, true)

        let root3 = JsonNodePath.root(PathType.JsonPath)
        @Assert(root1 == root3, false)
    }

    @TestCase
    public func testEqualityWithEmptySegments(): Unit {
        let path1 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern(""))
            .append(StringCacheManager.intern("bar"))
        let path2 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern(""))
            .append(StringCacheManager.intern("bar"))
        @Assert(path1 == path2, true)

        let path3 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern(""))
        @Assert(path1 == path3, false)
    }

    // ==================== Compare Tests ====================

    @TestCase
    public func testCompare(): Unit {
        // Test comparing paths of same type
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let path2 = JsonNodePath.fromString("/foo/baz", PathType.JsonPointer)
        @Assert(path1.compare(path2), Ordering.LT)

        // Test comparing paths of different types
        let path3 = JsonNodePath.fromString("$.foo.bar", PathType.JsonPath)
        @Assert(path1.compare(path3) != Ordering.EQ, true)

        // Test comparing equal paths
        let path4 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(path1.compare(path4), Ordering.EQ)

        // Test comparing URI Reference paths
        let uriPath1 = JsonNodePath.fromString("#/foo/bar", PathType.UriReference)
        let uriPath2 = JsonNodePath.fromString("#/foo/baz", PathType.UriReference)
        @Assert(uriPath1.compare(uriPath2), Ordering.LT)

        // Test comparing URI Reference with different path type
        let uriPath3 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(uriPath1.compare(uriPath3) != Ordering.EQ, true)
    }

    @TestCase
    public func testCompareWithDifferentLengths(): Unit {
        let shortPath = JsonNodePath.fromString("/foo", PathType.JsonPointer)
        let longPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        @Assert(shortPath.compare(longPath), Ordering.LT) // Shorter path comes first
        @Assert(longPath.compare(shortPath), Ordering.GT) // Longer path comes after

        let sameLength1 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let sameLength2 = JsonNodePath.fromString("/foo/baz", PathType.JsonPointer)
        @Assert(sameLength1.compare(sameLength2), Ordering.LT) // "bar" < "baz"
    }

    @TestCase
    public func testComparePathTypes(): Unit {
        let jsonPointer = JsonNodePath.fromString("/foo", PathType.JsonPointer)
        let jsonPath = JsonNodePath.fromString("$.foo", PathType.JsonPath)
        let uriRef = JsonNodePath.fromString("#foo", PathType.UriReference)

        // JSON_PATH comes before JSON_POINTER alphabetically
        @Assert(jsonPath.compare(jsonPointer), Ordering.LT)
        @Assert(jsonPointer.compare(jsonPath), Ordering.GT)

        // JSON_PATH comes before URI_REFERENCE alphabetically
        @Assert(jsonPath.compare(uriRef), Ordering.LT)
        @Assert(uriRef.compare(jsonPath), Ordering.GT)

        // JSON_POINTER comes before URI_REFERENCE alphabetically
        @Assert(jsonPointer.compare(uriRef), Ordering.LT)
        @Assert(uriRef.compare(jsonPointer), Ordering.GT)
    }

    // ==================== HashCode Tests ====================

    @TestCase
    public func testHashCode(): Unit {
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JsonPointer)

        // Equal paths should have equal hash codes
        @Assert(path1.hashCode(), path2.hashCode())

        // Different paths should have different hash codes (with high probability)
        @Assert(path1.hashCode() != path3.hashCode(), true)

        // Different path types should have different hash codes
        let path4 = JsonNodePath.fromString("$.foo.bar", PathType.JsonPath)
        @Assert(path1.hashCode() != path4.hashCode(), true)
    }

    // ==================== Immutability Tests ====================

    @TestCase
    public func testImmutability(): Unit {
        let originalPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern("bar"))
        let originalString = originalPath.toString()

        // Original path should remain unchanged
        @Assert(originalPath.toString(), originalString)
        @Assert(originalPath.size(), 2)

        // Appending should create a new path
        let newPath = originalPath.append(StringCacheManager.intern("baz"))
        @Assert(originalPath.toString(), originalString) // Original unchanged
        @Assert(newPath.toString(), "/foo/bar/baz") // New path modified
    }

    // ==================== Edge Cases and Error Handling ====================

    @TestCase
    public func testEdgeCases(): Unit {
        // Test with very long segments
        let longSegment = String(Array<Rune>(1000) {_ => r'a'})
        let path = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern(longSegment))
        @Assert(path.size(), 1)
        @Assert(path.getElement(0).value, longSegment)

        // Test with unicode characters
        let unicodePath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("café"))
            .append(StringCacheManager.intern("résumé"))
            .append(StringCacheManager.intern("über"))
        @Assert(unicodePath.size(), 3)
        @Assert(unicodePath.getElement(0).value, "café")
        @Assert(unicodePath.getElement(1).value, "résumé")
        @Assert(unicodePath.getElement(2).value, "über")
    }

    @TestCase
    public func testSpecialCharacters(): Unit {
        // Test JSON Pointer with special characters
        let pointerPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
        @Assert(pointerPath.toString(), "/foo~1bar/baz~0qux")

        // Test JSON Path with special characters
        let pathPath = JsonNodePath
            .root(PathType.JsonPath)
            .append(StringCacheManager.intern("foo.bar"))
            .append(StringCacheManager.intern("baz[0]"))
        @Assert(pathPath.toString(), "$.foo\\.bar.baz\\[0\\]")

        // Test URI Reference with special characters
        let uriPath = JsonNodePath
            .root(PathType.UriReference)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
        @Assert(uriPath.toString(), "foo~1bar/baz~0qux")

        // Test URI Reference with percent-encoded characters
        let uriPath2 = JsonNodePath
            .root(PathType.UriReference)
            .append(StringCacheManager.intern("foo%20bar"))
            .append(StringCacheManager.intern("baz%2Fqux"))
        @Assert(uriPath2.toString(), "foo~220bar/baz~22Fqux")
    }

    // ==================== StartsWith Tests ====================

    @TestCase
    public func testStartsWith(): Unit {
        // Test basic startsWith functionality
        let path1 = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(path1.startsWith(path2), true) // path1 starts with path2

        let path3 = JsonNodePath.fromString("/foo/qux", PathType.JsonPointer)
        @Assert(path1.startsWith(path3), false) // path1 does not start with path3

        let path4 = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JsonPointer)
        @Assert(path1.startsWith(path4), false) // path1 does not start with longer path4
    }

    @TestCase
    public func testStartsWithSameLength(): Unit {
        // Test when paths have the same length
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(path1.startsWith(path2), true) // Equal paths

        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JsonPointer)
        @Assert(path1.startsWith(path3), false) // Same length but different segments
    }

    @TestCase
    public func testStartsWithShorterPath(): Unit {
        // Test when the other path is shorter
        let longPath = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JsonPointer)
        let shortPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(longPath.startsWith(shortPath), true) // Long path starts with short path

        let differentShortPath = JsonNodePath.fromString("/foo/qux", PathType.JsonPointer)
        @Assert(longPath.startsWith(differentShortPath), false) // Different prefix
    }

    @TestCase
    public func testStartsWithLongerPath(): Unit {
        // Test when the other path is longer
        let shortPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let longPath = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JsonPointer)
        @Assert(shortPath.startsWith(longPath), false) // Short path cannot start with longer path
    }

    @TestCase
    public func testStartsWithRoot(): Unit {
        // Test with root paths
        let root = JsonNodePath.root(PathType.JsonPointer)
        let path = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        @Assert(path.startsWith(root), true) // Any path starts with root
        @Assert(root.startsWith(path), false) // Root does not start with non-root path
        @Assert(root.startsWith(root), true) // Root starts with itself
    }

    @TestCase
    public func testStartsWithDifferentPathTypes(): Unit {
        // Test with different path types
        let pointerPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let pathPath = JsonNodePath.fromString("$.foo.bar", PathType.JsonPath)
        let uriPath = JsonNodePath.fromString("#foo/bar", PathType.UriReference)

        // Different path types should always return false
        @Assert(pointerPath.startsWith(pathPath), false)
        @Assert(pointerPath.startsWith(uriPath), false)
        @Assert(pathPath.startsWith(pointerPath), false)
        @Assert(pathPath.startsWith(uriPath), false)
        @Assert(uriPath.startsWith(pointerPath), false)
        @Assert(uriPath.startsWith(pathPath), false)
    }

    @TestCase
    public func testStartsWithEmptySegments(): Unit {
        // Test with paths containing empty segments
        let path1 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern(""))
            .append(StringCacheManager.intern("bar"))
        let path2 = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern(""))

        @Assert(path1.startsWith(path2), true) // path1 starts with path2

        let path3 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern(""))
        @Assert(path1.startsWith(path3), false) // Different empty segment positions
    }

    @TestCase
    public func testStartsWithSingleSegment(): Unit {
        // Test with single segment paths
        let singlePath = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("foo"))
        let root = JsonNodePath.root(PathType.JsonPointer)

        @Assert(singlePath.startsWith(root), true) // Single segment path starts with root
        @Assert(root.startsWith(singlePath), false) // Root does not start with single segment

        let anotherSinglePath = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("bar"))
        @Assert(singlePath.startsWith(anotherSinglePath), false) // Different single segments
    }

    @TestCase
    public func testStartsWithSpecialCharacters(): Unit {
        // Test with paths containing special characters
        let path1 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
        let path2 = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("foo/bar"))

        @Assert(path1.startsWith(path2), true) // path1 starts with path2

        let path3 = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("foo/baz"))
        @Assert(path1.startsWith(path3), false) // Different special characters
    }

    @TestCase
    public func testStartsWithAllPathTypes(): Unit {
        // Test startsWith with all path types
        let pointerPath1 = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)
        let pointerPath2 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        @Assert(pointerPath1.startsWith(pointerPath2), true)

        let pathPath1 = JsonNodePath.fromString("$.foo.bar.baz", PathType.JsonPath)
        let pathPath2 = JsonNodePath.fromString("$.foo.bar", PathType.JsonPath)
        @Assert(pathPath1.startsWith(pathPath2), true)

        let uriPath1 = JsonNodePath.fromString("#foo/bar/baz", PathType.UriReference)
        let uriPath2 = JsonNodePath.fromString("#foo/bar", PathType.UriReference)
        @Assert(uriPath1.startsWith(uriPath2), true)
    }

    @TestCase
    public func testStartsWithEdgeCases(): Unit {
        // Test edge cases
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)

        // Test with itself
        @Assert(path.startsWith(path), true)

        // Test with root of same type
        let root = JsonNodePath.root(PathType.JsonPointer)
        @Assert(path.startsWith(root), true)

        // Test with root of different type
        let differentRoot = JsonNodePath.root(PathType.JsonPath)
        @Assert(path.startsWith(differentRoot), false)

        // Test with very long path
        let longPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("a"))
            .append(StringCacheManager.intern("b"))
            .append(StringCacheManager.intern("c"))
            .append(StringCacheManager.intern("d"))
            .append(StringCacheManager.intern("e"))
            .append(StringCacheManager.intern("f"))
            .append(StringCacheManager.intern("g"))
            .append(StringCacheManager.intern("h"))
            .append(StringCacheManager.intern("i"))
            .append(StringCacheManager.intern("j"))
        let shortPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("a"))
            .append(StringCacheManager.intern("b"))
            .append(StringCacheManager.intern("c"))
        @Assert(longPath.startsWith(shortPath), true)
    }

    // ==================== Contains Tests ====================

    @TestCase
    public func testContains(): Unit {
        // Test basic contains functionality
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)
        @Assert(path.contains(StringCacheManager.intern("foo")), true) // "foo" is found in the path
        @Assert(path.contains(StringCacheManager.intern("bar")), true) // "bar" is found in the path
        @Assert(path.contains(StringCacheManager.intern("baz")), true) // "baz" is found in the path
        @Assert(path.contains(StringCacheManager.intern("qux")), false) // "qux" is not found in the path
    }

    @TestCase
    public func testContainsWithNumericSegments(): Unit {
        // Test with paths containing numeric segments
        let numericPath = JsonNodePath.fromString("/items/0/name", PathType.JsonPointer)
        @Assert(numericPath.contains(StringCacheManager.intern("0")), false) // Numbers are not matched
        @Assert(numericPath.contains(StringCacheManager.intern("items")), true) // String segments are matched
        @Assert(numericPath.contains(StringCacheManager.intern("name")), true) // String segments are matched

        let mixedPath = JsonNodePath.fromString("/data/123/field", PathType.JsonPointer)
        @Assert(mixedPath.contains(StringCacheManager.intern("123")), false) // Numbers are not matched
        @Assert(mixedPath.contains(StringCacheManager.intern("data")), true) // String segments are matched
        @Assert(mixedPath.contains(StringCacheManager.intern("field")), true) // String segments are matched
    }

    @TestCase
    public func testContainsWithNegativeNumbers(): Unit {
        // Test with negative numbers
        let path = JsonNodePath.fromString("/array/-1/value", PathType.JsonPointer)
        @Assert(path.contains(StringCacheManager.intern("-1")), false) // Negative numbers are not matched
        @Assert(path.contains(StringCacheManager.intern("array")), true) // String segments are matched
        @Assert(path.contains(StringCacheManager.intern("value")), true) // String segments are matched
    }

    @TestCase
    public func testContainsWithSingleSegment(): Unit {
        // Test with single segment paths
        let singlePath = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("foo"))
        @Assert(singlePath.contains(StringCacheManager.intern("foo")), true) // Single segment is found
        @Assert(singlePath.contains(StringCacheManager.intern("bar")), false) // Different segment is not found
    }

    @TestCase
    public func testContainsWithRoot(): Unit {
        // Test with root paths
        let root = JsonNodePath.root(PathType.JsonPointer)
        @Assert(root.contains(StringCacheManager.intern("")), false) // Root has no segments to match

        let path = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern("foo"))
        @Assert(path.contains(StringCacheManager.intern("foo")), true) // Single segment is found
    }

    @TestCase
    public func testContainsWithEmptySegments(): Unit {
        // Test with paths containing empty segments
        let path1 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern(""))
            .append(StringCacheManager.intern("bar"))
        @Assert(path1.contains(StringCacheManager.intern("bar")), true) // Non-empty segment is found

        let path2 = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo"))
            .append(StringCacheManager.intern(""))
        @Assert(path2.contains(StringCacheManager.intern("")), true) // Empty segment is found
        @Assert(path2.contains(StringCacheManager.intern("foo")), true) // Non-empty segment is found
    }

    @TestCase
    public func testContainsWithSpecialCharacters(): Unit {
        // Test with paths containing special characters
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("foo/bar"))
            .append(StringCacheManager.intern("baz~qux"))
            .append(StringCacheManager.intern("test~1escape"))

        @Assert(path.contains(StringCacheManager.intern("foo/bar")), true) // Special characters in segment
        @Assert(path.contains(StringCacheManager.intern("baz~qux")), true) // Tilde in segment
        @Assert(path.contains(StringCacheManager.intern("test~1escape")), true) // Escaped characters
        @Assert(path.contains(StringCacheManager.intern("foo")), false) // Partial match is not found
        @Assert(path.contains(StringCacheManager.intern("bar")), false) // Partial match is not found
    }

    @TestCase
    public func testContainsWithUnicode(): Unit {
        // Test with unicode characters
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("café"))
            .append(StringCacheManager.intern("résumé"))
            .append(StringCacheManager.intern("über"))

        @Assert(path.contains(StringCacheManager.intern("café")), true) // Unicode segment is found
        @Assert(path.contains(StringCacheManager.intern("résumé")), true) // Unicode segment is found
        @Assert(path.contains(StringCacheManager.intern("über")), true) // Unicode segment is found
        @Assert(path.contains(StringCacheManager.intern("cafe")), false) // Different unicode is not found
    }

    @TestCase
    public func testContainsWithAllPathTypes(): Unit {
        // Test contains with all path types
        let pointerPath = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)
        @Assert(pointerPath.contains(StringCacheManager.intern("foo")), true)
        @Assert(pointerPath.contains(StringCacheManager.intern("bar")), true)
        @Assert(pointerPath.contains(StringCacheManager.intern("baz")), true)

        let pathPath = JsonNodePath.fromString("$.foo.bar.baz", PathType.JsonPath)
        @Assert(pathPath.contains(StringCacheManager.intern("foo")), true)
        @Assert(pathPath.contains(StringCacheManager.intern("bar")), true)
        @Assert(pathPath.contains(StringCacheManager.intern("baz")), true)

        let uriPath = JsonNodePath.fromString("#foo/bar/baz", PathType.UriReference)
        // URI_REFERENCE 无前缀概念，2 参 fromString 按字面解析，"#" 保留在首段
        @Assert(uriPath.contains(StringCacheManager.intern("foo")), false)
        @Assert(uriPath.contains(StringCacheManager.intern("bar")), true)
        @Assert(uriPath.contains(StringCacheManager.intern("baz")), true)
    }

    @TestCase
    public func testContainsWithLongPaths(): Unit {
        // Test with longer paths
        let longPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("level1"))
            .append(StringCacheManager.intern("level2"))
            .append(StringCacheManager.intern("level3"))
            .append(StringCacheManager.intern("level4"))
            .append(StringCacheManager.intern("level5"))

        @Assert(longPath.contains(StringCacheManager.intern("level1")), true) // First level
        @Assert(longPath.contains(StringCacheManager.intern("level3")), true) // Middle level
        @Assert(longPath.contains(StringCacheManager.intern("level5")), true) // Last level
        @Assert(longPath.contains(StringCacheManager.intern("level6")), false) // Non-existent level
        @Assert(longPath.contains(StringCacheManager.intern("level")), false) // Partial match is not found
    }

    @TestCase
    public func testContainsCaseSensitivity(): Unit {
        // Test case sensitivity
        let path = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("Foo"))
            .append(StringCacheManager.intern("BAR"))
            .append(StringCacheManager.intern("baz"))

        @Assert(path.contains(StringCacheManager.intern("Foo")), true) // Exact case match
        @Assert(path.contains(StringCacheManager.intern("foo")), false) // Different case
        @Assert(path.contains(StringCacheManager.intern("BAR")), true) // Exact case match
        @Assert(path.contains(StringCacheManager.intern("bar")), false) // Different case
        @Assert(path.contains(StringCacheManager.intern("baz")), true) // Exact case match
        @Assert(path.contains(StringCacheManager.intern("BAZ")), false) // Different case
    }

    @TestCase
    public func testContainsEdgeCases(): Unit {
        // Test edge cases
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JsonPointer)

        // Test with empty string
        @Assert(path.contains(StringCacheManager.intern("")), false) // Empty string should not match

        // Test with very long segment
        let longSegment = String(Array<Rune>(1000) {_ => r'a'})
        let longPath = JsonNodePath.root(PathType.JsonPointer).append(StringCacheManager.intern(longSegment))
        @Assert(longPath.contains(StringCacheManager.intern(longSegment)), true) // Very long segment is found

        // Test with numeric strings that look like numbers
        let numericStringPath = JsonNodePath
            .root(PathType.JsonPointer)
            .append(StringCacheManager.intern("123abc"))
            .append(StringCacheManager.intern("abc123"))
        @Assert(numericStringPath.contains(StringCacheManager.intern("123abc")), true) // String with numbers is matched
        @Assert(numericStringPath.contains(StringCacheManager.intern("abc123")), true) // String with numbers is matched
    }
}
