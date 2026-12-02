package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonKind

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

    private var schemas: Array<JsonSchema> = Array<JsonSchema>()
    private var schemasSize: Int = 0
    private var m_canShortCircuit = Option<Bool>.None
    private var isDiscriminatorEnabled: Bool = false
    private var branchContext: ?ExecutionContext = None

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
        let schemaList = ArrayList<JsonSchema>(size)
        for (i in 0..size) {
            if (let Some(item) <- jsonArray.get(i)) {
                schemaList.add(
                    validationContext.newSchema(
                        schemaLocation.append(i),
                        evaluationPath.append(i),
                        item,
                        parentSchema
                    )
                )
            }
        }
        schemas = schemaList.toArray()
        schemasSize = schemas.size
        isDiscriminatorEnabled = validationContext.getConfig().isDiscriminatorKeywordEnabled()
    }

    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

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
        if (schemasSize == 0) {
            return
        }

        if (!isDiscriminatorEnabled) {
            validateNoDiscriminator(executionContext, node, rootNode, instanceLocation, walk)
        } else {
            validateWithDiscriminator(executionContext, node, rootNode, instanceLocation, walk)
        }
    }

    // cjlint-ignore -start !G.FUN.01
    private func validateNoDiscriminator(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        var allErrors: ?Set<ValidationMessage> = Option.None
        var numberOfValidSubSchemas = 0

        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            let newContext = getOrCreateBranchContext(executionContext)
            for (i in 0..schemasSize) {
                let schema = schemas[i]
                let typeValidatorOpt = schema.getTypeValidator()
                if (let Some(typeValidator) <- typeValidatorOpt) {
                    if (typeValidator.getSchemaType() != JsonType.UNION && !typeValidator.equalsToSchemaType(node)) {
                        typeValidator.validate(newContext, node, rootNode, instanceLocation)
                        if (newContext.hasErrors()) {
                            if (allErrors.isNone()) {
                                allErrors = LazyHashSet<ValidationMessage>()
                            }
                            allErrors?.add(all: newContext.getValidationErrors())
                            newContext.getValidationErrors().clear()
                        }
                        continue
                    }
                }

                if (walk) {
                    schema.walk(newContext, node, rootNode, instanceLocation, true)
                } else {
                    schema.validate(newContext, node, rootNode, instanceLocation)
                }
                if (newContext.hasNoErrors()) {
                    numberOfValidSubSchemas++
                    if (canShortCircuit() && canShortCircuit(executionContext)) {
                        return
                    }
                } else {
                    if (allErrors.isNone()) {
                        allErrors = LazyHashSet<ValidationMessage>()
                    }
                    allErrors?.add(all: newContext.getValidationErrors())
                }
                newContext.getValidationErrors().clear()
            }
            executionContext.restoreState(newContext)
        } finally {
            executionContext.setFailFast(failFast)
        }
        if (numberOfValidSubSchemas >= 1) {
            return
        }
        if (let Some(errors) <- allErrors && !errors.isEmpty()) {
            executionContext.getValidationErrors().add(all: errors)
        }
    }
    // cjlint-ignore -end !G.FUN.01

    // cjlint-ignore -start !G.FUN.01
    private func validateWithDiscriminator(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        executionContext.enterDiscriminatorContext(DiscriminatorContext(), instanceLocation)

        var allErrors: ?Set<ValidationMessage> = Option.None
        var numberOfValidSubSchemas = 0

        try {
            // cjlint-ignore -start !G.VAR.02
            let failFast = executionContext.isFailFast()
            // cjlint-ignore -end !G.VAR.02
            try {
                executionContext.setFailFast(false)
                let newContext = getOrCreateBranchContext(executionContext)
                for (i in 0..schemasSize) {
                    let schema = schemas[i]
                    let typeValidatorOpt = schema.getTypeValidator()
                    if (let Some(typeValidator) <- typeValidatorOpt) {
                        if (typeValidator.getSchemaType() != JsonType.UNION && !typeValidator.equalsToSchemaType(node)) {
                            typeValidator.validate(newContext, node, rootNode, instanceLocation)
                            if (newContext.hasErrors()) {
                                if (allErrors.isNone()) {
                                    allErrors = LazyHashSet<ValidationMessage>()
                                }
                                allErrors?.add(all: newContext.getValidationErrors())
                                newContext.getValidationErrors().clear()
                            }
                            continue
                        }
                    }

                    if (walk) {
                        schema.walk(newContext, node, rootNode, instanceLocation, true)
                    } else {
                        schema.validate(newContext, node, rootNode, instanceLocation)
                    }
                    let hasWalkErrors = newContext.hasErrors()
                    if (!hasWalkErrors) {
                        numberOfValidSubSchemas++
                    }
                    if (let Some(currentDiscriminatorContext) <- executionContext.getCurrentDiscriminatorContext()) {
                        if (currentDiscriminatorContext.isDiscriminatorMatchFound() ||
                            currentDiscriminatorContext.isDiscriminatorIgnore()) {
                            if (hasWalkErrors) {
                                if (allErrors.isNone()) {
                                    allErrors = LazyHashSet<ValidationMessage>()
                                }
                                allErrors?.add(
                                    message()
                                        .setInstanceNode(node)
                                        .setInstanceLocation(instanceLocation)
                                        .setFailFast(executionContext.isFailFast())
                                        .setArguments([DISCRIMINATOR_REMARK])
                                        .build())
                                executionContext.getValidationErrors().add(all: newContext.getValidationErrors())
                            } else {
                                allErrors = Option.None
                            }
                            return
                        }
                    }
                    if (hasWalkErrors) {
                        if (allErrors.isNone()) {
                            allErrors = LazyHashSet<ValidationMessage>()
                        }
                        allErrors?.add(all: newContext.getValidationErrors())
                    }
                    newContext.getValidationErrors().clear()
                }
                executionContext.restoreState(newContext)
            } finally {
                executionContext.setFailFast(failFast)
            }
            if (let Some(currentDiscriminatorContext) <- executionContext.getCurrentDiscriminatorContext()) {
                if (currentDiscriminatorContext.isActive() && !currentDiscriminatorContext.isDiscriminatorIgnore()) {
                    executionContext
                        .getValidationErrors()
                        .add(
                            ValidationMessageBuilder()
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation)
                                .setArguments(
                                    ["based on the provided discriminator. No alternative could be chosen based on the discriminator property"])
                                .build())
                    return
                }
            }
        } finally {
            executionContext.leaveDiscriminatorContextImmediately(instanceLocation)
        }
        if (numberOfValidSubSchemas >= 1) {
            return
        }
        if (let Some(errors) <- allErrors && !errors.isEmpty()) {
            executionContext.getValidationErrors().add(all: errors)
        }
    }
    // cjlint-ignore -end !G.FUN.01

    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Unit {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            for (idx in 0..schemasSize) {
                schemas[idx].walk(executionContext, node, rootNode, instanceLocation, false)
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

    private func getOrCreateBranchContext(source: ExecutionContext): ExecutionContext {
        if (let Some(ctx) <- branchContext) {
            ctx.resetFrom(source)
            return ctx
        }
        let ctx = source.copy()
        branchContext = ctx
        return ctx
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemas)
        canShortCircuit()
    }
}
