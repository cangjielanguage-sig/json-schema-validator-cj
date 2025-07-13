package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set

public class RecursiveRefValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => RecursiveRefValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.RECURSIVE_REF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.RECURSIVE_REF,
        newInstance
    )
    // cjlint-ignore -start !G.FUN.02
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, validatorKeyword,
            validationContext)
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
