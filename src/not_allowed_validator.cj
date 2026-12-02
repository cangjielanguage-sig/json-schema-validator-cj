package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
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
    private let fieldNames: ArrayList<FCMPString>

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

        fieldNames = ArrayList<FCMPString>()

        if (schemaNode.isJsArray()) {
            let schemaArray = schemaNode.asArray()
            for (i in 0..schemaArray.size()) {
                if (let Some(fieldName) <- schemaArray[i].tryAsString()) {
                    fieldNames.add(StringCacheManager.intern(fieldName))
                }
            }
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (fieldNames.isEmpty()) {
            return
        }

        for (i in 0..fieldNames.size) {
            let fieldName = fieldNames[i] //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            if (node.isJsObject()) {
                let nodeObject = node.asObject()
                if (let Some(_) <- nodeObject.get(fieldName)) {
                    executionContext
                        .getValidationErrors()
                        .add(
                            message()
                                .setProperty(fieldName.value)
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation.append(fieldName))
                                .setFailFast(executionContext.isFailFast())
                                .setArguments(fieldName.value)
                                .build())
                }
            }
        }
    }
}
