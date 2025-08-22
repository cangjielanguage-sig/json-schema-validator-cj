package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

public class MaxItemsValidator <: BaseJsonValidator & JsonValidator {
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

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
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
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (node.isJsArray()) {
            let array = node.asArray()
            if (array.size() > max) {
                return HashSet<ValidationMessage>(
                    [message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments([max.toString(), array.size().toString()])
                        .build()])
            }
        } else if (validationContext.getConfig().isTypeLoose()) {
            if (max < 1) {
                return HashSet<ValidationMessage>(
                    [message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments([max.toString(), "1"])
                        .build()])
            }
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.FUN.01
}
