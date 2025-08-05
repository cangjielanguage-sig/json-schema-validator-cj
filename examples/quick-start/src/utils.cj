package json_schema_validator_quick_start

import std.io.{StringReader}
import std.fs.{File, OpenMode}
import std.collection.{HashMap}
import stdx.encoding.json.{JsonObject, JsonValue}
import jsonschemavalidator.{JsonSchema}

protected func readAllTextFromFile(fileName: String): String {
    var file: ?File = None
    try {
        file = File(fileName, OpenMode.Read)
        return StringReader(file.getOrThrow()).readToEnd()
    } finally {
        if (file.isSome()) {
            file.getOrThrow().close()
        }
    }
}
