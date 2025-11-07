package jsonschemavalidator

import std.collection.ArrayList
import std.collection.collectString
import std.collection.map
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelString
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Serializable

public enum AssertionErrorValue <: Hashable & Equatable<AssertionErrorValue> & Serializable<AssertionErrorValue> &
    ToString {
    | AsList(ArrayList<AssertionErrorValue>)
    | AsString(String)
    | AsValidationMessage(ValidationMessage)

    public func toString(): String {
        match (this) {
            case AsList(value) where value.isEmpty() => String.empty
            case AsList(value) =>
                var first = true
                let sb = StringBuilder()
                for (i in 0..value.size) {
                    if (!first) {
                        sb.append(", ")
                    }
                    sb.append(value[i].toString())
                    first = false
                }
                sb.toString()
            case AsString(value) => value
            case AsValidationMessage(value) => value.toString()
        }
    }

    public operator func ==(right: AssertionErrorValue): Bool {
        match ((this, right)) {
            case (AsList(v1), AsList(v2)) => v1 == v2
            case (AsString(v1), AsString(v2)) => v1 == v2
            case (_, _) => false
        }
    }

    public func hashCode(): Int64 {
        match (this) {
            case AsList(value) => value.hashCode()
            case AsString(value) => value.hashCode()
            case AsValidationMessage(value) => value.hashCode()
        }
    }

    public func serialize(): DataModel {
        match (this) {
            case AsList(value) => value.serialize()
            case AsString(value) => DataModelString(value)
            case AsValidationMessage(value) => value.serialize()
        }
    }

    /**
     * @throws Exception when the provided data model cannot be deserialized into AssertionErrorValue
     */
    public static func deserialize(dataModel: DataModel): AssertionErrorValue {
        match (dataModel) {
            case stringModel: DataModelString => AsString(String.deserialize(stringModel))

            case validationMessageDataModel: DataModelStruct => AsValidationMessage(
                ValidationMessage.deserialize(validationMessageDataModel))

            case _ => try {
                AsList(ArrayList<AssertionErrorValue>.deserialize(dataModel))
            } catch (_: Exception) {
                throw Exception("Invalid data model for AssertionErrorValue")
            }
        }
    }
}
