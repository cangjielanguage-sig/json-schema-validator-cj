package jsonschemavalidator

import stdx.encoding.json.ToJson
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Field
import stdx.serialization.serialization.field

/**
 * Output Unit Key.
 */
public class OutputUnitKey <: ToString & Hashable & Equatable<OutputUnitKey> {
    private let evaluationPath: ?JsonNodePath
    private let schemaLocation: ?SchemaLocation
    private let instanceLocation: ?JsonNodePath

    public init(evaluationPath: ?JsonNodePath, schemaLocation: ?SchemaLocation, instanceLocation: ?JsonNodePath) {
        this.evaluationPath = evaluationPath
        this.schemaLocation = schemaLocation
        this.instanceLocation = instanceLocation
    }

    public func getEvaluationPath(): ?JsonNodePath {
        evaluationPath
    }

    public func getSchemaLocation(): ?SchemaLocation {
        schemaLocation
    }

    public func getInstanceLocation(): ?JsonNodePath {
        instanceLocation
    }

    public override func hashCode(): Int64 {
        var hasher = DefaultHasher(res: evaluationPath?.hashCode() ?? 0)
        hasher.write(instanceLocation?.hashCode() ?? 0)
        hasher.write(schemaLocation?.hashCode() ?? 0)
        hasher.finish()
    }

    public operator override func ==(obj: OutputUnitKey): Bool {
        evaluationPath == obj.evaluationPath && instanceLocation == obj.instanceLocation && schemaLocation == obj
            .schemaLocation
    }

    public func serialize(): DataModel {
        let dataModel = DataModelStruct()
        if (let Some(evaluationPath) <- evaluationPath) {
            dataModel.add(field<String>("evaluationPath", evaluationPath.toString()))
        }
        if (let Some(schemaLocation) <- schemaLocation) {
            dataModel.add(field<String>("schemaLocation", schemaLocation.toString()))
        }
        if (let Some(instanceLocation) <- instanceLocation) {
            dataModel.add(field<String>("instanceLocation", instanceLocation.toString()))
        }
        dataModel
    }

    public override func toString(): String {
        try {
            serialize().toJson().toJsonString()
        } catch (e: Exception) {
            "OutputUnitKey [evaluationPath=${evaluationPath}, schemaLocation=${schemaLocation}, instanceLocation=${instanceLocation}]"
        }
    }
}
