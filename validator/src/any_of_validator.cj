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

    // cjlint-ignore -start !G.FUN.02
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
            let nodeType = TypeFactory.getValueNodeType(schemaNode, validationContext.getConfig())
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
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.ITF.04
    public func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return validate(executionContext, node, rootNode, instanceLocation, false)
    }
    // cjlint-ignore -end !G.ITF.04

    /**
     * @throw JsonSchemaException
     */
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.ITF.04
    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
            executionContext.enterDiscriminatorContext(DiscriminatorContext(), instanceLocation)
        }

        var allErrors: ?HashSet<ValidationMessage> = Option.None
        var numberOfValidSubSchemas = 0

        try {
            // Save flag as nested schema evaluation shouldn't trigger fail fast
            // cjlint-ignore -start !G.VAR.02
            let failFast = executionContext.isFailFast()
            // cjlint-ignore -end !G.VAR.02
            try {
                executionContext.setFailFast(false)
                if (!schemas.isEmpty()) {
                    for (i in 0..schemas.size) {
                        let schema = schemas[i]
                        let typeValidatorOpt = schema.getTypeValidator()
                        if (let Some(typeValidator) <- typeValidatorOpt) {
                            // If schema has type validator and node type doesn't match with schemaType then ignore it.
                            // For union type, it is a must to call TypeValidator
                            if (typeValidator.getSchemaType() != JsonType.UNION &&
                                !typeValidator.equalsToSchemaType(node)) {
                                let result = typeValidator.validate(executionContext, node, rootNode, instanceLocation)
                                if (!result.isEmpty()) {
                                    if (allErrors.isNone()) {
                                        allErrors = HashSet<ValidationMessage>()
                                    }
                                    allErrors?.add(all: result)
                                }
                                continue
                            }
                        }
                        let walkErrors = HashSet<ValidationMessage>()
                        if (walk) {
                            let results = schema.walk(executionContext, node, rootNode, instanceLocation, true)
                            if (!results.isEmpty()) {
                                walkErrors.add(all: results)
                            }
                        } else {
                            let results = schema.validate(executionContext, node, rootNode, instanceLocation)
                            if (!results.isEmpty()) {
                                walkErrors.add(all: results)
                            }
                        }

                        // check if any validation errors have occurred
                        if (walkErrors.isEmpty()) {
                            // we found a valid subschema, so increase counter
                            numberOfValidSubSchemas++
                        }
                        // cjlint-ignore -start !G.EXP.03
                        if (walkErrors.isEmpty() && !validationContext.getConfig().isDiscriminatorKeywordEnabled() &&
                            canShortCircuit() && canShortCircuit(executionContext)) {
                            // cjlint-ignore -end !G.EXP.03
                            // Clear all errors. Note that this is checked in finally.
                            allErrors = Option.None
                            // return empty errors.
                            return walkErrors
                        } else if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                            if (let Some(currentDiscriminatorContext) <- executionContext
                                .getCurrentDiscriminatorContext()) {
                                if (currentDiscriminatorContext.isDiscriminatorMatchFound() ||
                                    currentDiscriminatorContext.isDiscriminatorIgnore()) {
                                    if (!walkErrors.isEmpty()) {
                                        // The following is to match the previous logic adding to all errors
                                        // which is generally discarded as it returns errors but the allErrors
                                        // is getting processed in finally
                                        if (allErrors.isNone()) {
                                            allErrors = HashSet<ValidationMessage>()
                                        }
                                        allErrors?.add(
                                            message()
                                                .setInstanceNode(node)
                                                .setInstanceLocation(instanceLocation)
                                                .setFailFast(executionContext.isFailFast())
                                                .setArguments([DISCRIMINATOR_REMARK])
                                                .build())
                                    } else {
                                        allErrors = Option.None
                                    }
                                    return walkErrors
                                }
                            }
                        }
                        if (allErrors.isNone()) {
                            allErrors = HashSet<ValidationMessage>()
                        }
                        if (!walkErrors.isEmpty()) {
                            allErrors?.add(all: walkErrors)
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
                        return HashSet<ValidationMessage>(
                            [ValidationMessageBuilder()
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation)
                                .setArguments(
                                    ["based on the provided discriminator. No alternative could be chosen based on the discriminator property"])
                                .build()])
                    }
                }
            }
        } finally {
            if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                executionContext.leaveDiscriminatorContextImmediately(instanceLocation)
            }
        }
        if (numberOfValidSubSchemas >= 1) {
            return HashSet<ValidationMessage>()
        }
        allErrors.getOrDefault({=> HashSet<ValidationMessage>()})
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.01

    // cjlint-ignore -start !G.ITF.04
    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            return validate(executionContext, node, rootNode, instanceLocation, true)
        }
        for (schema in schemas) {
            // Walk through the schema
            schema.walk(executionContext, node, rootNode, instanceLocation, false);
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04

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
