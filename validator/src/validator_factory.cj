package jsonschemavalidator

import stdx.encoding.json.JsonValue

public interface ValidatorFactory {
    func newInstance(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
            parentSchema: JsonSchema, validationContext: ValidationContext): JsonValidator
}