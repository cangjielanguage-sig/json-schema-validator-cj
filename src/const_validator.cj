package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.math.numeric.Decimal

public class ConstValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ConstValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONST),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONST,
        NEW_INSTANCE
    )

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

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (schemaNode.isJsNumber() && node.isJsNumber()) {
            if (let Some(schemaDecimal) <- schemaNode.tryAsDecimal() && let Some(nodeDecimal) <- node.tryAsDecimal() &&
                schemaDecimal != nodeDecimal) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments(constValueText(), node.toString())
                            .build())
            }
        } else if (!(schemaNode == node)) {
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setArguments(constValueText(), node.toString())
                        .build())
        }
    }

    // 上游以 JsonNode.asText() 渲染 const 值（字符串为裸值 'v'，非 JSON 文本 '"v"'，RC1）；
    // BaseJsonNode.asText 的文本语义与之一致（数值取去零 Decimal 文本）
    private func constValueText(): String {
        return BaseJsonNode.create(schemaNode).asText()
    }
}
