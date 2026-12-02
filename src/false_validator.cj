package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import stdxlocal.FCMPString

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
    private let reason: FCMPString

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

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)
        // 上游对根级 false schema 的 reason 为 Java null，MessageFormat 将其渲染为 'null'；
        // 端口根级 last() 为空串，需映射为 "null" 保持消息保真（RC15）
        let reasonText = if (reason.value.isEmpty()) { "null" } else { reason.value }
        executionContext
            .getValidationErrors()
            .add(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setFailFast(executionContext.isFailFast())
                    .setArguments(reasonText)
                    .build())
    }
}
