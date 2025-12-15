package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.any

public class UniqueItemsValidator <: BaseJsonValidator & JsonValidator {
    public static var validateCounter: Int64 = 0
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
    ): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (unique && node.isJsArray()) {
            let nodeArray = node.asArray()
            if (nodeArray.size() == 0) {
                return
            }

            let seenElements = ArrayList<JsonValue>() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            for (i in 0..nodeArray.size()) {
                if (let Some(element) <- nodeArray.get(i)) {
                    var duplicate = false
                    if (!seenElements.isEmpty()) {
                        for (j in 0..seenElements.size) {
                            if (seenElements[j] == element) {
                                duplicate = true
                                break
                            }
                        }
                    }
                    if (duplicate) {
                        // Element already exists, add validation error
                        executionContext
                            .getValidationErrors()
                            .add(
                                message()
                                    .setInstanceNode(node)
                                    .setInstanceLocation(instanceLocation)
                                    .setFailFast(executionContext.isFailFast())
                                    .build())
                        return
                    } else {
                        seenElements.add(element)
                    }
                }
            }
        }
    }
}
