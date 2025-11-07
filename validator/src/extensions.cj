package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet
import std.fs.File
import std.fs.OpenMode
import std.io.StringReader
import stdx.encoding.json.JsonValue

extend<T> HashSet<T> where T <: Any & Hashable & Equatable<T> {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        if (!this.isEmpty()) {
            for (item in this) {
                hasher.value.write(item.hashCode())
            }
        }
        hasher.value.finish()
    }
}

extend<T> HashMap<String, T> where T <: Any & Hashable & Equatable<T> {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        if (!this.isEmpty()) {
            for ((key, value) in this) {
                hasher.value.write(key.hashCode())
                hasher.value.write(value.hashCode())
            }
        }
        hasher.value.finish()
    }
}

extend<T> Array<T> where T <: Any {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        if (!this.isEmpty()) {
            for (item in this) {
                hasher.value.write((item as Hashable).hashCode())
            }
        }
        hasher.value.finish()
    }
}

extend<T> ArrayList<T> where T <: Any {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        if (!this.isEmpty()) {
            for (item in this) {
                hasher.value.write((item as Hashable).hashCode())
            }
        }
        hasher.value.finish()
    }
}
