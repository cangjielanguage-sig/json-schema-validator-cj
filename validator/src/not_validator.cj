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
    public static var validateCounter: Int64 = 0
    private let schema: JsonSchema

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

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            let newContext = executionContext.copy()
            if (!walk) {
                schema.validate(newContext, node, rootNode, instanceLocation)
            } else {
                schema.walk(newContext, node, rootNode, instanceLocation, true)
            }
            executionContext.restoreState(newContext)
            let errors = newContext.getValidationErrors()
            if (errors.isEmpty()) {
                // If nested schema is valid (no errors added), NOT validator should fail
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments(this.schema.toString())
                            .build())
            }
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)
        }
        // If nested schema has errors, NOT validator succeeds (errors already in executionContext)
    }

    public func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            schema.walk(executionContext, node, rootNode, instanceLocation, false)
        }
    }

    public func preloadJsonSchema(): Unit {
        schema.initializeValidators()
    }
}
