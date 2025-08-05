package json_schema_validator_quick_start

import std.collection.Set
import stdx.encoding.json.JsonValue
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.InputFormat
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.ValidationMessage

protected func schemaFromJsonNode(): Set<ValidationMessage> {
    // Arrange & Act
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
    let schemaNode = JsonValue.fromStr(
        ###"{
        "properties": {
            "id": {
                "type": "number"
            }
        }
    }"###)

    // This should be cached for performance.
    // Loading from a JsonValue is not recommended as there is no base IRI to use for resolving relative $ref.
    let schema = factory.getSchema(schemaNode)

    // By default all schemas are preloaded eagerly but ref resolve failures are not thrown.
    // You check if there are issues with ref resolving using initializeValidators()
    schema.initializeValidators()

    // Act
    return schema.validate(###"{ "id": "2" }"###, InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        })
}
