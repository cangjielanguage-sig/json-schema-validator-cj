package jsonschemavalidatorbenchmarks.jobs

import std.io.{StringReader}
import std.fs.{File, OpenMode}
import std.collection
import stdx.encoding.json.{JsonObject, JsonValue}
import jsonschemavalidator.{JsonSchema}
import stdx.FCMPString
import stdx.StringCacheManager

extend String {
    protected func toJsonObject(): JsonObject {
        return JsonValue.fromStr(this).asObject()
    }
}

func getNodes(jsonAsText: String, containerName: String): collection.HashMap<FCMPString, JsonValue> {
    return jsonAsText.toJsonObject().get(StringCacheManager.intern(containerName)).getOrThrow().asObject().getFields()
}
