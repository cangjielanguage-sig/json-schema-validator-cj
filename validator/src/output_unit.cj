package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import stdx.encoding.json.ToJson
import stdx.serialization.serialization.Serializable
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Field
import stdx.serialization.serialization.field

/**
 * Output Unit for hierarchical validation results.
 */
public class OutputUnit <: ToString & Hashable & Equatable<OutputUnit> & Serializable<OutputUnit> {
    private var valid: Bool = false
    private var instanceLocation: ?String = None
    private var evaluationPath: ?String = None
    private var schemaLocation: ?String = None
    private var errors: ?HashMap<String, AssertionErrorValue> = None
    private var annotations: ?HashMap<String, JsonNodeAnnotationValue> = None
    private var droppedAnnotations: ?HashMap<String, JsonNodeAnnotationValue> = None
    private var details: ?ArrayList<OutputUnit> = None

    public func isValid(): Bool {
        valid
    }

    public func setValid(valid: Bool): Unit {
        this.valid = valid
    }

    public func getInstanceLocation(): ?String {
        instanceLocation
    }

    public func setInstanceLocation(instanceLocation: ?String): Unit {
        this.instanceLocation = instanceLocation
    }

    public func getEvaluationPath(): ?String {
        evaluationPath
    }

    public func setEvaluationPath(evaluationPath: String): Unit {
        this.evaluationPath = evaluationPath
    }

    public func getSchemaLocation(): ?String {
        schemaLocation
    }

    public func setSchemaLocation(schemaLocation: ?String): Unit {
        this.schemaLocation = schemaLocation
    }

    public func getErrors(): ?HashMap<String, AssertionErrorValue> {
        errors
    }

    public func setErrors(errors: HashMap<String, AssertionErrorValue>): Unit {
        this.errors = errors
    }

    public func getAnnotations(): ?HashMap<String, JsonNodeAnnotationValue> {
        annotations
    }

    public func setAnnotations(annotations: HashMap<String, JsonNodeAnnotationValue>): Unit {
        this.annotations = annotations
    }

    public func getDroppedAnnotations(): ?HashMap<String, JsonNodeAnnotationValue> {
        droppedAnnotations
    }

    public func setDroppedAnnotations(droppedAnnotations: HashMap<String, JsonNodeAnnotationValue>): Unit {
        this.droppedAnnotations = droppedAnnotations
    }

    public func getDetails(): ?ArrayList<OutputUnit> {
        details
    }

    public func setDetails(details: ArrayList<OutputUnit>): Unit {
        this.details = details
    }

    public operator func ==(other: OutputUnit): Bool {
        valid == other.valid && instanceLocation == other.instanceLocation && evaluationPath == other.evaluationPath &&
            schemaLocation == other.schemaLocation && errors == other.errors && annotations == other.annotations &&
            droppedAnnotations == other.droppedAnnotations && details == other.details
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(valid)
        hasher.write(instanceLocation?.hashCode() ?? 0)
        hasher.write(evaluationPath?.hashCode() ?? 0)
        hasher.write(schemaLocation?.hashCode() ?? 0)
        hasher.write(annotations?.hashCode() ?? 0)
        hasher.write(droppedAnnotations?.hashCode() ?? 0)

        let hasherBox = Box(hasher)
        if (let Some(errors) <- errors) {
            if (!errors.isEmpty()) {
                for ((key, value) in errors) {
                    hasherBox.value.write(key.hashCode())
                    hasherBox.value.write(value.hashCode())
                }
            }
        }
        if (let Some(details) <- details) {
            if (!details.isEmpty()) {
                for (i in 0..details.size) {
                    hasherBox.value.write(details[i].hashCode())
                }
            }
        }
        hasherBox.value.finish()
    }

    public func serialize(): DataModel {
        let dataModel = DataModelStruct()
        dataModel.add(field<Bool>("valid", valid))
        if (let Some(ep) <- evaluationPath) {
            dataModel.add(field<String>("evaluationPath", ep))
        }
        if (let Some(sl) <- schemaLocation) {
            dataModel.add(field<String>("schemaLocation", sl))
        }
        if (let Some(il) <- instanceLocation) {
            dataModel.add(field<String>("instanceLocation", il))
        }
        if (let Some(errors) <- errors) {
            dataModel.add(Field("errors", errors.serialize()))
        }
        if (let Some(a) <- annotations) {
            dataModel.add(Field("annotations", a.serialize()))
        }
        if (let Some(da) <- droppedAnnotations) {
            dataModel.add(Field("droppedAnnotations", da.serialize()))
        }
        if (let Some(d) <- details) {
            dataModel.add(Field("details", d.serialize()))
        }

        dataModel
    }

    /**
     * @throws Exception when provided data model is invalid or contains unexpected fields
     */
    public static func deserialize(dataModel: DataModel): OutputUnit {
        let dms = match (dataModel) {
            case data: DataModelStruct => data
            case _ => throw Exception("Invalid data model")
        }
        let outputUnit = OutputUnit()
        let fields = dms.getFields()
        if (fields.size == 0) {
            return outputUnit
        }
        for (idx in 0..fields.size) {
            let i = fields[idx]
            match (i.getName()) {
                case "valid" => outputUnit.setValid(Bool.deserialize(i.getData()))
                case "evaluationPath" => outputUnit.setEvaluationPath(String.deserialize(i.getData()))
                case "schemaLocation" => outputUnit.setSchemaLocation(String.deserialize(i.getData()))
                case "instanceLocation" => outputUnit.setInstanceLocation(String.deserialize(i.getData()))
                case "errors" => outputUnit.setErrors(HashMap.deserialize(i.getData()))
                case "annotations" => outputUnit.setAnnotations(HashMap.deserialize(i.getData()))
                case "droppedAnnotations" => outputUnit.setDroppedAnnotations(HashMap.deserialize(i.getData()))
                case "details" => outputUnit.setDetails(ArrayList.deserialize(i.getData()))
                case _ => throw Exception("Invalid data model")
            }
        }
        outputUnit
    }

    public func toString(): String {
        serialize().toJson().toString()
    }
}
