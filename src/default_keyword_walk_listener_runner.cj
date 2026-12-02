package jsonschemavalidator

import std.collection.Set
import std.collection.HashMap
import std.collection.ArrayList
import std.collection.List
import std.collection.filter
import std.collection.map
import std.collection.flatMap
import stdxlocal.encoding.json.JsonValue

/**
 * Default implementation of WalkListenerRunner for keyword listeners.
 * This class extends AbstractWalkListenerRunner and provides a complete implementation
 * for running walk listeners at different stages of the schema walking process.
 * It maintains a map of registered listeners and executes them in sequence.
 */
public class DefaultKeywordWalkListenerRunner <: AbstractWalkListenerRunner {
    private let walkListeners: HashMap<String, List<JsonSchemaWalkListener>>

    /**
     * Creates a new DefaultKeywordWalkListenerRunner with the specified map of listeners.
     *
     * @param walkListeners the map of walk listeners to register, where key is the listener name
     */
    public init(walkListeners: HashMap<String, List<JsonSchemaWalkListener>>) {
        this.walkListeners = walkListeners
    }

    /**
     * Runs all registered listeners before walking a schema.
     * This method creates a WalkEvent and calls the parent implementation
     * to execute all registered listeners.
     *
     * @param executionContext the execution context
     * @param keyword the keyword being processed
     * @param instanceNode the instance node being validated
     * @param rootNode the root node of the instance
     * @param instanceLocation the location of the instance node
     * @param schema the schema being walked
     * @param validator the validator being used
     * @return true if walking should continue, false if it should stop
     */
    public override func runPreWalkListeners( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator
    ): Bool {
        let walkEvent = constructWalkEvent(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )
        let preWalkResult = runPreWalkListeners(walkListeners.get(keyword), walkEvent)
        if (preWalkResult) {
            runPreWalkListeners(walkListeners.get(SchemaValidatorsConfig.ALL_KEYWORD), walkEvent)
        }
        return preWalkResult
    }

    /**
     * Runs all registered listeners after walking a schema.
     * This method creates a WalkEvent and calls the parent implementation
     * to execute all registered listeners with the validation messages.
     *
     * @param executionContext the execution context
     * @param keyword the keyword being processed
     * @param instanceNode the instance node being validated
     * @param rootNode the root node of the instance
     * @param instanceLocation the location of the instance node
     * @param schema the schema being walked
     * @param validator the validator being used
     * @param validationMessages the validation messages from the walk
     */
    public override func runPostWalkListeners( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator,
        validationMessages: Set<ValidationMessage>
    ): Unit {
        let walkEvent = constructWalkEvent(
            executionContext,
            keyword,
            instanceNode,
            rootNode,
            instanceLocation,
            schema,
            validator
        )

        runPostWalkListeners(walkListeners.get(keyword), walkEvent, validationMessages)
        runPostWalkListeners(walkListeners.get(SchemaValidatorsConfig.ALL_KEYWORD), walkEvent, validationMessages)
    }
}
