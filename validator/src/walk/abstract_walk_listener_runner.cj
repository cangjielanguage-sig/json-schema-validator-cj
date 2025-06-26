package jsonschemavalidator.walk

import std.collection.Set
import std.collection.List
import stdx.encoding.json.JsonValue
import jsonschemavalidator.exceptions.ValidationMessage
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.JsonValidator

/**
 * Abstract implementation of WalkListenerRunner that provides common functionality
 * for managing walk listeners and executing them during schema walking.
 *
 * This class serves as a base implementation that concrete walk listener runners
 * can extend to provide specific walking behavior while inheriting common
 * listener management functionality.
 */
public abstract class AbstractWalkListenerRunner <: WalkListenerRunner {
    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.01

    /**
     * Runs all registered listeners before walking a schema.
     * This method iterates through all registered listeners and calls their
     * onWalkStart method. Returns true if walking should continue,
     * false if it should stop.
     *
     * @param walkListeners the list of walk listeners to execute
     * @param walkEvent the walk event containing all walking context information
     * @return true if walking should continue, false if it should stop
     */
    public func runPreWalkListeners(walkListeners: Iterable<JsonSchemaWalkListener>, walkEvent: WalkEvent): Bool {
        return runPreWalkListeners(walkListeners.iterator(), walkEvent)
    }

    /**
     * Runs all registered listeners before walking a schema.
     * This method iterates through all registered listeners and calls their
     * onWalkStart method. Returns true if walking should continue,
     * false if it should stop.
     *
     * @param walkListeners the list of walk listeners to execute
     * @param walkEvent the walk event containing all walking context information
     * @return true if walking should continue, false if it should stop
     */
    public func runPreWalkListeners(walkListeners: Iterator<JsonSchemaWalkListener>, walkEvent: WalkEvent): Bool {
        var continueToWalkMethod = true
        for (listener in walkListeners) {
            let flow = listener.onWalkStart(walkEvent)
            match (flow) {
                case WalkFlow.SKIP => continueToWalkMethod = false
                case WalkFlow.TERMINATE =>
                    continueToWalkMethod = false
                    break
                case _ => continue
            }
        }
        return continueToWalkMethod
    }

    /**
     * Runs all registered listeners after walking a schema.
     * This method iterates through all registered listeners and calls their
     * onWalkEnd method with the validation messages collected during the walk.
     *
     * @param walkListeners the list of walk listeners to execute
     * @param walkEvent the walk event containing all walking context information
     * @param validationMessages the validation messages from the walk
     */
    public func runPostWalkListeners(
        walkListeners: Iterable<JsonSchemaWalkListener>,
        walkEvent: WalkEvent,
        validationMessages: Set<ValidationMessage>
    ): Unit {
        runPostWalkListeners(walkListeners.iterator(), walkEvent, validationMessages)
    }

    /**
     * Runs all registered listeners after walking a schema.
     * This method iterates through all registered listeners and calls their
     * onWalkEnd method with the validation messages collected during the walk.
     *
     * @param walkListeners the list of walk listeners to execute
     * @param walkEvent the walk event containing all walking context information
     * @param validationMessages the validation messages from the walk
     */
    public func runPostWalkListeners(
        walkListeners: Iterator<JsonSchemaWalkListener>,
        walkEvent: WalkEvent,
        validationMessages: Set<ValidationMessage>
    ): Unit {
        for (listener in walkListeners) {
            listener.onWalkEnd(walkEvent, validationMessages)
        }
    }

    /**
     * Constructs a WalkEvent from the given parameters.
     * This method provides a convenient way to create WalkEvent instances
     * with the current walking context.
     *
     * @param executionContext the execution context
     * @param keyword the keyword being processed
     * @param instanceNode the instance node being validated
     * @param rootNode the root node of the instance
     * @param instanceLocation the location of the instance node
     * @param schema the schema being walked
     * @param validator the validator being used
     * @return a new WalkEvent instance
     */
    protected func constructWalkEvent(
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator
    ): WalkEvent {
        return WalkEvent(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )
    }
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.ITF.04
}
