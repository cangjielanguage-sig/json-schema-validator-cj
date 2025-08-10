package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.encoding.json.JsonValue
import stdx.encoding.json.ToJson
import stdx.serialization.serialization.DataModel

@Test
public class OutputUnitKeyTest {
    @TestCase
    public func testSerialize(): Unit {
        let key = OutputUnitKey(
            JsonNodePath.fromString("/a/b", PathType.JSON_POINTER),
            SchemaLocation.of("id.json", "#/x"),
            JsonNodePath.fromString("/i/j", PathType.JSON_POINTER)
        )
        @Assert(
##"{
  "evaluationPath": "/a/b",
  "schemaLocation": "id.json#/#/x",
  "instanceLocation": "/i/j"
}"##,
key.toString())

        @Assert(##"{}"##, OutputUnitKey(Option.None, Option.None, Option.None).toString())
    }
}
