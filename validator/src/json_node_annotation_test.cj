package jsonschemavalidator

import std.unittest.*
import std.unittest.testmacro.*
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString

@Test
public class JsonNodeAnnotationTest {
    private func makeJsonValuePlaceholder(val: String): JsonNodeAnnotationValue {
        return JsonNodeAnnotationValue.Value(JsonString(val))
    }

    @TestCase
    public func testConstructionAndGetters(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let keyword = "testKeyword"
        let value = makeJsonValuePlaceholder("testValue")

        let annotation = JsonNodeAnnotation(instanceLoc, schemaLoc, evalPath, keyword, value)
        @Assert(annotation.getInstanceLocation(), instanceLoc)
        @Assert(annotation.getSchemaLocation().toString(), schemaLoc.toString())
        @Assert(annotation.getEvaluationPath(), evalPath)
        @Assert(annotation.getKeyword(), keyword)
        @Assert(annotation.getValue().toString(), value.toString())
    }

    @TestCase
    public func testEqualityAndHashCode(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let keyword = "testKeyword"
        let value = makeJsonValuePlaceholder("testValue")

        let annotation1 = JsonNodeAnnotation(instanceLoc, schemaLoc, evalPath, keyword, value)
        let annotation2 = JsonNodeAnnotation(instanceLoc, schemaLoc, evalPath, keyword, value)
        @Assert(annotation1 == annotation2, true)
        @Assert(annotation1.hashCode() == annotation2.hashCode(), true)

        // Different value
        let annotation3 = JsonNodeAnnotation(instanceLoc, schemaLoc, evalPath, keyword,
            makeJsonValuePlaceholder("otherValue"))
        @Assert(annotation1 == annotation3, false)
    }

    @TestCase
    public func testToString(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let keyword = "testKeyword"
        let value = makeJsonValuePlaceholder("testValue")

        let annotation = JsonNodeAnnotation(instanceLoc, schemaLoc, evalPath, keyword, value)
        let str = annotation.toString()
        @Assert(str.contains("instanceLocation"), true)
        @Assert(str.contains("schemaLocation"), true)
        @Assert(str.contains("evaluationPath"), true)
        @Assert(str.contains("testKeyword"), true)
        @Assert(str.contains("testValue"), true)
    }
}
