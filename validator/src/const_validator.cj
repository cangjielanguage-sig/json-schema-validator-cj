package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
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
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        let result = HashSet<ValidationMessage>()

        if (schemaNode.isJsNumber() && node.isJsNumber()) {
            if (let Some(schemaDecimal) <- schemaNode.tryAsDecimal() && let Some(nodeDecimal) <- node.tryAsDecimal() &&
                schemaDecimal != nodeDecimal) {
                result.add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments(schemaNode.toString(), node.toString())
                        .build())
            }
        } else if (schemaNode != node) {
            result.add(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setArguments(schemaNode.toString(), node.toString())
                    .build())
        }
        return result
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
