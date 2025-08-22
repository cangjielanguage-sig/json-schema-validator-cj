package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

public class MinLengthValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinLengthValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_LENGTH),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MIN_LENGTH,
        NEW_INSTANCE
    )
    private let minLength: Int64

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

        minLength = if (let Some(intValue) <- schemaNode.castNumericAsInt()) {
            intValue
        } else {
            Int64.Min
        }
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        let nodeType = TypeFactory.getValueNodeType(node, validationContext.getConfig())
        if (nodeType != JsonType.STRING) {
            // ignore non-string types
            return HashSet<ValidationMessage>()
        }

        if (let Some(textValue) <- node.tryAsString()) {
            if (textValue.toRuneArray().size < minLength) {
                return HashSet<ValidationMessage>(
                    [message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setArguments([minLength])
                        .build()])
            }
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
