package jsonschemavalidator

import std.unittest.*
import std.unittest.testmacro.*
import stdx.encoding.json.JsonString
import std.collection.ArrayList
import std.collection.HashSet

@Test
public class JsonNodeAnnotationsTest {
    private func makeJsonValue(val: String): JsonString {
        return JsonString(val)
    }

    private func makeAnnotation(pathStr: String, keyword: String, valueStr: String): JsonNodeAnnotation {
        let path = JsonNodePath.fromString(pathStr, PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", pathStr)
        let evalPath = path
        let value = makeJsonValue(valueStr)
        return JsonNodeAnnotation(path, schemaLoc, evalPath, keyword, value)
    }

    @TestCase
    public func testAddAndGetAnnotations(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        let ann2 = makeAnnotation("/foo/bar", "kw2", "val2")
        let ann3 = makeAnnotation("/baz", "kw1", "val3")
        annotations.add(ann1)
        annotations.add(ann2)
        annotations.add(ann3)
        let list1 = annotations.getAnnotations(ann1.getInstanceLocation().getOrThrow())
        @Assert(list1.size, 2)
        @Assert(list1.get(0), ann1)
        @Assert(list1.get(1), ann2)
        let list2 = annotations.getAnnotations(ann3.getInstanceLocation().getOrThrow())
        @Assert(list2.size, 1)
        @Assert(list2.get(0), ann3)
    }

    @TestCase
    public func testAddAllAndGetAllAnnotations(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        let ann2 = makeAnnotation("/foo/bar", "kw2", "val2")
        let ann3 = makeAnnotation("/baz", "kw1", "val3")
        annotations.addAll(ArrayList.of([ann1, ann2, ann3]))
        let all = HashSet(annotations.getAllAnnotations())
        @Assert(all.size, 3)
        @Assert(all.contains(ann1), true)
        @Assert(all.contains(ann2), true)
        @Assert(all.contains(ann3), true)
    }

    @TestCase
    public func testGetAnnotationsByKeyword(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        let ann2 = makeAnnotation("/foo/bar", "kw2", "val2")
        annotations.add(ann1)
        annotations.add(ann2)
        let byKw1 = annotations.getAnnotations(ann1.getInstanceLocation().getOrThrow(), "kw1")
        @Assert(byKw1.size, 1)
        @Assert(byKw1.get(0).getOrThrow().toString(), ann1.toString())
        let byKw2 = annotations.getAnnotations(ann1.getInstanceLocation().getOrThrow(), "kw2")
        @Assert(byKw2.size, 1)
        @Assert(byKw2.get(0).getOrThrow().toString(), ann2.toString())
        let byKwNone = annotations.getAnnotations(ann1.getInstanceLocation().getOrThrow(), "none")
        @Assert(byKwNone.isEmpty(), true)
    }

    @TestCase
    public func testHasAnnotations(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        annotations.add(ann1)
        @Assert(annotations.hasAnnotations(ann1.getInstanceLocation().getOrThrow()), true)
        @Assert(annotations.hasAnnotations(ann1.getInstanceLocation().getOrThrow(), "kw1"), true)
        @Assert(annotations.hasAnnotations(ann1.getInstanceLocation().getOrThrow(), "kw2"), false)
        @Assert(annotations.hasAnnotations(JsonNodePath.fromString("/none", PathType.JSON_POINTER)), false)
    }

    @TestCase
    public func testRemoveAnnotationsByPath(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        let ann2 = makeAnnotation("/foo/bar", "kw2", "val2")
        annotations.add(ann1)
        annotations.add(ann2)
        annotations.removeAnnotations(ann1.getInstanceLocation().getOrThrow())
        @Assert(annotations.getAnnotations(ann1.getInstanceLocation().getOrThrow()).isEmpty(), true)
    }

    @TestCase
    public func testRemoveAnnotationsByPathAndKeyword(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        let ann2 = makeAnnotation("/foo/bar", "kw2", "val2")
        annotations.add(ann1)
        annotations.add(ann2)
        annotations.removeAnnotations(ann1.getInstanceLocation().getOrThrow(), "kw1")
        let remaining = annotations.getAnnotations(ann1.getInstanceLocation().getOrThrow())
        @Assert(remaining.size, 1)
        @Assert(remaining.get(0).getOrThrow().toString(), ann2.toString())
    }

    @TestCase
    public func testClearAndIsEmpty(): Unit {
        let annotations = JsonNodeAnnotations()
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        annotations.add(ann1)
        @Assert(annotations.isEmpty(), false)
        annotations.clear()
        @Assert(annotations.isEmpty(), true)
    }

    @TestCase
    public func testSize(): Unit {
        let annotations = JsonNodeAnnotations()
        @Assert(annotations.size(), 0)
        let ann1 = makeAnnotation("/foo/bar", "kw1", "val1")
        let ann2 = makeAnnotation("/baz", "kw2", "val2")
        annotations.add(ann1)
        annotations.add(ann2)
        @Assert(annotations.size(), 2)
    }
} 