package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.unittest.mock.mock
import std.collection.HashSet
import std.collection.Set
import std.collection.ArrayList
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import jsonschemavalidator.walk.WalkFlow

@Test
public class DefaultItemWalkListenerRunnerTest {
    private var testListener1: TestWalkListener = TestWalkListener()
    private let testListener2: TestWalkListener = TestWalkListener()

    @TestCase
    public func testRunPreWalkListenersWithNoListeners(): Unit {
        let emptyRunner = DefaultItemWalkListenerRunner(ArrayList<JsonSchemaWalkListener>())
        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        let shouldContinue = emptyRunner.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(shouldContinue, true)
    }

    @TestCase
    public func testRunPreWalkListenersWithListeners(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        listeners.add(testListener2)
        testListener1.reset()
        testListener2.reset()

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        let shouldContinue = runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(shouldContinue, true)
        @Assert(testListener1.walkStartCalled, true)
        @Assert(testListener2.walkStartCalled, true)
    }

    @TestCase
    public func testRunPreWalkListenersWithTerminate(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        listeners.add(testListener2)
        testListener1.reset()
        testListener2.reset()
        testListener1.flowToReturn = WalkFlow.TERMINATE

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        let shouldContinue = runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(shouldContinue, false)
        @Assert(testListener1.walkStartCalled, true)
        @Assert(testListener2.walkStartCalled, false) // Should not be called due to TERMINATE
    }

    @TestCase
    public func testRunPreWalkListenersWithSkip(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        listeners.add(testListener2)
        testListener1.reset()
        testListener2.reset()
        testListener1.flowToReturn = WalkFlow.SKIP

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        let shouldContinue = runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(shouldContinue, false)
        @Assert(testListener1.walkStartCalled, true)
        @Assert(testListener2.walkStartCalled, true)
    }

    @TestCase
    public func testRunPostWalkListenersWithNoListeners(): Unit {
        let emptyRunner = DefaultItemWalkListenerRunner(ArrayList<JsonSchemaWalkListener>())

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()
        let validationMessages = HashSet<ValidationMessage>()

        // Should not throw any exception
        emptyRunner.runPostWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator,
            validationMessages
        )

        // Test passes if no exception is thrown
        @Assert(true, true)
    }

    @TestCase
    public func testRunPostWalkListenersWithListeners(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        listeners.add(testListener2)
        testListener1.reset()
        testListener2.reset()

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()
        let validationMessages = HashSet<ValidationMessage>()

        runnerWithListeners.runPostWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator,
            validationMessages
        )

        @Assert(testListener1.walkEndCalled, true)
        @Assert(testListener2.walkEndCalled, true)
    }

    @TestCase
    public func testWalkEventConstruction(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        testListener1.reset()

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        // Verify that the walk event was constructed correctly
        @Assert(testListener1.lastWalkEvent.isSome(), true)
        if (let Some(walkEvent) <- testListener1.lastWalkEvent) {
            @Assert(walkEvent.getKeyword(), keyword)
            @Assert(walkEvent.getInstanceNode().toJsonString(), instanceNode.toJsonString())
            @Assert(walkEvent.getRootNode().toJsonString(), rootNode.toJsonString())
            @Assert(walkEvent.getInstanceLocation(), instanceLocation)
        }
    }

    @TestCase
    public func testMultipleListenerExecution(): Unit {
        let listener1 = TestWalkListener()
        let listener2 = TestWalkListener()
        let listener3 = TestWalkListener()

        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(listener1)
        listeners.add(listener2)
        listeners.add(listener3)

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        let shouldContinue = runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(shouldContinue, true)
        @Assert(listener1.walkStartCalled, true)
        @Assert(listener2.walkStartCalled, true)
        @Assert(listener3.walkStartCalled, true)
    }

    @TestCase
    public func testValidationMessagesPassedToListeners(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        testListener1.reset()

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()
        let validationMessages = HashSet<ValidationMessage>()

        runnerWithListeners.runPostWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator,
            validationMessages
        )

        @Assert(testListener1.walkEndCalled, true)
        @Assert(testListener1.lastValidationMessages.isSome(), true)
        if (let Some(messages) <- testListener1.lastValidationMessages) {
            @Assert(messages.size, validationMessages.size)
        }
    }

    @TestCase
    public func testDifferentKeywords(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        testListener1.reset()
        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        // Test with different keywords
        let keyword1 = "items"
        let keyword2 = "additionalItems"

        runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword1,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(testListener1.lastWalkEvent.isSome(), true)
        if (let Some(walkEvent1) <- testListener1.lastWalkEvent) {
            @Assert(walkEvent1.getKeyword(), keyword1)
        }

        // Reset for second test
        testListener1 = TestWalkListener()
        listeners.clear()
        listeners.add(testListener1)
        testListener1.reset()

        runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword2,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(testListener1.lastWalkEvent.isSome(), true)
        if (let Some(walkEvent2) <- testListener1.lastWalkEvent) {
            @Assert(walkEvent2.getKeyword(), keyword2)
        }
    }

    @TestCase
    public func testFlowControlLogic(): Unit {
        let listeners = ArrayList<JsonSchemaWalkListener>()
        listeners.add(testListener1)
        listeners.add(testListener2)
        testListener1.reset()
        testListener2.reset()

        let runnerWithListeners = DefaultItemWalkListenerRunner(listeners)

        let executionContext = ExecutionContext()
        let keyword = "test-keyword"
        let instanceNode = JsonObject()
        let rootNode = JsonObject()
        let instanceLocation = JsonNodePath.root(PathType.JsonPointer)
        let schema = mock<JsonSchema>()
        let validator = mock<JsonValidator>()

        // Test CONTINUE flow
        testListener1.flowToReturn = WalkFlow.CONTINUE
        testListener2.flowToReturn = WalkFlow.CONTINUE

        let shouldContinue = runnerWithListeners.runPreWalkListeners(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        @Assert(shouldContinue, true)
        @Assert(testListener1.walkStartCalled, true)
        @Assert(testListener2.walkStartCalled, true)
    }
}

/**
 * Test implementation of JsonSchemaWalkListener for testing purposes.
 */
class TestWalkListener <: JsonSchemaWalkListener {
    public var walkStartCalled: Bool = false
    public var walkEndCalled: Bool = false
    public var flowToReturn: WalkFlow = WalkFlow.CONTINUE
    public var lastWalkEvent: ?WalkEvent = None
    public var lastValidationMessages: ?Set<ValidationMessage> = Option.None

    // cjlint-ignore -start !G.FUN.02
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        walkStartCalled = true
        lastWalkEvent = Some(walkEvent)
        return flowToReturn
    }

    // cjlint-ignore -start !G.ITF.04
    public func onWalkEnd(walkEvent: WalkEvent, validationMessages: Set<ValidationMessage>): Unit {
        walkEndCalled = true
        lastWalkEvent = walkEvent
        lastValidationMessages = validationMessages
    }
    // cjlint-ignore -end !G.ITF.04

    public func reset(): Unit {
        walkStartCalled = false
        walkEndCalled = false
        flowToReturn = WalkFlow.CONTINUE
        lastWalkEvent = Option.None
        lastValidationMessages = Option.None
    }
    // cjlint-ignore -end !G.FUN.02
}
