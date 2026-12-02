package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet
import std.fs.File
import std.fs.OpenMode
import std.io.StringReader
import stdxlocal.encoding.json.JsonValue

extend<T> HashSet<T> where T <: Any & Hashable & Equatable<T> {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 0)
        if (!this.isEmpty()) {
            for (item in this) {
                hasher.write(item.hashCode())
            }
        }
        hasher.finish()
    }
}

extend<T> HashMap<String, T> where T <: Any & Hashable & Equatable<T> {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 0)
        if (!this.isEmpty()) {
            for ((key, value) in this) {
                hasher.write(key.hashCode())
                hasher.write(value.hashCode())
            }
        }
        hasher.finish()
    }
}

extend<T> Array<T> where T <: Any {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 0)
        if (!this.isEmpty()) {
            for (item in this) {
                hasher.write((item as Hashable).hashCode())
            }
        }
        hasher.finish()
    }
}

extend<T> ArrayList<T> where T <: Any {
    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 0)
        if (!this.isEmpty()) {
            for (item in this) {
                hasher.write((item as Hashable).hashCode())
            }
        }
        hasher.finish()
    }
}
