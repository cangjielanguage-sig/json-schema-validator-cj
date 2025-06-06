package jsonschemavalidator.schema

public interface ValidatorFactory {
    func newInstance(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonNode,
            parentSchema: JsonSchema, validationContext: ValidationContext): JsonValidator
}