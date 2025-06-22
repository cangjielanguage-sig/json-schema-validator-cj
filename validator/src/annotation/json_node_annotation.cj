package jsonschemavalidator.annotation

import std.collection.List
import std.collection.ArrayList
import jsonschemavalidator.JsonNodePath
import jsonschemavalidator.SchemaLocation
import stdx.encoding.json.JsonValue

/**
 * Represents an annotation for a JSON node, containing information about its location
 * in both the instance document and the schema.
 */
public class JsonNodeAnnotation <: Hashable & Equatable<JsonNodeAnnotation> {
    private let instanceLocation: JsonNodePath
    private let schemaLocation: SchemaLocation
    private let evaluationPath: JsonNodePath
    private let keyword: String
    private let value: JsonValue

    /**
     * Creates a new JsonNodeAnnotation.
     *
     * @param instanceLocation the location in the instance document
     * @param schemaLocation the location in the schema
     * @param evaluationPath the evaluation path
     * @param keyword the keyword that produced this annotation
     * @param value the value of the annotation
     */
    public init(instanceLocation: JsonNodePath, schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, keyword: String, value: JsonValue) {
        this.instanceLocation = instanceLocation
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.keyword = keyword
        this.value = value
    }

    /**
     * Returns the location in the instance document.
     */
    public func getInstanceLocation(): JsonNodePath {
        return this.instanceLocation
    }

    /**
     * Returns the location in the schema.
     */
    public func getSchemaLocation(): SchemaLocation {
        return this.schemaLocation
    }

    /**
     * Returns the evaluation path.
     */
    public func getEvaluationPath(): JsonNodePath {
        return this.evaluationPath
    }

    /**
     * Returns the keyword that produced this annotation.
     */
    public func getKeyword(): String {
        return this.keyword
    }

    /**
     * Returns the value of the annotation.
     */
    public func getValue(): JsonValue {
        return this.value
    }

    /**
     * Equality check.
     */
    public operator func ==(other: JsonNodeAnnotation): Bool {
        return this.instanceLocation == other.instanceLocation &&
               this.schemaLocation == other.schemaLocation &&
               this.evaluationPath == other.evaluationPath &&
               this.keyword == other.keyword &&
               this.value.toJsonString() == other.value.toJsonString()
    }

    /**
     * Hash code.
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.instanceLocation.toString())
        hasher.write(this.schemaLocation.toString())
        hasher.write(this.evaluationPath.toString())
        hasher.write(this.keyword.toString())
        hasher.write(this.value.toJsonString().toString())
        return hasher.finish()
    }

    /**
     * String representation.
     */
    public func toString(): String {
        return """
        JsonNodeAnnotation {
            instanceLocation: ${this.instanceLocation.toString()},
            schemaLocation: ${this.schemaLocation.toString()},
            evaluationPath: ${this.evaluationPath.toString()},
            keyword: ${this.keyword},
            value: ${this.value.toString()}
        }
        """
    }
} 