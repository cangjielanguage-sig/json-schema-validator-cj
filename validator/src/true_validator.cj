package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

public class TrueValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => TrueValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.TRUE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.TRUE,
        NEW_INSTANCE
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
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Set<ValidationMessage> {
        HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
