package jsonschemavalidatorbenchmarks.jobs

import std.collection.ArrayList
import std.core.StringBuilder
import stdx.encoding.json.JsonValue
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.VersionFlag

public class EnumValidatorJob <: BenchmarkJob {
    private let schema: JsonSchema
    private let validNodes: ArrayList<JsonValue>
    private let invalidNodes: ArrayList<JsonValue>

    public init() {
        schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(buildEnumSchemaText())
        validNodes = parseNodes(ENUM_VALUES)
        invalidNodes = parseNodes(INVALID_VALUES)
    }

    public override func runIteration(): Unit {
        for (node in validNodes) {
            if (!schema.validate(node).isEmpty()) {
                throw IllegalStateException("Expected enum benchmark input to be accepted: ${node.toJsonString()}")
            }
        }
        for (node in invalidNodes) {
            if (schema.validate(node).isEmpty()) {
                throw IllegalStateException("Expected enum benchmark input to be rejected: ${node.toJsonString()}")
            }
        }
    }

    private static func parseNodes(rawValues: Array<String>): ArrayList<JsonValue> {
        let nodes = ArrayList<JsonValue>()
        for (value in rawValues) {
            nodes.add(JsonValue.fromStr(value))
        }
        nodes
    }

    private static func buildEnumSchemaText(): String {
        let builder = StringBuilder("{\"enum\":")
        builder.append(buildJsonArray(ENUM_VALUES))
        builder.append("}")
        builder.toString()
    }

    private static func buildJsonArray(values: Array<String>): String {
        let builder = StringBuilder("[")
        for (i in 0..values.size) {
            if (i > 0) {
                builder.append(",")
            }
            builder.append(values[i])
        }
        builder.append("]")
        builder.toString()
    }

    private static let ENUM_VALUES: Array<String> = [
        "null",
        "true",
        "false",
        "0",
        "1",
        "-7",
        "3.14159",
        ##""alpha""##,
        ##""beta""##,
        ##""delta-value""##,
        ##"{"code":1,"name":"alpha","enabled":true,"values":[1,2,3]}"##,
        ##"{"code":2,"name":"beta","enabled":false,"values":[4,5,6]}"##,
        ##"{"code":3,"name":"gamma","enabled":true,"values":[7]}"##,
        ##"{"nested":{"items":[{"flag":true},{"flag":false}],"scale":1.5},"tags":["core","extended"]}"##,
        ##"[1,2,3,4]"##,
        ##"["alpha","beta","gamma"]"##,
        ##"[{"id":1},{"id":2},{"id":3}]"##,
        ##"{"matrix":[[1,0],[0,1]]}"##,
        ##"{"payload":{"name":"alpha","meta":{"revision":42}}}"##,
        ##"{"payload":{"name":"beta","meta":{"revision":99}}}"##
    ]

    private static let INVALID_VALUES: Array<String> = [
        "2",
        ##""gamma""##,
        ##"[1,2,3,4,5]"##,
        ##"{"code":1,"name":"alpha","enabled":true,"values":[1,2,4]}"##,
        ##"{"nested":{"items":[{"flag":false},{"flag":true}],"scale":1.5},"tags":["core","extended"]}"##,
        ##"{"payload":{"name":"alpha","meta":{"revision":43}}}"##,
        ##"[{"id":1},{"id":2}]"##
    ]
}
