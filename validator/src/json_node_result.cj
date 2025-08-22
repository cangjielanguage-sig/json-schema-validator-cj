package jsonschemavalidator

import stdx.encoding.json.JsonValue

/**
 * Represents a validation result for a JSON node during JSON Schema validation.
 * This class contains information about the location of the node in both the instance document
 * and the schema, the evaluation path taken during validation, and whether the validation
 * was successful or not.
 *
 * JsonNodeResult instances are used to track validation outcomes and can be collected
 * to provide detailed feedback about validation failures or successes.
 */
public class JsonNodeResult <: Hashable & Equatable<JsonNodeResult> {
    private let instanceLocation: JsonNodePath
    private let schemaLocation: SchemaLocation
    private let evaluationPath: JsonNodePath
    private let valid: Bool

    /**
     * Creates a new JsonNodeResult with the specified validation information.
     *
     * @param instanceLocation the location of the node in the instance document being validated
     * @param schemaLocation the location of the schema rule that was applied
     * @param evaluationPath the path taken during schema evaluation
     * @param valid whether the validation was successful (true) or failed (false)
     */
    public init(instanceLocation: JsonNodePath, schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
        valid: Bool) {
        this.instanceLocation = instanceLocation
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.valid = valid
    }

    /**
     * Gets the location of the node in the instance document that was validated.
     *
     * @return the JsonNodePath representing the location in the instance document
     */
    public func getInstanceLocation(): JsonNodePath {
        return this.instanceLocation
    }

    /**
     * Gets the location of the schema rule that was applied during validation.
     *
     * @return the SchemaLocation representing the location in the schema
     */
    public func getSchemaLocation(): SchemaLocation {
        return this.schemaLocation
    }

    /**
     * Gets the evaluation path taken during schema validation.
     * This path represents the sequence of schema keywords and properties that were evaluated.
     *
     * @return the JsonNodePath representing the evaluation path
     */
    public func getEvaluationPath(): JsonNodePath {
        return this.evaluationPath
    }

    /**
     * Checks whether the validation was successful.
     *
     * @return true if the validation passed, false if it failed
     */
    public func isValid(): Bool {
        return this.valid
    }

    /**
     * Compares this JsonNodeResult with another for equality.
     * Two JsonNodeResult instances are considered equal if they have the same
     * instance location, schema location, evaluation path, and validation status.
     *
     * @param other the JsonNodeResult to compare with
     * @return true if the results are equal, false otherwise
     */
    public operator func ==(other: JsonNodeResult): Bool {
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" opeartions reduces code readability.
        return this.instanceLocation == other.instanceLocation && this.schemaLocation == other.schemaLocation &&
            this.evaluationPath == other.evaluationPath && this.valid == other.valid // cjlint-ignore !G.EXP.03
    }

    /**
     * Generates a hash code for this JsonNodeResult.
     * The hash code is based on the instance location, schema location, evaluation path, and validation status.
     *
     * @return the hash code for this JsonNodeResult
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.instanceLocation.toString())
        hasher.write(this.schemaLocation.toString())
        hasher.write(this.evaluationPath.toString())
        hasher.write(this.valid)
        return hasher.finish()
    }

    /**
     * Returns a string representation of this JsonNodeResult.
     * The string includes all the key information: instance location, schema location,
     * evaluation path, and validation status.
     *
     * @return a human-readable string representation of this JsonNodeResult
     */
    public func toString(): String {
        return """
        JsonNodeResult {
            instanceLocation: ${this.instanceLocation.toString()},
            schemaLocation: ${this
            .schemaLocation
            .toString()},
            evaluationPath: ${this.evaluationPath.toString()},
            valid: ${this.valid}
        }
        """
    }
}
