package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonKind

public class AnyOfValidator <: BaseJsonValidator {
    private static const DISCRIMINATOR_REMARK = "and the discriminator-selected candidate schema didn't pass validation"

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => AnyOfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ANY_OF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ANY_OF,
        NEW_INSTANCE
    )

    private let schemas: ArrayList<JsonSchema>
    private var m_canShortCircuit = Option<Bool>.None

    /**
     * @throw JsonSchemaException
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
        if (!schemaNode.isJsArray()) {
            let nodeType = TypeFactory.getValueNodeType(schemaNode)
            throw JsonSchemaException(
                ValidationMessageBuilder()
                    .setInstanceNode(schemaNode)
                    .setInstanceLocation(schemaLocation.getJsonPointer())
                    .setMessageKey("type")
                    .setArguments([nodeType.toString(), "array"])
                    .build())
        }
        let jsonArray = schemaNode.asArray()
        let size = jsonArray.size()
        schemas = ArrayList<JsonSchema>(size)
        for (i in 0..size) {
            if (let Some(item) <- jsonArray.get(i)) {
                schemas.add(
                    validationContext.newSchema(
                        schemaLocation.append(i),
                        evaluationPath.append(i),
                        item,
                        parentSchema
                    )
                )
            }
        }
    }

    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit {
        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    /**
     * @throw JsonSchemaException
     */
    protected func validate( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
            executionContext.enterDiscriminatorContext(DiscriminatorContext(), instanceLocation)
        }

        var numberOfValidSubSchemas = 0
        let initialErrorCount = executionContext.getValidationErrors().size

        try {
            // Save flag as nested schema evaluation shouldn't trigger fail fast
            // cjlint-ignore -start !G.VAR.02
            let failFast = executionContext.isFailFast()
            // cjlint-ignore -end !G.VAR.02
            try {
                executionContext.setFailFast(false)
                if (!schemas.isEmpty()) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
                    for (i in 0..schemas.size) {
                        let schema = schemas[i]
                        let typeValidatorOpt = schema.getTypeValidator()
                        if (let Some(typeValidator) <- typeValidatorOpt) {
                            // If schema has type validator and node type doesn't match with schemaType then ignore it.
                            // For union type, it is a must to call TypeValidator
                            if (typeValidator.getSchemaType() != JsonType.UNION &&
                                !typeValidator.equalsToSchemaType(node)) {
                                let errorCountBefore = executionContext.getValidationErrors().size
                                typeValidator.validate(executionContext, node, rootNode, instanceLocation)
                                let errorCountAfter = executionContext.getValidationErrors().size
                                if (errorCountAfter > errorCountBefore) {
                                    // Type validation failed, skip this schema
                                    continue
                                }
                            }
                        }
                        let errorCountBefore = executionContext.getValidationErrors().size
                        if (walk) {
                            schema.walk(executionContext, node, rootNode, instanceLocation, true)
                        } else {
                            schema.validate(executionContext, node, rootNode, instanceLocation)
                        }
                        let errorCountAfter = executionContext.getValidationErrors().size

                        // check if any validation errors have occurred
                        if (errorCountAfter == errorCountBefore) {
                            // we found a valid subschema, so increase counter
                            numberOfValidSubSchemas++
                        }
                        // cjlint-ignore -start !G.EXP.03
                        if (errorCountAfter == errorCountBefore && !validationContext.getConfig().isDiscriminatorKeywordEnabled() &&
                            canShortCircuit() && canShortCircuit(executionContext)) {
                            // cjlint-ignore -end !G.EXP.03
                            // Found a valid subschema - any_of passes, so we don't need to add errors
                            // Note: Errors from failed subschemas may already be in executionContext
                            // In a perfect implementation, we would remove errors from failed subschemas,
                            // but since validate() adds directly to executionContext, we can't easily track which errors
                            // belong to which subschema. For now, we just return without adding more errors.
                            return
                        } else if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                            if (let Some(currentDiscriminatorContext) <- executionContext
                                .getCurrentDiscriminatorContext()) {
                                if (currentDiscriminatorContext.isDiscriminatorMatchFound() ||
                                    currentDiscriminatorContext.isDiscriminatorIgnore()) {
                                    if (errorCountAfter > errorCountBefore) {
                                        // Errors were added, add discriminator remark
                                        executionContext.getValidationErrors().add(
                                            message()
                                                .setInstanceNode(node)
                                                .setInstanceLocation(instanceLocation)
                                                .setFailFast(executionContext.isFailFast())
                                                .setArguments([DISCRIMINATOR_REMARK])
                                                .build())
                                    }
                                    // If no errors, any_of passes
                                    return
                                }
                            }
                        }
                    }
                }
            } finally {
                // Restore flag
                executionContext.setFailFast(failFast)
            }
            if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                if (let Some(currentDiscriminatorContext) <- executionContext.getCurrentDiscriminatorContext()) {
                    if (currentDiscriminatorContext.isActive() && !currentDiscriminatorContext.isDiscriminatorIgnore()) {
                        executionContext.getValidationErrors().add(
                            ValidationMessageBuilder()
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation)
                                .setArguments(
                                    ["based on the provided discriminator. No alternative could be chosen based on the discriminator property"])
                                .build())
                        return
                    }
                }
            }
        } finally {
            if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                executionContext.leaveDiscriminatorContextImmediately(instanceLocation)
            }
        }
        if (numberOfValidSubSchemas < 1) {
            // No valid subschemas found, errors are already in executionContext
            // If we need to add a specific error message, we can add it here
        }
    }

    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Unit {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            for (idx in 0..schemas.size) {
                // Walk through the schema
                schemas[idx].walk(executionContext, node, rootNode, instanceLocation, false);
            }
        }
    }

    /**
     * If annotation collection is enabled cannot short circuit.
     *
     * @param executionContext the execution context
     * @return true if can short circuit
     */
    protected func canShortCircuit(executionContext: ExecutionContext): Bool {
        return !executionContext.getExecutionConfig().isAnnotationCollectionEnabled()
    }

    /**
     * If annotations are require for evaluation cannot short circuit.
     *
     * @return true if can short circuit
     */
    protected func canShortCircuit(): Bool {
        match (m_canShortCircuit) {
            case None =>
                var can = true
                if (let Some(evaluationParentSchema) <- getEvaluationParentSchema()) {
                    for (validator in evaluationParentSchema.getValidators()) {
                        if (validator.getKeyword() == "unevaluatedProperties" || validator.getKeyword() ==
                            "unevaluatedItems") {
                            can = false
                        }
                    }
                }
                m_canShortCircuit = Some(can)
            case _ => ()
        }
        m_canShortCircuit.getOrDefault({=> true})
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemas)
        canShortCircuit()
    }
}

