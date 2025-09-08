package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonKind

private class OneOfValidatorValidationContext {
    var numberOfValidSchema: Int64 = 0
    var index: Int64 = 0
    var errors: ?HashSet<ValidationMessage> = Option<HashSet<ValidationMessage>>.None
    var childErrors: ?HashSet<ValidationMessage> = Option<HashSet<ValidationMessage>>.None
    var indexes: ?ArrayList<String> = Option<ArrayList<String>>.None
    var discriminatorValidatorOpt: ?DiscriminatorValidator = Option<DiscriminatorValidator>.None
}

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
            let nodeType = TypeFactory.getValueNodeType(schemaNode, validationContext.getConfig())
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
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return validate(executionContext, node, rootNode, instanceLocation, false)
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
    ): Set<ValidationMessage> {
        let context = OneOfValidatorValidationContext()

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/86
        // Cangjie: cjlint generates misleading warning for the variable before the try block
        var failFast = executionContext.isFailFast() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
        try {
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
                        context.discriminatorValidatorOpt = jv as DiscriminatorValidator
                        if (let Some(discriminatorValidator) <- context.discriminatorValidatorOpt) {
                            // this is just to make the discriminator context active
                            discriminatorContext.registerDiscriminator(discriminatorValidator.getSchemaLocation(),
                                discriminatorValidator.getSchemaNode().asObject())
                        }
                    }
                }
            }
            executionContext.setFailFast(false)
            validateSchemas(executionContext, node, rootNode, instanceLocation, walk, context, schemas)

            // cjlint-ignore -start !G.VAR.02
            if (validationContext.getConfig().isDiscriminatorKeywordEnabled() && let Some(currentDiscriminatorContext) <- executionContext
                // cjlint-ignore -end !G.VAR.02
                .getCurrentDiscriminatorContext() && (context.discriminatorValidatorOpt.isSome() ||
                currentDiscriminatorContext.isActive()) && !currentDiscriminatorContext.isDiscriminatorMatchFound() &&
                !currentDiscriminatorContext.isDiscriminatorIgnore()) {
                context.errors = HashSet<ValidationMessage>(
                    [ValidationMessageBuilder()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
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
        if (context.numberOfValidSchema != 1 && context.errors.isNone()) {
            let validationMessage = message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .setMessageKey(if (context.numberOfValidSchema > 1) {
                    "oneOf.indexes"
                } else {
                    "oneOf"
                })
                .setArguments(
                    [context.numberOfValidSchema.toString(),
                        if (context.numberOfValidSchema > 1 && let Some(indexes) <- context.indexes) {
                        String.join(indexes.toArray(), delimiter: ", ")
                    } else {
                        ""
                    }])
                .build()

            context.errors = HashSet<ValidationMessage>([validationMessage])
            if (let Some(childErrors) <- context.childErrors) {
                if (childErrors.size > 0) {
                    context.errors?.add(all: childErrors)
                }
            }
        }

        return context.errors.getOrDefault({=> HashSet<ValidationMessage>()})
    }

    private func validateSchemas( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, walk: Bool, context: OneOfValidatorValidationContext,
        schemas: ArrayList<JsonSchema>): Unit {
        for (schema in schemas) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            var schemaErrors: Set<ValidationMessage> = HashSet<ValidationMessage>()
            if (walk) {
                schemaErrors = schema.walk(executionContext, node, rootNode, instanceLocation, true)
            } else {
                schemaErrors = schema.validate(executionContext, node, rootNode, instanceLocation)
            }

            // check if any validation errors have occurred
            if (schemaErrors.isEmpty()) {
                context.numberOfValidSchema++
                if (context.indexes.isNone()) {
                    context.indexes = ArrayList<String>()
                }
                context.indexes?.add(context.index.toString())
            }

            // cjlint-ignore -start !G.EXP.03
            if (context.numberOfValidSchema > 1 && canShortCircuit()) {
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
                if (let Some(discriminator) <- context.discriminatorValidatorOpt &&
                    // cjlint-ignore -end !G.VAR.02
                    !discriminator.getPropertyName().isEmpty()) {
                    if (let Some(dpv) <- node.tryStringField(discriminator.getPropertyName())) {
                        // cjlint-ignore -start !G.VAR.02
                        let discriminatorPropertyValue: String = discriminator.getMapping().get(dpv) ?? dpv
                        // cjlint-ignore -end !G.VAR.02
                        if (let Some(refNodeValue) <- schema.getSchemaNode().tryStringField("$ref")) {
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
                    if (currentDiscriminatorContext.isDiscriminatorMatchFound() && context.childErrors.isNone()) {
                        // Note that the match is set if found and not reset so checking if childErrors
                        // found is empty triggers on the correct schema
                        context.childErrors = HashSet<ValidationMessage>()
                        if (schemaErrors.size > 0) {
                            context.childErrors?.add(all: schemaErrors)
                        }
                    } else if (currentDiscriminatorContext.isDiscriminatorIgnore() ||
                        !currentDiscriminatorContext.isActive()) {
                        // This is the normal handling when discriminators aren't enabled
                        if (context.childErrors.isNone()) {
                            context.childErrors = HashSet<ValidationMessage>()
                        }
                        if (schemaErrors.size > 0) {
                            context.childErrors?.add(all: schemaErrors)
                        }
                    }
                }
            } else if (!schemaErrors.isEmpty() && reportChildErrors(executionContext)) {
                // This is the normal handling when discriminators aren't enabled
                if (context.childErrors.isNone()) {
                    context.childErrors = HashSet<ValidationMessage>()
                }
                if (schemaErrors.size > 0) {
                    context.childErrors?.add(all: schemaErrors)
                }
            }
            context.index++
        }
    }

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

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemas)
        canShortCircuit()
    }
}
