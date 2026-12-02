package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue

type ValidatorFactory = (schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
    parentSchema: ?JsonSchema, validationContext: ValidationContext) -> JsonValidator
