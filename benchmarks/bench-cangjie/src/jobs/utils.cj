package jsonschemavalidatorbenchmarks.jobs

import std.io.{StringReader}
import std.fs.{File, OpenMode}
import std.collection.{HashMap}
import stdx.encoding.json.{JsonObject, JsonValue}
import jsonschemavalidator.{JsonSchema}
import std_hash_map.*

extend String {
    protected func toJsonObject(): JsonObject {
        return JsonValue.fromStr(this).asObject()
    }
}

func getNodes(jsonAsText: String, containerName: String): StdHashMap<String, JsonValue> {
    return jsonAsText.toJsonObject().get(containerName).getOrThrow().asObject().getFields()
}
