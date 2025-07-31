package jsonschemavalidator

import std.collection.ArrayList
import std.collection.forEach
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
    private var valid: Bool = true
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
            errors |>
                forEach {
                entry: (String, AssertionErrorValue) =>
                hasherBox.value.write(entry[0].hashCode())
                hasherBox.value.write(entry[1].hashCode())
            }
        }
        if (let Some(details) <- details) {
            if (!details.isEmpty()) {
                details |> forEach {unit => hasherBox.value.write(unit.hashCode())}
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

    public static func deserialize(dataModel: DataModel): OutputUnit {
        let dms = dataModel as DataModelStruct
        if (let Some(dm) <- dms) {
            let outputUnit = OutputUnit()
            outputUnit.setValid(Bool.deserialize(dm.get("valid")))
            outputUnit.setEvaluationPath(String.deserialize(dm.get("evaluationPath")))
            outputUnit.setSchemaLocation(String.deserialize(dm.get("schemaLocation")))
            outputUnit.setInstanceLocation(String.deserialize(dm.get("instanceLocation")))
            outputUnit.setErrors(HashMap.deserialize(dm.get("errors")))
            outputUnit.setAnnotations(HashMap.deserialize(dm.get("annotations")))
            outputUnit.setDroppedAnnotations(HashMap.deserialize(dm.get("droppedAnnotations")))
            outputUnit.setDetails(ArrayList.deserialize(dm.get("details")))
            outputUnit
        }
        throw Exception("Invalid data model")
    }

    public func toString(): String {
        try {
            serialize().toJson().toString()
        } catch (e: Exception) {
            "OutputUnit [valid=${valid}, evaluationPath=${evaluationPath}, schemaLocation=${schemaLocation}, instanceLocation=${instanceLocation}, errors=${errors?.toString()}, annotations=${annotations?.toString()}, droppedAnnotations=${droppedAnnotations?.toString()}, details=${details?.toString()}]"
        }
    }
}
