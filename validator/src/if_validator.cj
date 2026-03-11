package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class IfValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let KEYWORDS: Array<FCMPString> = [StringCacheManager.intern("if"), StringCacheManager.intern("then"),
        StringCacheManager.intern("else")]

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => IfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.IF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.IF,
        NEW_INSTANCE
    )
    private let ifSchema: JsonSchema
    private let thenSchema: ?JsonSchema
    private let elseSchema: ?JsonSchema

    /**
     * @throws JsonSchemaException when required 'if' subschema is missing in parent schema
     */
    // cjlint-ignore -start !G.FUN.01 The function is recommended to have no more than 50 lines of code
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

        var foundIfSchema: ?JsonSchema = Option.None
        var foundThenSchema: ?JsonSchema = Option.None
        var foundElseSchema: ?JsonSchema = Option.None

        if (let Some(parent) <- parentSchema) {
            let parentSchemaNode = parent.getSchemaNode()
            if (parentSchemaNode.isJsObject()) {
                let parentObject = parentSchemaNode.asObject() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.

                if (!KEYWORDS.isEmpty()) {
                    for (i in 0..KEYWORDS.size) {
                        let keyword = KEYWORDS[i] //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
                        if (let Some(node) <- parentObject.get(keyword)) {
                            let schemaLocationOfSchema = parent
                                .getSchemaLocation()
                                .append(StringCacheManager.intern(keyword.value))
                            let evaluationPathOfSchema = parent
                                .getEvaluationPath()
                                .append(StringCacheManager.intern(keyword.value))

                            if (keyword.value == "if") {
                                foundIfSchema = validationContext.newSchema(
                                    schemaLocationOfSchema,
                                    evaluationPathOfSchema,
                                    node,
                                    parent
                                )
                            } else if (keyword.value == "then") {
                                foundThenSchema = validationContext.newSchema(
                                    schemaLocationOfSchema,
                                    evaluationPathOfSchema,
                                    node,
                                    parent
                                )
                            } else if (keyword.value == "else") {
                                foundElseSchema = validationContext.newSchema(
                                    schemaLocationOfSchema,
                                    evaluationPathOfSchema,
                                    node,
                                    parent
                                )
                            }
                        }
                    }
                }
            }
        }

        ifSchema = foundIfSchema.getOrDefault({=> throw JsonSchemaException("if schema is required")})
        thenSchema = foundThenSchema
        elseSchema = foundElseSchema

        // LOGGER.debug(
        //     "Loaded IfThenElseValidator with if=${ifSchema.toString()}, then=${thenSchema?.toString() ?? String.empty}, else=${elseSchema?.toString() ?? String.empty}",
        //     [])
    }
    // cjlint-ignore -end !G.FUN.01 The function is recommended to have no more than 50 lines of code

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        var ifConditionPassed = false

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            let newContext = executionContext.copy()
            ifSchema.validate(newContext, node, rootNode, instanceLocation)
            executionContext.restoreState(newContext)
            ifConditionPassed = newContext.getValidationErrors().isEmpty()
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)
        }

        if (ifConditionPassed && let Some(thenSchema) <- thenSchema) {
            thenSchema.validate(executionContext, node, rootNode, instanceLocation)
        } else if (!ifConditionPassed && let Some(elseSchema) <- elseSchema) {
            elseSchema.validate(executionContext, node, rootNode, instanceLocation)
        }
    }

    public override func preloadJsonSchema(): Unit {
        ifSchema.initializeValidators()

        if (let Some(thenSch) <- thenSchema) {
            thenSch.initializeValidators()
        }

        if (let Some(elseSch) <- elseSchema) {
            elseSch.initializeValidators()
        }
    }

    public override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        let checkCondition = !refEq(node, NULL_NODE) && shouldValidateSchema
        var ifConditionPassed = false

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            let newContext = executionContext.copy()
            ifSchema.walk(newContext, node, rootNode, instanceLocation, shouldValidateSchema)
            executionContext.restoreState(newContext)
            ifConditionPassed = newContext.getValidationErrors().isEmpty()
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)
        }

        if (!checkCondition) {
            if (let Some(thenSch) <- thenSchema) {
                thenSch.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
            }
            if (let Some(elseSch) <- elseSchema) {
                elseSch.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
            }
        } else {
            if (let Some(thenSch) <- thenSchema && ifConditionPassed) {
                thenSch.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
            } else if (let Some(elseSch) <- elseSchema && !ifConditionPassed) {
                elseSch.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
            }
        }
    }
}
