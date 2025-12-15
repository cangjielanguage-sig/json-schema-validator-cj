package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.math.numeric.Decimal

public class ConstValidator <: BaseJsonValidator {
    public static var validateCounter: Int64 = 0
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
        validateCounter = validateCounter + 1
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
                            .setArguments(schemaNode.toString(), node.toString())
                            .build())
            }
        } else if (!(schemaNode == node)) {
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setArguments(schemaNode.toString(), node.toString())
                        .build())
        }
    }
}
