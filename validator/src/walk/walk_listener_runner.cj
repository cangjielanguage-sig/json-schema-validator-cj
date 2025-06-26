package jsonschemavalidator.walk

import std.collection.Set
import stdx.encoding.json.JsonValue
import jsonschemavalidator.exceptions.ValidationMessage
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.JsonValidator

/**
 * Interface for running walk listeners during schema walking.
 * This interface defines the contract for executing walk listeners at different stages
 * of the schema walking process.
 */
public interface WalkListenerRunner {
    // cjlint-ignore -start !G.FUN.01
    /**
     * Runs all registered listeners before walking a schema.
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
    func runPreWalkListeners(
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator
    ): Bool

    /**
     * Runs all registered listeners after walking a schema.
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
    func runPostWalkListeners(
        executionContext: ExecutionContext,
        keyword: String,
        instanceNode: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        schema: JsonSchema,
        validator: JsonValidator,
        validationMessages: Set<ValidationMessage>
    ): Unit
    // cjlint-ignore -end !G.FUN.01
}
