package jsonschemavalidatorbenchmarks.jobs

import jsonschemavalidator.{JsonSchemaFactory, SchemaLocation, SchemaValidatorsConfig, VersionFlag}

public class ValidateSchemaJob <: BenchmarkJob {
    // let jsonAsText: String

    init() {
        // this.jsonAsText = readAllTextFromFile("./resources/perftest.json")
        // let jsonAsText = readAllTextFromFile("./resources/perftest.json")
        // let nodes = getNodes(jsonAsText, "schemas")

        // let factory = JsonSchemaFactory.getInstance(VersionFlag.V4)
        // let config = SchemaValidatorsConfig.builder().build()
        // let schema = factory.getSchema(SchemaLocation.of("./resources/schema-draft4.json", ""), config)
    }

    public override func runIteration(): Unit {
        // benchmark({ i: Int64 => schema.validate(nodes, i) }, numberOfIterations)
    }
}
