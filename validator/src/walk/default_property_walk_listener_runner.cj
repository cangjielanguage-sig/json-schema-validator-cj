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
 * Default implementation of WalkListenerRunner for property listeners.
 * This class extends AbstractWalkListenerRunner and provides a complete implementation
 * for running walk listeners at different stages of the schema walking process.
 * It maintains a list of registered listeners and executes them in sequence.
 */
public class DefaultPropertyWalkListenerRunner <: AbstractWalkListenerRunner {
    private let walkListeners: Iterable<JsonSchemaWalkListener>

    /**
     * Creates a new DefaultPropertyWalkListenerRunner with the specified list of listeners.
     *
     * @param walkListeners the list of walk listeners to register
     */
    public init(walkListeners: List<JsonSchemaWalkListener>) {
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
    // cjlint-ignore -start !G.FUN.01
    public override func runPreWalkListeners(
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
        return runPreWalkListeners(walkListeners, walkEvent)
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
    public override func runPostWalkListeners(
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

        runPostWalkListeners(walkListeners, walkEvent, validationMessages)
    }
    // cjlint-ignore -end !G.FUN.01
}
