package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue

/**
 * Represents a keyword.
 */
public interface Keyword <: Hashable & Equatable<Keyword> & ToString {
    /**
     * Gets the keyword value.
     *
     * @return the keyword value
     */
    func getValue(): String

    /**
     * Creates a new validator for the keyword.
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
    func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext): ?JsonValidator

    operator func ==(other: Keyword): Bool {
        return getValue() == other.getValue()
    }

    func hashCode(): Int {
        return getValue().hashCode()
    }

    func toString(): String {
        return getValue()
    }
}
