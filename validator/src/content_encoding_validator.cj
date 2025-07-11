package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set

public class ContentEncodingValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContentEncodingValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONTENT_ENCODING),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONTENT_ENCODING,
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
