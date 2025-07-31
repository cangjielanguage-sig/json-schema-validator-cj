package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.AssertThrows

@Test
public class JsonNodePathTest {
    
    // ==================== Constructor and Root Tests ====================
    
    @TestCase
    public func testRoot(): Unit {
        // Test JSON Pointer root
        let pointerRoot = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(pointerRoot.isRoot(), true)
        @Assert(pointerRoot.size(), 0)
        @Assert(pointerRoot.toString(), String.empty)

        // Test JSON Path root
        let pathRoot = JsonNodePath.root(PathType.JSON_PATH)
        @Assert(pathRoot.isRoot(), true)
        @Assert(pathRoot.size(), 0)
        @Assert(pathRoot.toString(), "$")

        // Test URI Reference root
        let uriRoot = JsonNodePath.root(PathType.URI_REFERENCE)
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
        
        let path = JsonNodePath(segments, PathType.JSON_POINTER)
        @Assert(path.size(), 3)
        @Assert(path.toString(), "/foo/bar/baz")
        @Assert(path.getSegments().get(0), "foo")
        @Assert(path.getSegments().get(1), "bar")
        @Assert(path.getSegments().get(2), "baz")
    }

    // ==================== Append Tests ====================
    
    @TestCase
    public func testAppend(): Unit {
        // Test appending to JSON Pointer
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("bar").append("baz")
        @Assert(pointerPath.size(), 3)
        @Assert(pointerPath.toString(), "/foo/bar/baz")
        @Assert(pointerPath.getSegments().get(0), "foo")
        @Assert(pointerPath.getSegments().get(1), "bar")
        @Assert(pointerPath.getSegments().get(2), "baz")

        // Test appending to JSON Path
        let pathPath = JsonNodePath.root(PathType.JSON_PATH).append("foo").append("bar").append("baz")
        @Assert(pathPath.size(), 3)
        @Assert(pathPath.toString(), "$.foo.bar.baz")

        // Test appending to URI Reference
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE).append("foo").append("bar").append("baz")
        @Assert(uriPath.size(), 3)
        @Assert(uriPath.toString(), "#foo/bar/baz")
        @Assert(uriPath.getSegments().get(0), "foo")
        @Assert(uriPath.getSegments().get(1), "bar")
        @Assert(uriPath.getSegments().get(2), "baz")
    }

    @TestCase
    public func testAppendEmptyString(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER).append("")
        @Assert(path.size(), 0)
        @Assert(path.toString(), String.empty)
        @Assert(path.isRoot(), true)
    }

    @TestCase
    public func testAppendSpecialCharacters(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo/bar")
            .append("baz~qux")
            .append("test~1escape")
        @Assert(path.size(), 3)
        @Assert(path.getSegments().get(0), "foo/bar")
        @Assert(path.getSegments().get(1), "baz~qux")
        @Assert(path.getSegments().get(2), "test~1escape")
    }

    // ==================== Parent Tests ====================
    
    @TestCase
    public func testParent(): Unit {
        // Test parent for JSON Pointer
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("bar")
        let parent = pointerPath.parent()
        @Assert(parent.size(), 1)
        @Assert(parent.toString(), "/foo")

        // Test parent of root
        let rootParent = JsonNodePath.root(PathType.JSON_POINTER).parent()
        @Assert(rootParent.isRoot(), true)
        @Assert(rootParent.toString(), String.empty)

        // Test parent for JSON Path
        let pathPath = JsonNodePath.root(PathType.JSON_PATH).append("foo").append("bar")
        let pathParent = pathPath.parent()
        @Assert(pathParent.size(), 1)
        @Assert(pathParent.toString(), "$.foo")

        // Test parent for URI Reference
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE).append("foo").append("bar")
        let uriParent = uriPath.parent()
        @Assert(uriParent.size(), 1)
        @Assert(uriParent.toString(), "#foo")
    }

    @TestCase
    public func testParentChain(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo")
            .append("bar")
            .append("baz")
            .append("qux")
        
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
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("bar")
        @Assert(pointerPath.last(), "bar")

        // Test last segment for root
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(root.last(), "")

        // Test last segment for JSON Path
        let pathPath = JsonNodePath.root(PathType.JSON_PATH).append("foo").append("bar")
        @Assert(pathPath.last(), "bar")

        // Test last segment for URI Reference
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE).append("foo").append("bar")
        @Assert(uriPath.last(), "bar")
    }

    @TestCase
    public func testLastWithEmptySegments(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER).append("").append("bar")
        @Assert(path.last(), "bar")
        
        let path2 = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("")
        @Assert(path2.last(), "foo")
    }

    // ==================== Size and Root Tests ====================
    
    @TestCase
    public func testSize(): Unit {
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(root.size(), 0)
        
        let path1 = root.append("foo")
        @Assert(path1.size(), 1)
        
        let path2 = path1.append("bar")
        @Assert(path2.size(), 2)
        
        let path3 = path2.append("baz")
        @Assert(path3.size(), 3)
    }

    @TestCase
    public func testIsRoot(): Unit {
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(root.isRoot(), true)
        
        let path = root.append("foo")
        @Assert(path.isRoot(), false)
        
        let emptyPath = JsonNodePath(ArrayList<String>(), PathType.JSON_PATH)
        @Assert(emptyPath.isRoot(), true)
    }

    // ==================== GetSegments Tests ====================
    
    @TestCase
    public func testGetSegments(): Unit {
        let segments = ArrayList<String>()
        segments.add("foo")
        segments.add("bar")
        segments.add("baz")
        
        let path = JsonNodePath(segments, PathType.JSON_POINTER)
        let returnedSegments = path.getSegments()
        
        @Assert(returnedSegments.size, 3)
        @Assert(returnedSegments.get(0), "foo")
        @Assert(returnedSegments.get(1), "bar")
        @Assert(returnedSegments.get(2), "baz")
        
        // Test that returned list is a copy
        returnedSegments.add("qux")
        @Assert(path.getSegments().size, 3) // Original path unchanged
    }

    // ==================== GetElement Tests ====================
    
    @TestCase
    public func testGetElement(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo")
            .append("bar")
            .append("baz")
        
        @Assert(path.getElement(0), "foo")
        @Assert(path.getElement(1), "bar")
        @Assert(path.getElement(2), "baz")
    }

    @TestCase
    public func testGetElementOutOfBounds(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER).append("foo")
        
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
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("items")
            .append("0")
            .append("name")
            .append("123")
            .append("test")
        
        @Assert(path.isElementArrayIndex(0), false)  // "items" is not an array index
        @Assert(path.isElementArrayIndex(1), true)   // "0" is an array index
        @Assert(path.isElementArrayIndex(2), false)  // "name" is not an array index
        @Assert(path.isElementArrayIndex(3), true)   // "123" is an array index
        @Assert(path.isElementArrayIndex(4), false)  // "test" is not an array index
    }

    @TestCase
    public func testTryElementAsArrayIndex(): Unit {
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("items")
            .append("0")
            .append("name")
            .append("123")
            .append("test")
        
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
        let path = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("bar")
        
        // Test toString() with current path type
        @Assert(path.toString(), "/foo/bar")
        
        // Test toString(pathType) with different path types
        @Assert(path.toString(PathType.JSON_POINTER), "/foo/bar")
        @Assert(path.toString(PathType.JSON_PATH), "$.foo.bar")
        @Assert(path.toString(PathType.URI_REFERENCE), "#foo/bar")
    }

    @TestCase
    public func testToStringWithSpecialCharacters(): Unit {
        // Test JSON Pointer with special characters
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER).append("foo/bar").append("baz~qux")
        @Assert(pointerPath.toString(), "/foo~1bar/baz~0qux")

        // Test JSON Path with special characters
        let pathPath = JsonNodePath.root(PathType.JSON_PATH).append("foo.bar").append("baz[0]")
        @Assert(pathPath.toString(), "$.foo\\.bar.baz\\[0\\]")

        // Test URI Reference with special characters
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE).append("foo/bar").append("baz~qux")
        @Assert(uriPath.toString(), "#foo~1bar/baz~0qux")
    }

    // ==================== FromString Tests ====================
    
    @TestCase
    public func testFromString(): Unit {
        // Test creating from JSON Pointer string
        let pointerPath = JsonNodePath.fromString("foo/bar/baz", PathType.JSON_POINTER)
        @Assert(pointerPath.size(), 3)
        @Assert(pointerPath.toString(), "/foo/bar/baz")

        // Test creating from JSON Path string
        let pathPath = JsonNodePath.fromString("foo.bar.baz", PathType.JSON_PATH)
        @Assert(pathPath.size(), 3)
        @Assert(pathPath.toString(), "$.foo.bar.baz")

        // Test creating from empty string
        let emptyPath = JsonNodePath.fromString("", PathType.JSON_POINTER)
        @Assert(emptyPath.isRoot(), true)
        @Assert(emptyPath.toString(), String.empty)

        // Test creating from URI Reference string
        let uriPath = JsonNodePath.fromString("foo/bar/baz", PathType.URI_REFERENCE)
        @Assert(uriPath.size(), 3)
        @Assert(uriPath.toString(), "#foo/bar/baz")

        // Test creating from URI Reference with empty fragment
        let emptyUriPath = JsonNodePath.fromString("#", PathType.URI_REFERENCE)
        @Assert(emptyUriPath.isRoot(), true)
        @Assert(emptyUriPath.toString(), String.empty)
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
        @Assert(uriPath.toString(), "#foo/bar/baz")
    }

    @TestCase
    public func testFromStringEdgeCases(): Unit {
        // Test single slash
        let singleSlash = JsonNodePath.fromString("/", PathType.JSON_POINTER)
        @Assert(singleSlash.isRoot(), true)
        @Assert(singleSlash.toString(), String.empty)
        
        // Test single dot
        let singleDot = JsonNodePath.fromString(".", PathType.JSON_PATH)
        @Assert(singleDot.size(), 0)
        @Assert(singleDot.toString(), "$")
        
        // Test empty segments
        let emptySegments = JsonNodePath.fromString("//", PathType.JSON_POINTER)
        @Assert(emptySegments.size(), 0)
        @Assert(emptySegments.toString(), String.empty)
    }

    // ==================== Equality Tests ====================
    
    @TestCase
    public func testEquality(): Unit {
        // Test equal paths
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(path1 == path2, true)

        // Test different paths
        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
        @Assert(path1 == path3, false)

        // Test different path types
        let path4 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
        @Assert(path1 == path4, false)

        // Test URI Reference equality
        let uriPath1 = JsonNodePath.fromString("#/foo/bar", PathType.URI_REFERENCE)
        let uriPath2 = JsonNodePath.fromString("#/foo/bar", PathType.URI_REFERENCE)
        @Assert(uriPath1 == path2, false) // Different path types

        // Test root paths
        let root1 = JsonNodePath.root(PathType.JSON_POINTER)
        let root2 = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(root1 == root2, true)
        
        let root3 = JsonNodePath.root(PathType.JSON_PATH)
        @Assert(root1 == root3, false)
    }

    @TestCase
    public func testEqualityWithEmptySegments(): Unit {
        let path1 = JsonNodePath.root(PathType.JSON_POINTER).append("").append("bar")
        let path2 = JsonNodePath.root(PathType.JSON_POINTER).append("").append("bar")
        @Assert(path1 == path2, true)
        
        let path3 = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("")
        @Assert(path1 == path3, false)
    }

    // ==================== Compare Tests ====================
    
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
    public func testCompareWithDifferentLengths(): Unit {
        let shortPath = JsonNodePath.fromString("/foo", PathType.JSON_POINTER)
        let longPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        
        @Assert(shortPath.compare(longPath), Ordering.LT)  // Shorter path comes first
        @Assert(longPath.compare(shortPath), Ordering.GT)  // Longer path comes after
        
        let sameLength1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let sameLength2 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
        @Assert(sameLength1.compare(sameLength2), Ordering.LT)  // "bar" < "baz"
    }

    @TestCase
    public func testComparePathTypes(): Unit {
        let jsonPointer = JsonNodePath.fromString("/foo", PathType.JSON_POINTER)
        let jsonPath = JsonNodePath.fromString("$.foo", PathType.JSON_PATH)
        let uriRef = JsonNodePath.fromString("#foo", PathType.URI_REFERENCE)
        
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
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
        
        // Equal paths should have equal hash codes
        @Assert(path1.hashCode(), path2.hashCode())
        
        // Different paths should have different hash codes (with high probability)
        @Assert(path1.hashCode() != path3.hashCode(), true)
        
        // Different path types should have different hash codes
        let path4 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
        @Assert(path1.hashCode() != path4.hashCode(), true)
    }

    // ==================== Immutability Tests ====================
    
    @TestCase
    public func testImmutability(): Unit {
        let originalPath = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("bar")
        let originalString = originalPath.toString()
        
        // Modify the returned segments list
        let segments = originalPath.getSegments()
        segments.add("baz")
        
        // Original path should remain unchanged
        @Assert(originalPath.toString(), originalString)
        @Assert(originalPath.size(), 2)
        
        // Appending should create a new path
        let newPath = originalPath.append("baz")
        @Assert(originalPath.toString(), originalString)  // Original unchanged
        @Assert(newPath.toString(), "/foo/bar/baz")       // New path modified
    }

    // ==================== Edge Cases and Error Handling ====================
    
    @TestCase
    public func testEdgeCases(): Unit {
        // Test with very long segments
        let longSegment = String(Array<Rune>(1000) { _ => r'a' })
        let path = JsonNodePath.root(PathType.JSON_POINTER).append(longSegment)
        @Assert(path.size(), 1)
        @Assert(path.getElement(0), longSegment)
        
        // Test with unicode characters
        let unicodePath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("café")
            .append("résumé")
            .append("über")
        @Assert(unicodePath.size(), 3)
        @Assert(unicodePath.getElement(0), "café")
        @Assert(unicodePath.getElement(1), "résumé")
        @Assert(unicodePath.getElement(2), "über")
    }

    @TestCase
    public func testSpecialCharacters(): Unit {
        // Test JSON Pointer with special characters
        let pointerPath = JsonNodePath.root(PathType.JSON_POINTER).append("foo/bar").append("baz~qux")
        @Assert(pointerPath.toString(), "/foo~1bar/baz~0qux")

        // Test JSON Path with special characters
        let pathPath = JsonNodePath.root(PathType.JSON_PATH).append("foo.bar").append("baz[0]")
        @Assert(pathPath.toString(), "$.foo\\.bar.baz\\[0\\]")

        // Test URI Reference with special characters
        let uriPath = JsonNodePath.root(PathType.URI_REFERENCE).append("foo/bar").append("baz~qux")
        @Assert(uriPath.toString(), "#foo~1bar/baz~0qux")

        // Test URI Reference with percent-encoded characters
        let uriPath2 = JsonNodePath.root(PathType.URI_REFERENCE).append("foo%20bar").append("baz%2Fqux")
        @Assert(uriPath2.toString(), "#foo~220bar/baz~22Fqux")
    }

    // ==================== StartsWith Tests ====================
    
    @TestCase
    public func testStartsWith(): Unit {
        // Test basic startsWith functionality
        let path1 = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(path1.startsWith(path2), true)  // path1 starts with path2
        
        let path3 = JsonNodePath.fromString("/foo/qux", PathType.JSON_POINTER)
        @Assert(path1.startsWith(path3), false)  // path1 does not start with path3
        
        let path4 = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JSON_POINTER)
        @Assert(path1.startsWith(path4), false)  // path1 does not start with longer path4
    }

    @TestCase
    public func testStartsWithSameLength(): Unit {
        // Test when paths have the same length
        let path1 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let path2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(path1.startsWith(path2), true)  // Equal paths
        
        let path3 = JsonNodePath.fromString("/foo/baz", PathType.JSON_POINTER)
        @Assert(path1.startsWith(path3), false)  // Same length but different segments
    }

    @TestCase
    public func testStartsWithShorterPath(): Unit {
        // Test when the other path is shorter
        let longPath = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JSON_POINTER)
        let shortPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(longPath.startsWith(shortPath), true)  // Long path starts with short path
        
        let differentShortPath = JsonNodePath.fromString("/foo/qux", PathType.JSON_POINTER)
        @Assert(longPath.startsWith(differentShortPath), false)  // Different prefix
    }

    @TestCase
    public func testStartsWithLongerPath(): Unit {
        // Test when the other path is longer
        let shortPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let longPath = JsonNodePath.fromString("/foo/bar/baz/qux", PathType.JSON_POINTER)
        @Assert(shortPath.startsWith(longPath), false)  // Short path cannot start with longer path
    }

    @TestCase
    public func testStartsWithRoot(): Unit {
        // Test with root paths
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        let path = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        
        @Assert(path.startsWith(root), true)  // Any path starts with root
        @Assert(root.startsWith(path), false)  // Root does not start with non-root path
        @Assert(root.startsWith(root), true)   // Root starts with itself
    }

    @TestCase
    public func testStartsWithDifferentPathTypes(): Unit {
        // Test with different path types
        let pointerPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let pathPath = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
        let uriPath = JsonNodePath.fromString("#foo/bar", PathType.URI_REFERENCE)
        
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
        let path1 = JsonNodePath.root(PathType.JSON_POINTER).append("").append("bar")
        let path2 = JsonNodePath.root(PathType.JSON_POINTER).append("")
        
        @Assert(path1.startsWith(path2), true)  // path1 starts with path2
        
        let path3 = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("")
        @Assert(path1.startsWith(path3), false)  // Different empty segment positions
    }

    @TestCase
    public func testStartsWithSingleSegment(): Unit {
        // Test with single segment paths
        let singlePath = JsonNodePath.root(PathType.JSON_POINTER).append("foo")
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        
        @Assert(singlePath.startsWith(root), true)  // Single segment path starts with root
        @Assert(root.startsWith(singlePath), false)  // Root does not start with single segment
        
        let anotherSinglePath = JsonNodePath.root(PathType.JSON_POINTER).append("bar")
        @Assert(singlePath.startsWith(anotherSinglePath), false)  // Different single segments
    }

    @TestCase
    public func testStartsWithSpecialCharacters(): Unit {
        // Test with paths containing special characters
        let path1 = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo/bar")
            .append("baz~qux")
        let path2 = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo/bar")
        
        @Assert(path1.startsWith(path2), true)  // path1 starts with path2
        
        let path3 = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo/baz")
        @Assert(path1.startsWith(path3), false)  // Different special characters
    }

    @TestCase
    public func testStartsWithAllPathTypes(): Unit {
        // Test startsWith with all path types
        let pointerPath1 = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        let pointerPath2 = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        @Assert(pointerPath1.startsWith(pointerPath2), true)
        
        let pathPath1 = JsonNodePath.fromString("$.foo.bar.baz", PathType.JSON_PATH)
        let pathPath2 = JsonNodePath.fromString("$.foo.bar", PathType.JSON_PATH)
        @Assert(pathPath1.startsWith(pathPath2), true)
        
        let uriPath1 = JsonNodePath.fromString("#foo/bar/baz", PathType.URI_REFERENCE)
        let uriPath2 = JsonNodePath.fromString("#foo/bar", PathType.URI_REFERENCE)
        @Assert(uriPath1.startsWith(uriPath2), true)
    }

    @TestCase
    public func testStartsWithEdgeCases(): Unit {
        // Test edge cases
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        
        // Test with itself
        @Assert(path.startsWith(path), true)
        
        // Test with root of same type
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(path.startsWith(root), true)
        
        // Test with root of different type
        let differentRoot = JsonNodePath.root(PathType.JSON_PATH)
        @Assert(path.startsWith(differentRoot), false)
        
        // Test with very long path
        let longPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("a").append("b").append("c").append("d").append("e")
            .append("f").append("g").append("h").append("i").append("j")
        let shortPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("a").append("b").append("c")
        @Assert(longPath.startsWith(shortPath), true)
    }

    // ==================== Contains Tests ====================
    
    @TestCase
    public func testContains(): Unit {
        // Test basic contains functionality
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        @Assert(path.contains("foo"), true)   // "foo" is found in the path
        @Assert(path.contains("bar"), true)   // "bar" is found in the path
        @Assert(path.contains("baz"), true)   // "baz" is found in the path
        @Assert(path.contains("qux"), false)  // "qux" is not found in the path
    }

    @TestCase
    public func testContainsWithNumericSegments(): Unit {
        // Test with paths containing numeric segments
        let numericPath = JsonNodePath.fromString("/items/0/name", PathType.JSON_POINTER)
        @Assert(numericPath.contains("0"), false)      // Numbers are not matched
        @Assert(numericPath.contains("items"), true)   // String segments are matched
        @Assert(numericPath.contains("name"), true)    // String segments are matched
        
        let mixedPath = JsonNodePath.fromString("/data/123/field", PathType.JSON_POINTER)
        @Assert(mixedPath.contains("123"), false)      // Numbers are not matched
        @Assert(mixedPath.contains("data"), true)      // String segments are matched
        @Assert(mixedPath.contains("field"), true)     // String segments are matched
    }

    @TestCase
    public func testContainsWithNegativeNumbers(): Unit {
        // Test with negative numbers
        let path = JsonNodePath.fromString("/array/-1/value", PathType.JSON_POINTER)
        @Assert(path.contains("-1"), false)        // Negative numbers are not matched
        @Assert(path.contains("array"), true)      // String segments are matched
        @Assert(path.contains("value"), true)      // String segments are matched
    }

    @TestCase
    public func testContainsWithSingleSegment(): Unit {
        // Test with single segment paths
        let singlePath = JsonNodePath.root(PathType.JSON_POINTER).append("foo")
        @Assert(singlePath.contains("foo"), true)   // Single segment is found
        @Assert(singlePath.contains("bar"), false)  // Different segment is not found
    }

    @TestCase
    public func testContainsWithRoot(): Unit {
        // Test with root paths
        let root = JsonNodePath.root(PathType.JSON_POINTER)
        @Assert(root.contains(""), false)  // Root has no segments to match
        
        let path = JsonNodePath.root(PathType.JSON_POINTER).append("foo")
        @Assert(path.contains("foo"), true)  // Single segment is found
    }

    @TestCase
    public func testContainsWithEmptySegments(): Unit {
        // Test with paths containing empty segments
        let path1 = JsonNodePath.root(PathType.JSON_POINTER).append("").append("bar")
        @Assert(path1.contains("bar"), true) // Non-empty segment is found
        
        let path2 = JsonNodePath.root(PathType.JSON_POINTER).append("foo").append("")
        @Assert(path2.contains(""), false)    // Empty segment is found
        @Assert(path2.contains("foo"), true) // Non-empty segment is found
    }

    @TestCase
    public func testContainsWithSpecialCharacters(): Unit {
        // Test with paths containing special characters
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("foo/bar")
            .append("baz~qux")
            .append("test~1escape")
        
        @Assert(path.contains("foo/bar"), true)      // Special characters in segment
        @Assert(path.contains("baz~qux"), true)      // Tilde in segment
        @Assert(path.contains("test~1escape"), true) // Escaped characters
        @Assert(path.contains("foo"), false)         // Partial match is not found
        @Assert(path.contains("bar"), false)         // Partial match is not found
    }

    @TestCase
    public func testContainsWithUnicode(): Unit {
        // Test with unicode characters
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("café")
            .append("résumé")
            .append("über")
        
        @Assert(path.contains("café"), true)   // Unicode segment is found
        @Assert(path.contains("résumé"), true) // Unicode segment is found
        @Assert(path.contains("über"), true)   // Unicode segment is found
        @Assert(path.contains("cafe"), false)  // Different unicode is not found
    }

    @TestCase
    public func testContainsWithAllPathTypes(): Unit {
        // Test contains with all path types
        let pointerPath = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        @Assert(pointerPath.contains("foo"), true)
        @Assert(pointerPath.contains("bar"), true)
        @Assert(pointerPath.contains("baz"), true)
        
        let pathPath = JsonNodePath.fromString("$.foo.bar.baz", PathType.JSON_PATH)
        @Assert(pathPath.contains("foo"), true)
        @Assert(pathPath.contains("bar"), true)
        @Assert(pathPath.contains("baz"), true)
        
        let uriPath = JsonNodePath.fromString("#foo/bar/baz", PathType.URI_REFERENCE)
        for (segment in uriPath.getSegments()) {
            println(segment)
        }
        @Assert(uriPath.contains("foo"), true)
        @Assert(uriPath.contains("bar"), true)
        @Assert(uriPath.contains("baz"), true)
    }

    @TestCase
    public func testContainsWithLongPaths(): Unit {
        // Test with longer paths
        let longPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("level1")
            .append("level2")
            .append("level3")
            .append("level4")
            .append("level5")
        
        @Assert(longPath.contains("level1"), true)  // First level
        @Assert(longPath.contains("level3"), true)  // Middle level
        @Assert(longPath.contains("level5"), true)  // Last level
        @Assert(longPath.contains("level6"), false) // Non-existent level
        @Assert(longPath.contains("level"), false)  // Partial match is not found
    }

    @TestCase
    public func testContainsCaseSensitivity(): Unit {
        // Test case sensitivity
        let path = JsonNodePath.root(PathType.JSON_POINTER)
            .append("Foo")
            .append("BAR")
            .append("baz")
        
        @Assert(path.contains("Foo"), true)   // Exact case match
        @Assert(path.contains("foo"), false)  // Different case
        @Assert(path.contains("BAR"), true)   // Exact case match
        @Assert(path.contains("bar"), false)  // Different case
        @Assert(path.contains("baz"), true)   // Exact case match
        @Assert(path.contains("BAZ"), false)  // Different case
    }

    @TestCase
    public func testContainsEdgeCases(): Unit {
        // Test edge cases
        let path = JsonNodePath.fromString("/foo/bar/baz", PathType.JSON_POINTER)
        
        // Test with empty string
        @Assert(path.contains(""), false)  // Empty string should not match
        
        // Test with very long segment
        let longSegment = String(Array<Rune>(1000) { _ => r'a' })
        let longPath = JsonNodePath.root(PathType.JSON_POINTER).append(longSegment)
        @Assert(longPath.contains(longSegment), true)  // Very long segment is found
        
        // Test with numeric strings that look like numbers
        let numericStringPath = JsonNodePath.root(PathType.JSON_POINTER)
            .append("123abc")
            .append("abc123")
        @Assert(numericStringPath.contains("123abc"), true)  // String with numbers is matched
        @Assert(numericStringPath.contains("abc123"), true)  // String with numbers is matched
    }
}
