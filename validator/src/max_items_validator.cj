package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

public class MaxItemsValidator <: BaseJsonValidator & JsonValidator {
    public static var validateCounter: Int64 = 0
    private let max: Int

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MaxItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MAX_ITEMS,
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

        max = schemaNode.castNumericAsInt() ?? 0
    }

    public override func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (node.isJsArray()) {
            let array = node.asArray()
            if (array.size() > max) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([max.toString(), array.size().toString()])
                            .build())
            }
        } else if (validationContext.getConfig().isTypeLoose()) {
            if (max < 1) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([max.toString(), "1"])
                            .build())
            }
        }
    }
}
