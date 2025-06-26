package jsonschemavalidator.walk

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.mock.mock
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.JsonValidator
import jsonschemavalidator.PathType

@Test
public class WalkEventTest {
    private var executionContext: ExecutionContext = ExecutionContext()
    private var instanceNode: JsonValue = JsonObject()
    private var rootNode: JsonValue = JsonObject()
    private var instanceLocation: JsonNodePath = JsonNodePath.root(PathType.JSON_POINTER)
    private var schema: JsonSchema = mock<JsonSchema>()
    private var validator: JsonValidator = mock<JsonValidator>()

    @TestCase
    public func testConstructor(): Unit {
        let keyword = "test-keyword"

        let walkEvent = WalkEvent(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(walkEvent.getKeyword(), keyword)
        @Assert(walkEvent.getInstanceNode().toJsonString(), instanceNode.toJsonString())
        @Assert(walkEvent.getRootNode().toJsonString(), rootNode.toJsonString())
        @Assert(walkEvent.getInstanceLocation(), instanceLocation)
    }

    @TestCase
    public func testMultipleInstances(): Unit {
        let keyword1 = "test-keyword-1"
        let keyword2 = "test-keyword-2"

        let walkEvent1 = WalkEvent(
            executionContext,
            keyword1,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        let walkEvent2 = WalkEvent(
            executionContext,
            keyword2,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(walkEvent1.getKeyword(), keyword1)
        @Assert(walkEvent2.getKeyword(), keyword2)
        @Assert(walkEvent1.getInstanceNode().toJsonString(), walkEvent2.getInstanceNode().toJsonString())
    }
}
