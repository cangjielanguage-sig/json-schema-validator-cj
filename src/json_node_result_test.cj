package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonString

@Test
public class JsonNodeResultTest {
    private func makeJsonValue(val: String): JsonString {
        return JsonString(val)
    }

    @TestCase
    public func testConstructionAndGetters(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        let result = JsonNodeResult(instanceLoc, schemaLoc, evalPath, true)
        @Assert(result.getInstanceLocation(), instanceLoc)
        @Assert(result.getSchemaLocation().toString(), schemaLoc.toString())
        @Assert(result.getEvaluationPath(), evalPath)
        @Assert(result.isValid(), true)
    }

    @TestCase
    public func testEqualityAndHashCode(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        let result1 = JsonNodeResult(instanceLoc, schemaLoc, evalPath, true)
        let result2 = JsonNodeResult(instanceLoc, schemaLoc, evalPath, true)
        @Assert(result1 == result2, true)
        @Assert(result1.hashCode() == result2.hashCode(), true)

        // Different validity
        let result3 = JsonNodeResult(instanceLoc, schemaLoc, evalPath, false)
        @Assert(result1 == result3, false)
    }

    @TestCase
    public func testToString(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        let result = JsonNodeResult(instanceLoc, schemaLoc, evalPath, true)
        let str = result.toString()
        @Assert(str.contains("instanceLocation"), true)
        @Assert(str.contains("schemaLocation"), true)
        @Assert(str.contains("evaluationPath"), true)
        @Assert(str.contains("valid"), true)
        @Assert(str.contains("true"), true)
    }

    @TestCase
    public func testInvalidResult(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        let result = JsonNodeResult(instanceLoc, schemaLoc, evalPath, false)
        @Assert(result.isValid(), false)
        @Assert(result.getInstanceLocation(), instanceLoc)
        @Assert(result.getSchemaLocation().toString(), schemaLoc.toString())
        @Assert(result.getEvaluationPath(), evalPath)
    }

    @TestCase
    public func testDifferentPaths(): Unit {
        let instanceLoc1 = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let instanceLoc2 = JsonNodePath.fromString("/foo/baz", PathType.JsonPointer)
        let schemaLoc = SchemaLocation.of("urn:example:schema", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        let result1 = JsonNodeResult(instanceLoc1, schemaLoc, evalPath, true)
        let result2 = JsonNodeResult(instanceLoc2, schemaLoc, evalPath, true)
        @Assert(result1 == result2, false)
        @Assert(result1.hashCode() != result2.hashCode(), true)
    }

    @TestCase
    public func testDifferentSchemaLocations(): Unit {
        let instanceLoc = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)
        let schemaLoc1 = SchemaLocation.of("urn:example:schema1", "/foo/bar")
        let schemaLoc2 = SchemaLocation.of("urn:example:schema2", "/foo/bar")
        let evalPath = JsonNodePath.fromString("/foo/bar", PathType.JsonPointer)

        let result1 = JsonNodeResult(instanceLoc, schemaLoc1, evalPath, true)
        let result2 = JsonNodeResult(instanceLoc, schemaLoc2, evalPath, true)
        @Assert(result1 == result2, false)
        @Assert(result1.hashCode() != result2.hashCode(), true)
    }
}
