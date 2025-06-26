package jsonschemavalidator

import std.collection.HashMap
import stdx.encoding.json.JsonValue

extend<T> HashMap<String, T> where T <: Any {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 0)
        for ((key, value) in this) {
            hasher.write(key.hashCode())
            hasher.write((value as Hashable).hashCode())
        }
        return hasher.finish()
    }
}

extend<T> Array<T> where T <: Any {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 0)
        for (item in this) {
            hasher.write((item as Hashable).hashCode())
        }
        return hasher.finish()
    }
}

extend<T> Option<T> where T <: Any {
    public func equals(other: Option<T>): Bool {
        if (let Some(value) <- this && let Some(otherValue) <- other) {
            if (value is Hashable && otherValue is Hashable) {
                return (otherValue as Hashable).hashCode() == (value as Hashable).hashCode()
            }
            if (value is JsonValue && otherValue is JsonValue) {
                return (otherValue as JsonValue).toString() == (value as JsonValue).toString()
            }
            return false
        }
        return false
    }
}
