package jsonschemavalidator

import stdxlocal.encoding.json.ToJson
import std.collection.collectString
import std.collection.map
import std.collection.ArrayList
import std.collection.HashSet
import std.collection.List
import std.collection.Set
import stdxlocal.encoding.json.JsonValue
import stdx.serialization.serialization.Serializable
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelBool
import stdx.serialization.serialization.DataModelString
import stdx.serialization.serialization.DataModelInt
import stdx.serialization.serialization.DataModelNull
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Field

/**
 * Represents the value of a JSON node annotation.
 *
 * @param Value the value of the annotation as a JSON value
 * @param StringValue the value of the annotation as a string
 * @param SetValue the value of the annotation as a set of strings
 */
public enum JsonNodeAnnotationValue <: Hashable & Equatable<JsonNodeAnnotationValue> & Serializable<JsonNodeAnnotationValue>
    & ToString {
    | Value(JsonValue)
    | ValueOfBool(Bool)
    | ValueOfString(String)
    | ValueOfInt(Int64)
    | ValueOfArrayListOfInt(ArrayList<Int64>)
    | ValueOfSet(Set<String>)
    | Null

    public func toString(): String {
        match (this) {
            case Value(value) => value.toString()
            case ValueOfBool(value) => value.toString()
            case ValueOfString(value) => value
            case ValueOfInt(value) => value.toString()
            case ValueOfArrayListOfInt(value) where value.isEmpty() => "[]"
            case ValueOfArrayListOfInt(value) =>
                let sb = StringBuilder()
                sb.append("[")
                for (i in 0..value.size) {
                    if (i > 0) {
                        sb.append(", ")
                    }
                    sb.append(value[i].toString())
                }
                sb.append("]")
                sb.toString()
            case ValueOfSet(value) where value.isEmpty() => "[]"
            case ValueOfSet(value) =>
                let sb = StringBuilder()
                sb.append("[")
                var first = true
                for (v in value) {
                    if (!first) {
                        sb.append(", ")
                    }
                    sb.append("\"")
                    sb.append(v.toString())
                    sb.append("\"")
                    first = false
                }
                sb.append("]")
                sb.toString()
            case Null => "Null"
        }
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(right: JsonNodeAnnotationValue): Bool {
        match ((this, right)) {
            case (Value(v1), Value(v2)) => v1.toJsonString() == v2.toJsonString()
            case (ValueOfBool(v1), ValueOfBool(v2)) => v1 == v2
            case (ValueOfString(v1), ValueOfString(v2)) => v1 == v2
            case (ValueOfInt(v1), ValueOfInt(v2)) => v1 == v2
            case (ValueOfArrayListOfInt(v1), ValueOfArrayListOfInt(v2)) => (v1 as ArrayList<Int64>) == (v2 as ArrayList<Int64>)
            case (ValueOfSet(v1), ValueOfSet(v2)) => (v1 as HashSet<String>) == (v2 as HashSet<String>)
            case (Null, Null) => true
            case (_, _) => false
        }
    }

    /**
     * @throws Exception if SetValue is not a HashSet<String>
     */
    public func hashCode(): Int64 {
        match (this) {
            case Value(value) => value.toJsonString().hashCode()
            case ValueOfBool(value) => value.hashCode()
            case ValueOfString(value) => value.hashCode()
            case ValueOfInt(value) => value.hashCode()
            case ValueOfArrayListOfInt(value) => value.hashCode()
            // cjlint-ignore -start !G.EXP.03 Right operand include side effect.
            case ValueOfSet(value) => (value as HashSet<String>)?.hashCode() ?? throw Exception(
                "SetValue is not a HashSet<String>")
            // cjlint-ignore -end !G.EXP.03 Right operand include side effect.
            case Null => 0
        }
    }

    /**
     * @throws Exception if SetValue is not a HashSet<String>
     */
    public func serialize(): DataModel {
        match (this) {
            case Value(value) => DataModel.fromJson(value)
            case ValueOfBool(value) => DataModelBool(value)
            case ValueOfString(value) => DataModelString(value)
            case ValueOfInt(value) => DataModelInt(value)
            case ValueOfArrayListOfInt(value) => value.serialize()
            case ValueOfSet(value) => (value as HashSet<String>)?.serialize() ?? DataModelNull()
            case Null => DataModelNull()
        }
    }

    /**
     * @throws Exception when deserialization to expected types fails
     */
    public static func deserialize(dataModel: DataModel): JsonNodeAnnotationValue {
        match (dataModel) {
            case boolModel: DataModelBool => ValueOfBool(Bool.deserialize(boolModel))
            case stringModel: DataModelString => ValueOfString(String.deserialize(stringModel))
            case intModel: DataModelInt => ValueOfInt(Int64.deserialize(intModel))
            case nullModel: DataModelNull => Null
            case _ => try {
                Value(dataModel.toJson())
            } catch (_: Exception) {
                try {
                    ValueOfArrayListOfInt(ArrayList<Int64>.deserialize(dataModel))
                } catch (e: Exception) {
                    ValueOfSet(HashSet<String>.deserialize(dataModel))
                }
            }
        }
    }

    // cjlint-ignore -end !G.OPR.01
}

/**
 * Represents an annotation for a JSON node, containing information about its location
 * in both the instance document and the schema.
 */
public class JsonNodeAnnotation <: Hashable & Equatable<JsonNodeAnnotation> {
    private var instanceLocation: JsonNodePath = JsonNodePath.root(PathType.JsonPath)
    private var schemaLocation: SchemaLocation = SchemaLocation(AbsoluteIri.of(""), JsonNodePath.root(PathType.JsonPath))
    private var evaluationPath: JsonNodePath = JsonNodePath.root(PathType.JsonPath)
    private var keyword: String = String.empty
    private var value: JsonNodeAnnotationValue = JsonNodeAnnotationValue.Null

    /**
     * Creates a new JsonNodeAnnotation.
     *
     * @param instanceLocation the location in the instance document
     * @param schemaLocation the location in the schema
     * @param evaluationPath the evaluation path
     * @param keyword the keyword that produced this annotation
     * @param value the value of the annotation
     */
    public init(instanceLocation: JsonNodePath, schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
        keyword: String, value: JsonNodeAnnotationValue) {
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
        instanceLocation
    }

    /**
     * Sets the location in the instance document.
     */
    public func setInstanceLocation(instanceLocation: JsonNodePath): Unit {
        this.instanceLocation = instanceLocation
    }

    /**
     * Returns the location in the schema.
     */
    public func getSchemaLocation(): SchemaLocation {
        schemaLocation
    }

    /**
     * Returns the evaluation path.
     */
    public func getEvaluationPath(): JsonNodePath {
        evaluationPath
    }

    /**
     * Returns the keyword that produced this annotation.
     */
    public func getKeyword(): String {
        keyword
    }

    /**
     * Returns the value of the annotation.
     */
    public func getValue(): JsonNodeAnnotationValue {
        value
    }

    /**
     * Sets the value of the annotation.
     */
    public func setValue(value: JsonNodeAnnotationValue): Unit {
        this.value = value
    }

    /**
     * Equality check.
     */
    public operator func ==(other: JsonNodeAnnotation): Bool {
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" opeartions reduces code readability.
        return this.instanceLocation == other.instanceLocation && this.schemaLocation == other.schemaLocation &&
            this.evaluationPath == other.evaluationPath && this.keyword == other.keyword && this.value == other.value // cjlint-ignore !G.EXP.03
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
        hasher.write(this.value.toString())
        return hasher.finish()
    }

    /**
     * String representation.
     */
    public func toString(): String {
        return """
        JsonNodeAnnotation {
            instanceLocation: ${this.instanceLocation.toString()},
            schemaLocation: ${this
            .schemaLocation
            .toString()},
            evaluationPath: ${this.evaluationPath.toString()},
            keyword: ${this
            .keyword},
            value: ${this.value.toString()}
        }
        """
    }
}

public class JsonNodeAnnotationBuilder {
    private var instanceLocation: JsonNodePath = JsonNodePath.root(PathType.JsonPath)
    private var schemaLocation: SchemaLocation = SchemaLocation(AbsoluteIri.of(""), JsonNodePath.root(PathType.JsonPath))
    private var evaluationPath: JsonNodePath = JsonNodePath.root(PathType.JsonPath)
    private var keyword: String = String.empty
    private var value: JsonNodeAnnotationValue = JsonNodeAnnotationValue.Null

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

    public func setKeyword(keyword: String): JsonNodeAnnotationBuilder {
        this.keyword = keyword
        this
    }

    public func setValue(value: JsonNodeAnnotationValue): JsonNodeAnnotationBuilder {
        this.value = value
        this
    }

    public func build(): JsonNodeAnnotation {
        JsonNodeAnnotation(instanceLocation, schemaLocation, evaluationPath, keyword, value)
    }
}
