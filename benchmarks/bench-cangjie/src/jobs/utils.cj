package jsonschemavalidatorbenchmarks.jobs

import std.io.{StringReader}
import std.fs.{File, OpenMode}
import std.collection.{HashMap}
import stdx.encoding.json.{JsonObject, JsonValue}
import jsonschemavalidator.{JsonSchema}

extend String {
    protected func toJsonObject(): JsonObject {
        return parseString(this).asObject()
    }
}

func getNodes(jsonAsText: String, containerName: String): HashMap<String, JsonValue> {
    return jsonAsText.toJsonObject().get(containerName).getOrThrow().asObject().getFields()
}
