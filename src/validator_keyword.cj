package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue

/**
 * A keyword implementation that holds validation-related context information.
 * This class implements the Keyword interface and provides access to schema location,
 * evaluation path, schema node, parent schema, and validation context.
 */
public class ValidatorKeyword <: Keyword {
    private let value: String
    private let validatorFactory: ValidatorFactory

    /**
     * Creates a new ValidatorKeyword with the specified parameters.
     *
     * @param value the keyword value
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema (optional)
     * @param validationContext the validation context
     */
    public init(
        value: String,
        validatorFactory: ValidatorFactory
    ) {
        this.value = value
        this.validatorFactory = validatorFactory
    }

    /**
     * Gets the keyword value.
     *
     * @return the keyword value
     */
    public override func getValue(): String {
        return this.value
    }

    /**
     * Creates a new validator for the keyword.
     * This implementation delegates to the validation context to create the appropriate validator.
     *
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node
     * @param parentSchema the parent schema
     * @param validationContext the validation context
     * @return the validation
     * @throws JsonSchemaException the exception
     * @throws Exception the exception
     */
    public override func newValidator(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ): ?JsonValidator {
        return validatorFactory(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext)
    }
}
