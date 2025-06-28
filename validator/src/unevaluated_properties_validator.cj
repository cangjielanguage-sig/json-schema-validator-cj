package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set

public class UnevaluatedPropertiesValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        typeCode => {
            schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => UnevaluatedPropertiesValidator(
                typeCode,
                schemaLocation,
                evaluationPath,
                schemaNode,
                parentSchema,
                validationContext
            )
        }
    }

    // cjlint-ignore -start !G.FUN.02
    public init(
        typeCode: ValidatorTypeCode,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, typeCode, validationContext)
    }
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.FUN.02
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        throw Exception("TODO: Not implemented")
    }
    // cjlint-ignore -end !G.FUN.02
}
