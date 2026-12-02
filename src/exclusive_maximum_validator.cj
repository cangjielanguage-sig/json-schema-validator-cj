package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.core.Ordering

public class ExclusiveMaximumValidator <: BaseNumericCompareValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ExclusiveMaximumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.EXCLUSIVE_MAXIMUM),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.EXCLUSIVE_MAXIMUM,
        NEW_INSTANCE
    )

    /**
     * Creates a new ExclusiveMaximumValidator.
     *
     * @param typeCode the validator type code
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node containing the exclusive maximum value
     * @param parentSchema the parent schema (optional)
     * @param validationContext the validation context
     * @throws JsonSchemaException if the schema node is not a number
     */
    public init( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(errorMessageType, VALIDATOR_KEYWORD, schemaLocation, evaluationPath, schemaNode, parentSchema,
            validationContext)
        if (!schemaNode.isJsNumber()) {
            throw JsonSchemaException("exclusiveMaximum value is not a number")
        }
    }

    protected func thresholdPredicate(ordering: Ordering): Bool {
        return ordering == Ordering.EQ || ordering == Ordering.GT
    }
}
