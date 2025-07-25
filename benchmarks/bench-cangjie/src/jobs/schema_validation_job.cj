package jsonschemavalidatorbenchmarks.jobs

import std.collection.HashMap
import stdx.encoding.json.JsonValue
import jsonschemavalidator.{JsonSchemaFactory, JsonSchema, SchemaLocation, SchemaValidatorsConfig, VersionFlag}


public class SchemaValidationJob <: BenchmarkJob {

    private let schema: JsonSchema
    private let nodes: HashMap<String, JsonValue>

    public init() {
        // let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        // let schemaLoaders = SchemaLoaders.builder().schemas(schemas)
        // return JsonSchemaFactory.builder(jsonSchemaFactory).schemaLoaders(schemaLoaders).build()

        let schemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V4)
        let config = SchemaValidatorsConfig.builder().build()
        schema = schemaFactory.getSchema(readAllTextFromFile("./resources/schema-draft4.json"), config)

        let jsonAsText = readAllTextFromFile("./resources/perftest.json")
        nodes = getNodes(jsonAsText, "schemas")
    }

    public override func runIteration(iteration: Int64): Unit {
        schema.validate(nodes, iteration)
    }
}