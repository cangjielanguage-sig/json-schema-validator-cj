package json_schema_validator_quick_start

import std.collection.Set
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.InputFormat
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.ValidationMessage

protected func schemaFromString(): Set<ValidationMessage> {
    // Arrange
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)

    // This should be cached for performance.
    // Loading from a String is not recommended as there is no base IRI to use for resolving relative $ref.
    let schema = factory.getSchema(###"{ "enum": [1, 2, 3, 4] }"###)

    // Act
    return schema.validate("7", InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        })
}
