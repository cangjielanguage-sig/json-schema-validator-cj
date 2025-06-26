package jsonschemavalidator.walk

import std.collection.Set
import stdx.encoding.json.JsonValue
import jsonschemavalidator.exceptions.ValidationMessage
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.JsonValidator

/**
 * Interface for listeners that can be notified during JSON schema walking.
 * This interface provides hooks into the schema walking process to perform
 * custom operations like logging, instrumentation, or data collection.
 *
 * Walk listeners are notified at different stages of the walking process:
 * - Before walking starts (onWalkStart)
 * - After walking completes (onWalkEnd)
 */
public interface JsonSchemaWalkListener {
    /**
     * Called when walking starts for a schema.
     * This method is called before the actual walking process begins.
     * Returning TERMINATE will stop the walking process.
     * Returning SKIP will skip the current node but continue walking.
     * Returning CONTINUE will continue walking normally.
     *
     * @param walkEvent the walk event containing all walking context information
     * @return WalkFlow indicating how to proceed with walking
     */
    func onWalkStart(walkEvent: WalkEvent): WalkFlow

    /**
     * Called when walking ends for a schema.
     * This method is called after the walking process completes.
     *
     * @param walkEvent the walk event containing all walking context information
     * @param validationMessages the validation messages from the walk
     */
    func onWalkEnd(walkEvent: WalkEvent, validationMessages: Set<ValidationMessage>): Unit
}
