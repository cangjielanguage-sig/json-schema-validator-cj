package jsonschemavalidator.result

import std.unittest.*
import std.unittest.testmacro.*
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.PathType
import jsonschemavalidator.SchemaLocation
import stdx.encoding.json.JsonString

@Test
public class JsonNodeResultTest {
    private func makeJsonValue(val: String): JsonString {
        return JsonString(val)
    }

    @TestCase
    public func testConstructionAndGetters(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let keyword = "testKeyword"
        let value = makeJsonValue("testValue")

        let result = JsonNodeResult(instanceLoc, schemaLoc, evalPath, keyword, value)
        @Assert(result.getInstanceLocation(), instanceLoc)
        @Assert(result.getSchemaLocation().toString(), schemaLoc.toString())
        @Assert(result.getEvaluationPath(), evalPath)
        @Assert(result.getKeyword(), keyword)
        @Assert(result.getValue().toJsonString(), value.toJsonString())
    }

    @TestCase
    public func testEqualityAndHashCode(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let keyword = "testKeyword"
        let value = makeJsonValue("testValue")

        let result1 = JsonNodeResult(instanceLoc, schemaLoc, evalPath, keyword, value)
        let result2 = JsonNodeResult(instanceLoc, schemaLoc, evalPath, keyword, value)
        @Assert(result1 == result2, true)
        @Assert(result1.hashCode() == result2.hashCode(), true)

        // Different value
        let result3 = JsonNodeResult(instanceLoc, schemaLoc, evalPath, keyword, makeJsonValue("otherValue"))
        @Assert(result1 == result3, false)
    }

    @TestCase
    public func testToString(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JSON_POINTER)
        let keyword = "testKeyword"
        let value = makeJsonValue("testValue")

        let result = JsonNodeResult(instanceLoc, schemaLoc, evalPath, keyword, value)
        let str = result.toString()
        @Assert(str.contains("instanceLocation"), true)
        @Assert(str.contains("schemaLocation"), true)
        @Assert(str.contains("evaluationPath"), true)
        @Assert(str.contains("testKeyword"), true)
        @Assert(str.contains("testValue"), true)
    }
} 