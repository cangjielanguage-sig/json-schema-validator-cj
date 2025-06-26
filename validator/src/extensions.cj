package jsonschemavalidator

import std.collection.HashMap

// It is unable to specify extensions without a class declaration
private class Extension {}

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
