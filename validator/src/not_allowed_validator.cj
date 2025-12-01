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

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (fieldNames.isEmpty()) {
            return LazyHashSet<ValidationMessage>()
        }

        var errors: ?Set<ValidationMessage> = None
        for (i in 0..fieldNames.size) {
            let fieldName = fieldNames[i] //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            if (node.isJsObject()) {
                let nodeObject = node.asObject()
                if (let Some(_) <- nodeObject.get(fieldName)) {
                    if (errors.isNone()) {
                        errors = LazyHashSet<ValidationMessage>()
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

        errors.getOrDefault({=> LazyHashSet<ValidationMessage>()})
    }
}
