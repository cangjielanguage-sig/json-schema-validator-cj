package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.mock.mock
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject

@Test
public class WalkEventTest {
    private var executionContext: ExecutionContext = ExecutionContext()
    private var instanceNode: JsonValue = JsonObject()
    private var rootNode: JsonValue = JsonObject()
    private var instanceLocation: JsonNodePath = JsonNodePath.root(PathType.JSON_POINTER)
    private var schema: JsonSchema = mock<JsonSchema>()

    @TestCase
    public func testConstructor(): Unit {
        let keyword = "test-keyword"
        let validator = mock<JsonValidator>()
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
        if (let Some(we) <- walkEvent.getInstanceNode()) {
            @Assert(we.toJsonString(), instanceNode.toJsonString())
        } else {
            @Fail("Instance node is None")
        }
        @Assert(walkEvent.getRootNode().getOrThrow().toJsonString(), rootNode.toJsonString())
        @Assert(walkEvent.getInstanceLocation(), instanceLocation)
    }

    @TestCase
    public func testMultipleInstances(): Unit {
        let keyword1 = "test-keyword-1"
        let keyword2 = "test-keyword-2"
        let validator = mock<JsonValidator>()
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
        if (let Some(we1) <- walkEvent1.getInstanceNode() && let Some(we2) <- walkEvent2.getInstanceNode()) {
            @Assert(we1.toJsonString(), we2.toJsonString())
        } else {
            @Fail("Instance nodes are None")
        }
    }
}
