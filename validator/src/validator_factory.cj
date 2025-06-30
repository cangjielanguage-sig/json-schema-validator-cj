package jsonschemavalidator

import stdx.encoding.json.JsonValue

type ValidatorFactory = (typeCode: ValidatorTypeCode) -> (schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
    schemaNode: JsonValue, parentSchema: ?JsonSchema, validationContext: ValidationContext) -> JsonValidator
