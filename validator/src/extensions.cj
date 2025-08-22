package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet
import std.collection.forEach
import std.fs.File
import std.fs.OpenMode
import std.io.StringReader
import stdx.encoding.json.JsonValue

extend<T> HashSet<T> where T <: Any & Hashable & Equatable<T> {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        this |> forEach {item => hasher.value.write(item.hashCode())}
        hasher.value.finish()
    }
}

extend<T> HashMap<String, T> where T <: Any & Hashable & Equatable<T> {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        this |>
            forEach {
            entry: (String, T) =>
            hasher.value.write(entry[0].hashCode())
            hasher.value.write(entry[1].hashCode())
        }
        hasher.value.finish()
    }
}

extend<T> Array<T> where T <: Any {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        this |> forEach {item: T => hasher.value.write((item as Hashable).hashCode())}
        hasher.value.finish()
    }
}

extend<T> ArrayList<T> where T <: Any {
    public func hashCode(): Int64 {
        let hasher = Box(DefaultHasher(res: 0))
        this |> forEach {item: T => hasher.value.write((item as Hashable).hashCode())}
        hasher.value.finish()
    }
}

extend File {
    /**
     * Read all text from a text file.
     *
     * @param path The path to the file.
     * @return The contents of the file.
     */
    public static func readAllText(path: String): ?String {
        try {
            try (file = File(path, OpenMode.Read)) {
                return StringReader(file).readToEnd()
            }
        // cjlint-ignore -start !G.VAR.02
        } catch (e: Exception) {
            // cjlint-ignore -end !G.VAR.02
            println("Error reading file ${path}: ${e.message}")
        }
        None
    }
}
