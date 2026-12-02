package jsonschemavalidator

import std.collection.Set
import std.collection.List
import stdxlocal.encoding.json.JsonValue
import jsonschemavalidator.walk.WalkFlow

/**
 * Abstract implementation of WalkListenerRunner that provides common functionality
 * for managing walk listeners and executing them during schema walking.
 *
 * This class serves as a base implementation that concrete walk listener runners
 * can extend to provide specific walking behavior while inheriting common
 * listener management functionality.
 */
public abstract class AbstractWalkListenerRunner <: WalkListenerRunner {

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
    protected func runPreWalkListeners(walkListeners: ?List<JsonSchemaWalkListener>, walkEvent: WalkEvent): Bool {
        var continueToWalkMethod = true
        match (walkListeners) {
            case Option.Some(listeners) where !listeners.isEmpty() => for (listener in listeners) {
                match (listener.onWalkStart(walkEvent)) {
                    case WalkFlow.SKIP => continueToWalkMethod = false
                    case WalkFlow.TERMINATE =>
                        continueToWalkMethod = false
                        break
                    case _ => ()
                }
            }

            case _ => ()
        }
        continueToWalkMethod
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
    protected func runPostWalkListeners(
        walkListeners: ?List<JsonSchemaWalkListener>,
        walkEvent: WalkEvent,
        validationMessages: Set<ValidationMessage>
    ): Unit {
        match (walkListeners) {
            case Option.Some(listeners) where !listeners.isEmpty() => for (listener in listeners) {
                listener.onWalkEnd(walkEvent, validationMessages)
            }
            case _ => ()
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
    protected func constructWalkEvent( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator
    ): WalkEvent {
        WalkEvent(executionContext, keyword, instanceNode, rootNode, instanceLocation, schema, validator)
    }
}
