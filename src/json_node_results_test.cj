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
import std.collection.ArrayList
import std.collection.HashSet

@Test
public class JsonNodeResultsTest {
    private func makeJsonValue(val: String): JsonString {
        return JsonString(val)
    }

    private func makeResult(pathStr: String, valid: Bool): JsonNodeResult {
        let path = JsonNodePath.fromString(pathStr, PathType.JsonPointer)
        let schemaLoc = SchemaLocation.of("urn:example:schema", pathStr)
        let evalPath = path
        return JsonNodeResult(path, schemaLoc, evalPath, valid)
    }

    @TestCase
    public func testAddAndGet(): Unit {
        let results = JsonNodeResults()
        let res1 = makeResult("/foo/bar", true)
        let res2 = makeResult("/foo/bar", false)
        let res3 = makeResult("/baz", true)
        results.add(res1)
        results.add(res2)
        results.add(res3)
        let list1 = results.get(res1.getInstanceLocation())
        @Assert(list1.size, 2)
        @Assert(list1.get(0), res1)
        @Assert(list1.get(1), res2)
        let list2 = results.get(res3.getInstanceLocation())
        @Assert(list2.size, 1)
        @Assert(list2.get(0), res3)
    }

    @TestCase
    public func testAddAllAndGetAll(): Unit {
        let results1 = JsonNodeResults()
        let res1 = makeResult("/foo/bar", true)
        let res2 = makeResult("/foo/bar", false)
        let res3 = makeResult("/baz", true)
        results1.add(res1)
        results1.add(res2)
        let results2 = JsonNodeResults()
        results2.add(res3)
        results1.addAll(results2)
        let all = HashSet(results1.getAll())
        @Assert(all.size, 3)
        @Assert(all.contains(res1), true)
        @Assert(all.contains(res2), true)
        @Assert(all.contains(res3), true)
    }

    @TestCase
    public func testIsEmpty(): Unit {
        let results = JsonNodeResults()
        let res1 = makeResult("/foo/bar", true)
        results.add(res1)
        @Assert(results.isEmpty(), false)
    }

    @TestCase
    public func testSize(): Unit {
        let results = JsonNodeResults()
        @Assert(results.size(), 0)
        let res1 = makeResult("/foo/bar", true)
        let res2 = makeResult("/baz", true)
        results.add(res1)
        results.add(res2)
        @Assert(results.size(), 2)
    }
}
