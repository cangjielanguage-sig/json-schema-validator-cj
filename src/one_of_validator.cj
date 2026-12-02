package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonKind
import stdxlocal.StringCacheManager

public class OneOfValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => OneOfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ONE_OF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ONE_OF,
        NEW_INSTANCE
    )

    private let schemas: ArrayList<JsonSchema>
    private let jsonArray: JsonArray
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
        jsonArray = schemaNode.asArray()
        let size = jsonArray.size()
        schemas = ArrayList<JsonSchema>(size)
        for (i in 0..size) {
            match (jsonArray.get(i)) {
                case Option<JsonValue>.Some(childNode: JsonValue) => schemas.add(
                    validationContext.newSchema(schemaLocation.append(i), evaluationPath.append(i), childNode,
                        parentSchema))
                case _ => throw JsonSchemaException("Required JsonValue for index ${i} does not exits")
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
    // cjlint-ignore -start !G.FUN.01 The function is recommended to have no more than 50 lines of code.
    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        var numberOfValidSchema: Int64 = 0
        // cjlint-ignore -start !G.VAR.02
        var index: Int64 = 0
        var errors: ?LazyHashSet<ValidationMessage> = Option<LazyHashSet<ValidationMessage>>.None
        var childErrors: ?LazyHashSet<ValidationMessage> = Option<LazyHashSet<ValidationMessage>>.None
        var indexes: ?ArrayList<String> = Option<ArrayList<String>>.None

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        var failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02

        try {
            var discriminatorValidatorOpt = Option<DiscriminatorValidator>.None
            if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                let discriminatorContext = DiscriminatorContext()
                executionContext.enterDiscriminatorContext(discriminatorContext, instanceLocation)

                // check if discriminator present
                if (let Some(ps) <- getParentSchema()) {
                    let jvOpt: Option<JsonValidator> = ps
                        .getValidators()
                        .iterator()
                        .filter({v => v.getKeyword() == "discriminator"})
                        .first()
                    if (let Some(jv) <- jvOpt) {
                        discriminatorValidatorOpt = jv as DiscriminatorValidator
                        if (let Some(discriminatorValidator) <- discriminatorValidatorOpt) {
                            // this is just to make the discriminator context active
                            discriminatorContext.registerDiscriminator(discriminatorValidator.getSchemaLocation(),
                                discriminatorValidator.getSchemaNode().asObject())
                        }
                    }
                }
            }
            executionContext.setFailFast(false)
            if (!schemas.isEmpty()) {
                let newContext = executionContext.copy()
                for (i in 0..schemas.size) {
                    let schema = schemas[i]
                    if (walk) {
                        schema.walk(newContext, node, rootNode, instanceLocation, true)
                    } else {
                        schema.validate(newContext, node, rootNode, instanceLocation)
                    }
                    let schemaErrors = newContext.getValidationErrors()
                    if (newContext.hasNoErrors()) {
                        numberOfValidSchema++
                        if (indexes.isNone()) {
                            indexes = ArrayList<String>()
                        }
                        indexes?.add(index.toString())
                    }

                    // cjlint-ignore -start !G.EXP.03
                    if (numberOfValidSchema > 1 && canShortCircuit()) {
                        // cjlint-ignore -end !G.EXP.03
                        // short-circuit
                        // note that the short circuit means that only 2 valid schemas are reported even if could be more
                        break
                    }

                    if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                        // The discriminator will cause all messages other than the one with the
                        // matching discriminator to be discarded. Note that the discriminator cannot
                        // affect the actual validation result.
                        // cjlint-ignore -start !G.VAR.02
                        if (let Some(discriminator) <- discriminatorValidatorOpt &&
                            // cjlint-ignore -end !G.VAR.02
                            !discriminator.getPropertyName().isEmpty()) {
                            if (let Some(dpv) <- node.tryStringField(
                                StringCacheManager.intern(discriminator.getPropertyName()))) {
                                // cjlint-ignore -start !G.VAR.02
                                let discriminatorPropertyValue: String = discriminator.getMapping().get(dpv) ?? dpv
                                // cjlint-ignore -end !G.VAR.02
                                if (let Some(refNodeValue) <- schema.getSchemaNode().tryStringField(SCHEMA_REF_WRAPPER)) {
                                    if ((refNodeValue == discriminatorPropertyValue || refNodeValue.endsWith(
                                        "/" + discriminatorPropertyValue)) && let Some(currentDiscriminatorContext) <- executionContext
                                        .getCurrentDiscriminatorContext()) {
                                        currentDiscriminatorContext.markMatch()
                                    }
                                }
                            } else if (let Some(currentDiscriminatorContext) <- executionContext
                                .getCurrentDiscriminatorContext()) {
                                // Condition was relaxed to not cause an assertion due to missing discriminator property value.
                                // Also see BaseJsonValidator#checkDiscriminatorMatch
                                currentDiscriminatorContext.markIgnore()
                            }
                        }
                        if (let Some(currentDiscriminatorContext) <- executionContext.getCurrentDiscriminatorContext()) {
                            if (currentDiscriminatorContext.isDiscriminatorMatchFound() && childErrors.isNone()) {
                                // Note that the match is set if found and not reset so checking if childErrors
                                // found is empty triggers on the correct schema
                                childErrors = LazyHashSet<ValidationMessage>()
                                if (schemaErrors.size > 0) {
                                    childErrors?.add(all: schemaErrors)
                                }
                            } else if (currentDiscriminatorContext.isDiscriminatorIgnore() ||
                                !currentDiscriminatorContext.isActive()) {
                                // This is the normal handling when discriminators aren't enabled
                                if (childErrors.isNone()) {
                                    childErrors = LazyHashSet<ValidationMessage>()
                                }
                                if (schemaErrors.size > 0) {
                                    childErrors?.add(all: schemaErrors)
                                }
                            }
                        }
                    } else if (!schemaErrors.isEmpty() && reportChildErrors(executionContext)) {
                        // This is the normal handling when discriminators aren't enabled
                        if (schemaErrors.size > 0) {
                            if (childErrors.isNone()) {
                                childErrors = LazyHashSet<ValidationMessage>()
                            }
                            childErrors?.add(all: schemaErrors)
                        }
                    }
                    index++
                    newContext.getValidationErrors().clear()
                }
                executionContext.restoreState(newContext)
            }
            // cjlint-ignore -start !G.VAR.02
            if (validationContext.getConfig().isDiscriminatorKeywordEnabled() && let Some(currentDiscriminatorContext) <- executionContext
                // cjlint-ignore -end !G.VAR.02
                .getCurrentDiscriminatorContext() && (discriminatorValidatorOpt.isSome() ||
                currentDiscriminatorContext.isActive()) && !currentDiscriminatorContext.isDiscriminatorMatchFound() &&
                !currentDiscriminatorContext.isDiscriminatorIgnore()) {
                errors = LazyHashSet<ValidationMessage>(
                    [message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        // 上游此分支用 message() 工厂：默认 messageKey=oneOf，
                        // 模板 "{0}: must be valid to one and only one schema, but {1} are valid" 渲染完整文案（RC12）；
                        // 此前裸 ValidationMessageBuilder 无 key 导致空文案
                        .setArguments(
                            ["based on the provided discriminator. No alternative could be chosen based on the discriminator property"])
                        .build()])
            }
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)

            if (validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                executionContext.leaveDiscriminatorContextImmediately(instanceLocation)
            }
        }

        // ensure there is always an "OneOf" error reported if number of valid schemas
        // is not equal to 1.
        // errors will only not be null in the discriminator case where no match is found
        if (numberOfValidSchema != 1 && errors.isNone()) {
            let validationMessage = message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .setMessageKey(if (numberOfValidSchema > 1) {
                    "oneOf.indexes"
                } else {
                    "oneOf"
                })
                .setArguments(
                    [numberOfValidSchema.toString(), if (numberOfValidSchema > 1 && let Some(indexes) <- indexes) {
                        String.join(indexes.toArray(), delimiter: ", ")
                    } else {
                        String.empty
                    }])
                .build()
            executionContext.getValidationErrors().add(validationMessage)
            if (let Some(childErrors) <- childErrors && !childErrors.isEmpty()) { // cjlint-ignore !G.EXP.03
                executionContext.getValidationErrors().add(all: childErrors)
            }
        } else if (let Some(errors) <- errors && !errors.isEmpty()) { // cjlint-ignore !G.EXP.03
            executionContext.getValidationErrors().add(all: errors)
        }
    }
    // cjlint-ignore -end !G.FUN.01 The function 'validate' is recommended to have no more than 50 lines of code.

    /**
     * Determines if child errors should be reported.
     *
     * @param executionContext the execution context
     * @return true if child errors should be reported
     */
    protected func reportChildErrors(executionContext: ExecutionContext): Bool {
        // check the original flag if it's going to fail fast anyway
        // no point aggregating all the errors
        return !executionContext.getExecutionConfig().isFailFast()
    }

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

    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Unit {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            for (schema in schemas) {
                // Walk through the schema
                schema.walk(executionContext, node, rootNode, instanceLocation, false);
            }
        }
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemas)
        canShortCircuit()
    }
}
