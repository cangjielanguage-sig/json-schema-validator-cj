package jsonschemavalidatorbenchmarks

import jsonschemavalidator.{JsonSchemaFactory, SchemaLocation, SchemaValidatorsConfig, VersionFlag}

func benchmarkValidator(numberOfIterations: Int64): Unit {
    let jsonAsText = readAllTextFromFile("./resources/perftest.json")
    let nodes = getNodes(jsonAsText, "schemas")

    let factory = JsonSchemaFactory.getInstance(VersionFlag.V4)
    let config = SchemaValidatorsConfig.builder().build()
    let schema = factory.getSchema(SchemaLocation.of("./resources/schema-draft4.json", ""), config)

    benchmark({ i: Int64 => schema.validate(nodes, i) }, numberOfIterations)
}
