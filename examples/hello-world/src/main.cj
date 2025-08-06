package json_schema_validator_hello_world

import std.collection.Set
import jsonschemavalidator.VersionFlag
import jsonschemavalidator.InputFormat
import jsonschemavalidator.ExecutionContext
import jsonschemavalidator.JsonSchemaFactory
import jsonschemavalidator.ValidationMessage

/*
 * Simple Hello World example for the JSON Schema Validator
 */
main(): Unit {
    validateSchemaFromFile("resources/schema.json", "resources/document.json")
    validateSchemaFromMemory()
}

func validateSchemaFromMemory() {
    println("Validate schema and document from memory")

    // Create factory
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)

    // Create schema from string
    let schema = factory.getSchema(###"{ "enum": [1, 2, 3, 4] }"###)

    // Validate valid vallue
    var validationMessages = schema.validate(
        "3", // Valid value
        InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
    )

    // Check for no validation messages
    if (validationMessages.size != 0) {
        throw Exception(
            "Validation is expected to succeed but one has failed with ${validationMessages.size} validation messages.")
    }

    // Validate wrong vallue (outside of allowed values)
    validationMessages = schema.validate(
        "7", // Wrong value
        InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
    )

    // Check for one validation message
    if (validationMessages.size != 1) {
        throw Exception("Validation is expected to fail with one message.")
    }

    // Print validation message
    for (validationMessage in validationMessages) {
        println("${validationMessage}") // : does not have a value in the enumeration [1, 2, 3, 4]
    }
}

func validateSchemaFromFile(schemaFilename: String, document: String) {
    println("Validate schema and document from file")

    // Read schema and document from file
    let schemaAsString = readAllTextFromFile(schemaFilename)
    let documentAsString = readAllTextFromFile(document)

    // Create factory
    let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)

    // Create schema from string
    let schema = factory.getSchema(schemaAsString)

    // Validate document
    var validationMessages = schema.validate(
        documentAsString,
        InputFormat.JSON,
        {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setFormatAssertionsEnabled(true)
        }
    )

    // Print validation messages
    for (validationMessage in validationMessages) {
        println("${validationMessage}") // : does not have a value in the enumeration [1, 2, 3, 4]
    }
}
