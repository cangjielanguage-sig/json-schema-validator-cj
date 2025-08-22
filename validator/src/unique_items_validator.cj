package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.any

public class UniqueItemsValidator <: BaseJsonValidator & JsonValidator {
    private let unique: Bool

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => UniqueItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.UNIQUE_ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.UNIQUE_ITEMS,
        NEW_INSTANCE
    )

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

        unique = schemaNode.tryAsBool() ?? false
    }

    public override func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (unique && node.isJsArray()) {
            let nodeArray = node.asArray()
            // cjlint-ignore -start !G.VAR.02
            let seenElements = ArrayList<JsonValue>()

            // cjlint-ignore -end !G.VAR.02
            for (i in 0..nodeArray.size()) {
                if (let Some(element) <- nodeArray.get(i)) {
                    let duplicate = seenElements |> any {seenElement => seenElement == element}
                    if (duplicate) {
                        // Element already exists, return validation error
                        return HashSet<ValidationMessage>(
                            [message()
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation)
                                .setFailFast(executionContext.isFailFast())
                                .build()])
                    } else {
                        seenElements.add(element)
                    }
                }
            }
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
