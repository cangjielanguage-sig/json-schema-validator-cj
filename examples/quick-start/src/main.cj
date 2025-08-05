package json_schema_validator_quick_start

import std.collection.Set
import jsonschemavalidator.ValidationMessage

main(): Unit {
    throwIfNumberOfValidationMessagesIsNotOne(schemaFromSchemaLocationContent())
    throwIfNumberOfValidationMessagesIsNotOne(schemaFromString())
    throwIfNumberOfValidationMessagesIsNotOne(schemaFromJsonNode())

    // Workaround for HTTP client issues
    throwIfValidationFails(validGeoDocument())
    throwIfNumberOfValidationMessagesIsNotOne(invalidGeoDocument())
}

func throwIfNumberOfValidationMessagesIsNotOne(validationMessages: Set<ValidationMessage>) {
    if (validationMessages.size != 1) {
        throw Exception("Only one validation message is expected, but got ${validationMessages.size}.")
    }
}

func throwIfValidationFails(validationMessages: Set<ValidationMessage>) {
    if (validationMessages.size != 0) {
        throw Exception("Validation failed with ${validationMessages.size} validation messages.")
    }
}
