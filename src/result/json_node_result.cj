package jsonschemavalidator.result

import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.SchemaLocation
import stdx.encoding.json.JsonValue

/**
 * Represents a result for a JSON node, containing information about its location
 * in both the instance document and the schema, the evaluation path, the keyword, and the value.
 */
public class JsonNodeResult <: Hashable & Equatable<JsonNodeResult> {
    private let instanceLocation: JsonNodePath
    private let schemaLocation: SchemaLocation
    private let evaluationPath: JsonNodePath
    private let keyword: String
    private let value: JsonValue

    /**
     * Creates a new JsonNodeResult.
     *
     * @param instanceLocation the location in the instance document
     * @param schemaLocation the location in the schema
     * @param evaluationPath the evaluation path
     * @param keyword the keyword that produced this result
     * @param value the value of the result
     */
    public init(instanceLocation: JsonNodePath, schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, keyword: String, value: JsonValue) {
        this.instanceLocation = instanceLocation
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.keyword = keyword
        this.value = value
    }

    public func getInstanceLocation(): JsonNodePath {
        return this.instanceLocation
    }

    public func getSchemaLocation(): SchemaLocation {
        return this.schemaLocation
    }

    public func getEvaluationPath(): JsonNodePath {
        return this.evaluationPath
    }

    public func getKeyword(): String {
        return this.keyword
    }

    public func getValue(): JsonValue {
        return this.value
    }

    public operator func ==(other: JsonNodeResult): Bool {
        return this.instanceLocation == other.instanceLocation &&
               this.schemaLocation == other.schemaLocation &&
               this.evaluationPath == other.evaluationPath &&
               this.keyword == other.keyword &&
               this.value.toJsonString() == other.value.toJsonString()
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.instanceLocation.toString())
        hasher.write(this.schemaLocation.toString())
        hasher.write(this.evaluationPath.toString())
        hasher.write(this.keyword.toString())
        hasher.write(this.value.toJsonString().toString())
        return hasher.finish()
    }

    public func toString(): String {
        return """
        JsonNodeResult {
            instanceLocation: ${this.instanceLocation.toString()},
            schemaLocation: ${this.schemaLocation.toString()},
            evaluationPath: ${this.evaluationPath.toString()},
            keyword: ${this.keyword},
            value: ${this.value.toString()}
        }
        """
    }
}