package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList

public class RequiredValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => RequiredValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.REQUIRED),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.REQUIRED,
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

    public func validateNode(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (!node.isJsObject()) {
            return
        }

        if (fieldNames.isEmpty()) {
            return
        }

        let nodeAsObj = node.asObject()
        for (i in 0..fieldNames.size) {
            var fieldName = fieldNames[i]
            if (nodeAsObj.get(fieldName).isNone()) {
                /*
                 * Note that for the required validation the instanceLocation does not contain the missing property
                 *
                 * @see <a href="https://json-schema.org/draft/2020-12/draft-bhutton-json-schema-01#name-basic">Basic</a>
                 */
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setProperty(fieldName.value)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments(fieldName.value)
                            .build())
            }
        }
    }
}
