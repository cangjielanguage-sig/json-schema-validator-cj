package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.core.Ordering

public class MinimumValidator <: BaseNumericCompareValidator {
    private let excludeEqual: Bool

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinimumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MINIMUM),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MINIMUM,
        NEW_INSTANCE
    )
    // cjlint-ignore -start !G.FUN.01
    /**
     * Creates a new MinimumValidator.
     *
     * @param typeCode the validator type code
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node containing the minimum value
     * @param parentSchema the parent schema (optional)
     * @param validationContext the validation context
     * @throws JsonSchemaException if the schema node is not a number
     */
    public init(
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
            throw JsonSchemaException("minimum value is not a number")
        }
        this.excludeEqual = if (let Some(parentSchema) <- parentSchema) {
            parentSchema.getSchemaNode().tryBoolField("exclusiveMinimum") ?? false
        } else {
            false
        }
    }
    // cjlint-ignore -start !G.FUN.01

    protected func thresholdPredicate(ordering: Ordering): Bool {
        return (this.excludeEqual && ordering == Ordering.EQ) || ordering == Ordering.LT
    }
}
