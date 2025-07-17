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

extend JsonSchema {
    protected func validate(nodes: HashMap<String, JsonValue>, iteration: Int64): Unit {
        for ((nodeName, node) in nodes) {
            // TODO: do NOT use toString() conversion, it degrades performace
            // This is just PoC, since not all the methods are implemented
            let errors = this.validate(node.toString())
            if (errors.size > 0) {
                let sb = StringBuilder()
                sb.append("ERROR: node validation failed. ")
                sb.append("Node name: ")
                sb.append(nodeName)
                sb.append("Iteration: ")
                sb.append(iteration)
                throw Exception(sb.toString())
            }
        }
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
