package jsonschemavalidatorbenchmarks.jobs

import std.io.{StringReader}
import std.fs.{File, OpenMode}
import std.collection.{HashMap}
import stdx.encoding.json.{JsonObject, JsonValue}
import jsonschemavalidator.{JsonSchema}

extend String {
    protected func toJsonObject(): JsonObject {
        return JsonValue
            .fromStr(this)
            .asObject()
    }
}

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

func getNodes(jsonAsText: String, containerName: String): HashMap<String, JsonValue> {
    return jsonAsText
    .toJsonObject()
    .get(containerName)
    .getOrThrow()
    .asObject()
    .getFields()
}
