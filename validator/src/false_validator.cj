package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

public class FalseValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => FalseValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.FALSE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.FALSE,
        NEW_INSTANCE
    )
    private let reason: String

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
        reason = evaluationPath.parent().last()
    }
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        HashSet<ValidationMessage>(
            message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .setArguments(reason)
                .build())
    }
    // cjlint-ignore -end !G.ITF.04
}
