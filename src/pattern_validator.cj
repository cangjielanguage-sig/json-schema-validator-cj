package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.regex.Regex
import std.regex.RegexFlag

/**
 * Validates that a JSON string value matches a specified regular expression pattern.
 * This validator implements the "pattern" keyword from JSON Schema specification.
 */
public class PatternValidator <: BaseJsonValidator {
    private let pattern: ?String
    private let compiledPattern: ?Regex

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => PatternValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.PATTERN,
        NEW_INSTANCE
    )
    /**
     * Creates a new PatternValidator.
     *
     * @param typeCode the validator type code
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param schemaNode the schema node containing the pattern
     * @param parentSchema the parent schema (optional)
     * @param validationContext the validation context
     * @throws JsonSchemaException if the pattern is invalid or cannot be compiled
     */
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

        this.pattern = schemaNode.tryAsString()
        if (let Some(patternValue) <- this.pattern) {
            try {
                this.compiledPattern = Regex(patternValue, [RegexFlag.Unicode, RegexFlag.MultiLine])
            } catch (e: Exception) {
                throw JsonSchemaException("Failed to compile pattern '" + patternValue + "': " + e.message)
            }
        } else {
            this.compiledPattern = None
        }
    }

    /**
     * Checks if the given string value matches the compiled pattern.
     *
     * @param value the string value to check
     * @return true if the value matches the pattern, false otherwise
     */
    private func matches(value: String): Bool {
        if (let Some(regex) <- this.compiledPattern) {
            return regex.matches(value)
        }
        return false
    }

    /**
     * Validates that the given JSON node matches the pattern.
     * Only string values are validated; other types are ignored.
     *
     * @param executionContext the execution context
     * @param node the JSON node to validate
     * @param rootNode the root JSON node
     * @param instanceLocation the location of the node in the instance document
     * @return a set of validation messages (empty if validation passes)
     * @throws JsonSchemaException when applying pattern fails unexpectedly
     */
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        if (!node.isJsString()) {
            return
        }

        try {
            if (let Some(stringValue) <- node.tryAsString()) {
                if (!matches(stringValue)) {
                    executionContext
                        .getValidationErrors()
                        .add(
                            message()
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation)
                                .setFailFast(executionContext.isFailFast())
                                .setArguments([this.pattern ?? String.empty])
                                .build())
                }
            }
        } catch (e: Exception) {
            throw if (e is JsonSchemaException || e is FailFastAssertionException) {
                e
            } else {
                JsonSchemaException(
                    "Failed to apply pattern '${this.pattern ?? String.empty}' at ${instanceLocation.toString()}: ${e.message}")
            }
        }
    }
}
