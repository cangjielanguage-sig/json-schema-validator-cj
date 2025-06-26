package jsonschemavalidator

import std.collection.List
import std.collection.ArrayList
import stdx.encoding.json.JsonValue

/**
 * Represents an annotation for a JSON node, containing information about its location
 * in both the instance document and the schema.
 */
public class JsonNodeAnnotation <: Hashable & Equatable<JsonNodeAnnotation> {
    private let instanceLocation: ?JsonNodePath
    private let schemaLocation: ?SchemaLocation
    private let evaluationPath: ?JsonNodePath
    private let keyword: ?String
    private let value: ?JsonValue

    /**
     * Creates a new JsonNodeAnnotation.
     *
     * @param instanceLocation the location in the instance document
     * @param schemaLocation the location in the schema
     * @param evaluationPath the evaluation path
     * @param keyword the keyword that produced this annotation
     * @param value the value of the annotation
     */
    public init(instanceLocation: ?JsonNodePath, schemaLocation: ?SchemaLocation, evaluationPath: ?JsonNodePath,
        keyword: ?String, value: ?JsonValue) {
        this.instanceLocation = instanceLocation
        this.schemaLocation = schemaLocation
        this.evaluationPath = evaluationPath
        this.keyword = keyword
        this.value = value
    }

    /**
     * Returns the location in the instance document.
     */
    public func getInstanceLocation(): ?JsonNodePath {
        instanceLocation
    }

    /**
     * Returns the location in the schema.
     */
    public func getSchemaLocation(): ?SchemaLocation {
        schemaLocation
    }

    /**
     * Returns the evaluation path.
     */
    public func getEvaluationPath(): ?JsonNodePath {
        evaluationPath
    }

    /**
     * Returns the keyword that produced this annotation.
     */
    public func getKeyword(): ?String {
        keyword
    }

    /**
     * Returns the value of the annotation.
     */
    public func getValue(): ?JsonValue {
        value
    }

    /**
     * Equality check.
     */
    public operator func ==(other: JsonNodeAnnotation): Bool {
        if (!value.equals(other.value)) {
            return false
        }
        return this.instanceLocation == other.instanceLocation &&
            this.schemaLocation == other.schemaLocation &&
            this.evaluationPath == other.evaluationPath &&
            this.keyword == other.keyword
        }

    /**
     * Hash code.
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.instanceLocation?.toString() ?? "")
        hasher.write(this.schemaLocation.toString())
        hasher.write(this.evaluationPath?.toString() ?? "")
        hasher.write(this.keyword.toString())
        hasher.write(this.value.toString())
        return hasher.finish()
    }

    /**
     * String representation.
     */
    public func toString(): String {
        return """
        JsonNodeAnnotation {
            instanceLocation: ${this.instanceLocation?.toString()},
            schemaLocation: ${this
            .schemaLocation
            .toString()},
            evaluationPath: ${this.evaluationPath?.toString()},
            keyword: ${this
            .keyword},
            value: ${value.toString()}
        }
        """
    }
}

public class JsonNodeAnnotationBuilder {
    private var instanceLocation: ?JsonNodePath = Option.None
    private var schemaLocation: ?SchemaLocation = Option.None
    private var evaluationPath: ?JsonNodePath = Option.None
    private var keyword: ?String = Option.None
    private var value: ?JsonValue = Option.None

    public func setKeyword(keyword: Keyword): JsonNodeAnnotationBuilder {
        this.keyword = keyword.getValue()
        this
    }
    public func setKeyword(keyword: String): JsonNodeAnnotationBuilder {
        this.keyword = keyword
        this
    }

    public func setInstanceLocation(instanceLocation: JsonNodePath): JsonNodeAnnotationBuilder {
        this.instanceLocation = instanceLocation
        this
    }

    public func setSchemaLocation(schemaLocation: SchemaLocation): JsonNodeAnnotationBuilder {
        this.schemaLocation = schemaLocation
        this
    }

    public func setEvaluationPath(evaluationPath: JsonNodePath): JsonNodeAnnotationBuilder {
        this.evaluationPath = evaluationPath
        this
    }

    public func setValue(value: JsonValue): JsonNodeAnnotationBuilder {
        this.value = value
        this
    }

    public func build(): JsonNodeAnnotation {
        return JsonNodeAnnotation(
            instanceLocation,
            schemaLocation,
            evaluationPath,
            keyword,
            value
        )
    }
}
