package jsonschemavalidator

import stdx.encoding.json.JsonValue

type ValidatorFactory = (schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
    parentSchema: ?JsonSchema, validationContext: ValidationContext) -> JsonValidator
