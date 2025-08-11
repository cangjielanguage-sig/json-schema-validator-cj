package json_schema_validator_hello_world

import std.collection.Set
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.InputFormat
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.ValidationMessage

/*
 * Hello World example for JSON Schema Validator.
 */
main(): Unit {
    // Create a schema factory (JSON Schema Draft 2020-12)
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)

    // Create a schema from a JSON string
    let schema = factory.getSchema(###"{ "enum": [1, 2, 3, 4] }"###)

    // Validate a valid value
    var validationMessages = schema.validate(
        "3", // valid value
        InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
    )

    // Expect no validation messages
    if (validationMessages.size != 0) {
        throw Exception(
            "Validation was expected to succeed, but failed with ${validationMessages.size} validation message(s).")
    }

    // Validate an invalid value (outside of the allowed set)
    validationMessages = schema.validate(
        "7", // invalid value
        InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
    )

    // Expect exactly one validation message
    if (validationMessages.size != 1) {
        throw Exception("Validation was expected to fail with exactly one message.")
    }

    // Print the validation message
    for (validationMessage in validationMessages) {
        println("${validationMessage}") // e.g. ": does not have a value in the enumeration [1, 2, 3, 4]"
    }
}
