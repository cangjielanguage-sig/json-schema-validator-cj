package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList

public class NotAllowedValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => NotAllowedValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.NOT_ALLOWED),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.NOT_ALLOWED,
        NEW_INSTANCE
    )
    private let fieldNames: ArrayList<String>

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

        fieldNames = ArrayList<String>()

        if (schemaNode.isJsArray()) {
            let schemaArray = schemaNode.asArray()
            for (i in 0..schemaArray.size()) {
                if (let Some(fieldName) <- schemaArray[i].tryAsString()) {
                    fieldNames.add(fieldName)
                }
            }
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

        if (fieldNames.isEmpty()) {
            return HashSet<ValidationMessage>()
        }

        var errors: ?Set<ValidationMessage> = None
        // cjlint-ignore -start !G.VAR.02
        for (fieldName in fieldNames) {
            // cjlint-ignore -end !G.VAR.02
            if (node.isJsObject()) {
                let nodeObject = node.asObject()
                if (let Some(_) <- nodeObject.get(fieldName)) {
                    if (errors.isNone()) {
                        errors = HashSet<ValidationMessage>()
                    }
                    errors?.add(
                        message()
                            .setProperty(fieldName)
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation.append(fieldName))
                            .setFailFast(executionContext.isFailFast())
                            .setArguments(fieldName)
                            .build())
                }
            }
        }

        errors.getOrDefault({=> HashSet<ValidationMessage>()})
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
