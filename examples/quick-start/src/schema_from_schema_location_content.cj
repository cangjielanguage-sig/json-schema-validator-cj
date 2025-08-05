package json_schema_validator_quick_start

import std.collection.Set
import std.collection.HashMap
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.InputFormat
import jsonschemavalidator.SchemaLoaders
import jsonschemavalidator.SchemaMappers
import jsonschemavalidator.SchemaLocation
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.ValidationMessage

protected func schemaFromSchemaLocationContent(): Set<ValidationMessage> {
    let factory = JsonSchemaFactory
        .builder(JsonSchemaFactory.getInstance(VersionFlag.V202012))
        .schemaLoaders(
            SchemaLoaders
                .builder()
                .schemas(
                    HashMap<String, String>(
                        [("https://www.example.com/schema/example-ref.json", ###"{ "enum": [1, 2, 3, 4] }"###)])))
        .build()

    // This should be cached for performance.
    let schema = factory.getSchema(SchemaLocation.of("https://www.example.com/schema/example-ref.json"))

    // By default all schemas are preloaded eagerly but ref resolve failures are not thrown.
    // You check if there are issues with ref resolving using initializeValidators()
    schema.initializeValidators()

    return schema.validate(###"{ "id": "2" }"###, InputFormat.JSON) {
        executionContext => executionContext.getExecutionConfig().setFormatAssertionsEnabled(true)
    }
}
