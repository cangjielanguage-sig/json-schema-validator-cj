package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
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

        if (!node.isJsObject()) {
            return HashSet<ValidationMessage>()
        }

        let errors = HashSet<ValidationMessage>()
        for (fieldName in fieldNames) {
            if (node.isJsObject() && node.asObject().get(fieldName).isNone()) {
                /*
                 * Note that for the required validation the instanceLocation does not contain the missing property
                 *
                 * @see <a href="https://json-schema.org/draft/2020-12/draft-bhutton-json-schema-01#name-basic">Basic</a>
                 */
                errors.add(
                    message()
                        .setInstanceNode(node)
                        .setProperty(fieldName)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments(fieldName)
                        .build())
            }
        }

        return errors
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
