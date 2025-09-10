package jsonschemavalidatorbenchmarks.jobs

import std.collection.HashMap
import stdx.encoding.json.JsonValue
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.JsonSchema
import jsonschemavalidator.SchemaLocation
import jsonschemavalidator.SchemaValidatorsConfig
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.OutputFormats
import jsonschemavalidator.utils.FileUtil

public class SchemaValidationJob <: BenchmarkJob {
    private let schema: JsonSchema
    private let nodes: HashMap<String, JsonValue>

    public init() {
        let schemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V4)
        schema = schemaFactory.getSchema(FileUtil.readAllText("./resources/schema-draft4.json").getOrThrow())

        let jsonAsText = FileUtil.readAllText("./resources/perftest.json").getOrThrow()
        nodes = getNodes(jsonAsText, "schemas")
    }

    public override func runIteration(): Unit {
        for ((_, nodeValue) in nodes) {
            let messages = schema.validate(nodeValue)
            if (messages.size > 0) {
                throw Exception("ERROR: Schema validation failed")
            }
        }
    }
}
