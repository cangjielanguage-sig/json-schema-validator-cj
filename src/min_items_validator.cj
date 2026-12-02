package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

public class MinItemsValidator <: BaseJsonValidator {
    private let minItems: Int

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MIN_ITEMS,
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
        minItems = schemaNode.castNumericAsInt() ?? 0
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        if (node.isJsArray()) {
            let array = node.asArray()
            if (array.size() < this.minItems) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceLocation(instanceLocation)
                            .setInstanceNode(node)
                            .setSchemaNode(getSchemaNode())
                            .setArguments([this.minItems, array.size()])
                            .build())
            }
        } else if (this.validationContext.getConfig().isTypeLoose() && minItems > 1) {
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceLocation(instanceLocation)
                        .setInstanceNode(node)
                        .setFailFast(executionContext.isFailFast())
                        .setSchemaNode(getSchemaNode())
                        .setArguments([this.minItems, 1])
                        .build())
        }
    }
}
