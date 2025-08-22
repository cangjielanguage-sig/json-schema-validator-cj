package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import stdx.encoding.json.JsonValue

public class NotValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => NotValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.NOT),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.NOT,
        NEW_INSTANCE
    )
    private let schema: JsonSchema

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
        this.schema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
    }
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        return validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        var errors: Set<ValidationMessage> = HashSet<ValidationMessage>()
        logDebug(executionContext, node, rootNode, instanceLocation)

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            errors = if (!walk) {
                schema.validate(executionContext, node, rootNode, instanceLocation)
            } else {
                schema.walk(executionContext, node, rootNode, instanceLocation, true)
            }
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)
        }

        if (errors.isEmpty()) {
            // If nested schema is valid, NOT validator should fail
            return HashSet<ValidationMessage>(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setFailFast(executionContext.isFailFast())
                    .setArguments(this.schema.toString())
                    .build())
        }

        // If nested schema has errors, NOT validator succeeds
        return HashSet<ValidationMessage>()
    }

    public func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            return validate(executionContext, node, rootNode, instanceLocation, true)
        }

        return schema.walk(executionContext, node, rootNode, instanceLocation, false)
    }
    // cjlint-ignore -end !G.ITF.04

    public func preloadJsonSchema(): Unit {
        schema.initializeValidators()
    }
}
