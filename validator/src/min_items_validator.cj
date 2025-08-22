package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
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
        minItems = schemaNode.castNumericAsInt() ?? 0
    }
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
    public func validate(
        _: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (node.isJsArray()) {
            let array = node.asArray()
            if (array.size() < this.minItems) {
                return HashSet<ValidationMessage>(
                    [message()
                        .setInstanceLocation(instanceLocation)
                        .setInstanceNode(node)
                        .setSchemaNode(getSchemaNode())
                        .setArguments([this.minItems, array.size()])
                        .build()])
            }
        } else if (this.validationContext.getConfig().isTypeLoose() && minItems > 1) {
            return HashSet<ValidationMessage>(
                [message()
                    .setInstanceLocation(instanceLocation)
                    .setInstanceNode(node)
                    .setSchemaNode(getSchemaNode())
                    .setArguments([this.minItems, 1])
                    .build()])
        }
        HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
}
