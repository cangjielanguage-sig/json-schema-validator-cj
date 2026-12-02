package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

/**
 * Validator for the minContains keyword.
 * This validator extends MinMaxContainsValidator and focuses specifically on minContains validation.
 * It validates that the number of items in an array that match the contains schema is at least the minimum value.
 */
public class MinContainsValidator <: MinMaxContainsValidator {
    public static let NEW_INSTANCE_MIN_CONTAINS: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinContainsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_CONTAINS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD_MIN_CONTAINS: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MIN_CONTAINS,
        NEW_INSTANCE_MIN_CONTAINS
    )

    /**
     * Creates a new MinContainsValidator.
     *
     * @param errorMessageType the error message type
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema (optional)
     * @param validationContext the validation context
     */
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(errorMessageType, VALIDATOR_KEYWORD_MIN_CONTAINS, schemaLocation, evaluationPath, schemaNode, parentSchema,
            validationContext)
    }
}
