package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonArray
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonKind

public class OneOfValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => OneOfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ONE_OF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ONE_OF,
        newInstance
    )

    private let schemas: ArrayList<JsonSchema>
    private let jsonArray: JsonArray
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
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, validatorKeyword,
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
            let jsonValueOpt = jsonArray.get(i)
            match (jsonValueOpt) {
                case Option<JsonValue>.None => throw JsonSchemaException(
                    "Required JsonValue for index ${i} does not exits")
                case Option<JsonValue>.Some(jv: JsonValue) => schemas.add(
                    validationContext.newSchema(schemaLocation.append(i), evaluationPath.append(i), jv, parentSchema))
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
        var numberOfValidSchema: Int64 = 0
        var index: Int64 = 0
        let errors = HashSet<ValidationMessage>()
        let childErrors = HashSet<ValidationMessage>()
        let indexes = ArrayList<String>()

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        var failFast = executionContext.isFailFast()

        try {
            var discriminatorValidatorOpt = Option<DiscriminatorValidator>.None
            if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                let discriminatorContext = DiscriminatorContext()
                executionContext.enterDiscriminatorContext(discriminatorContext, instanceLocation)

                // check if discriminator present
                if (let Some(ps) <- this.getParentSchema()) {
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
            for (schema in this.schemas) {
                let schemaErrors = HashSet<ValidationMessage>()
                if (walk) {
                    schemaErrors.add(all: schema.walk(executionContext, node, rootNode, instanceLocation, true))
                } else {
                    schemaErrors.add(all: schema.validate(executionContext, node, rootNode, instanceLocation))
                }

                // check if any validation errors have occurred
                if (schemaErrors.isEmpty()) {
                    numberOfValidSchema++
                    indexes.add(index.toString())
                }

                // cjlint-ignore -start !G.EXP.03
                if (numberOfValidSchema > 1 && canShortCircuit()) {
                    // cjlint-ignore -end !G.EXP.03
                    // short-circuit
                    // note that the short circuit means that only 2 valid schemas are reported even if could be more
                    break
                }

                if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                    // The discriminator will cause all messages other than the one with the
                    // matching discriminator to be discarded. Note that the discriminator cannot
                    // affect the actual validation result.
                    if (let Some(discriminator) <- discriminatorValidatorOpt &&
                        !discriminator.getPropertyName().isEmpty()) {
                        if (let Some(dpv) <- node.tryStringField(discriminator.getPropertyName())) {
                            let discriminatorPropertyValue: String = discriminator.getMapping().get(dpv) ?? dpv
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
                        if (currentDiscriminatorContext.isDiscriminatorMatchFound() && !childErrors.isEmpty()) {
                            // Note that the match is set if found and not reset so checking if childErrors
                            // found is null triggers on the correct schema
                            childErrors.clear()
                            childErrors.add(all: schemaErrors)
                        } else if (currentDiscriminatorContext.isDiscriminatorIgnore() ||
                            !currentDiscriminatorContext.isActive()) {
                            // This is the normal handling when discriminators aren't enabled
                            childErrors.add(all: schemaErrors)
                        }
                    }
                } else if (!schemaErrors.isEmpty() && reportChildErrors(executionContext)) {
                    // This is the normal handling when discriminators aren't enabled
                    childErrors.add(all: schemaErrors)
                }
                index++
            }
            if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled() && let Some(currentDiscriminatorContext) <- executionContext
                .getCurrentDiscriminatorContext() && (discriminatorValidatorOpt.isSome() ||
                currentDiscriminatorContext.isActive()) && !currentDiscriminatorContext.isDiscriminatorMatchFound() &&
                !currentDiscriminatorContext.isDiscriminatorIgnore()) {
                errors.clear()
                errors.add(
                    ValidationMessageBuilder()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setArguments(
                            ["based on the provided discriminator. No alternative could be chosen based on the discriminator property"])
                        .build())
            }
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)

            if (this.validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                executionContext.leaveDiscriminatorContextImmediately(instanceLocation)
            }
        }

        // ensure there is always an "OneOf" error reported if number of valid schemas
        // is not equal to 1.
        // errors will only not be null in the discriminator case where no match is found
        if (numberOfValidSchema != 1 && errors.isEmpty()) {
            let secondArg = if (numberOfValidSchema > 1) {
                String.join(indexes.toArray(), delimiter: ", ")
            } else {
                ""
            }
            let validationMessage = message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .setArguments([numberOfValidSchema.toString(), secondArg])
                .build()
            errors.add(validationMessage)
            if (!childErrors.isEmpty()) {
                errors.add(all: childErrors)
            }
        }

        return errors
    }
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.ITF.04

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
        match (this.m_canShortCircuit) {
            case None =>
                var _canShortCircuit = true
                if (let Some(evaluationParentSchema) <- getEvaluationParentSchema()) {
                    for (validator in evaluationParentSchema.getValidators()) {
                        if (validator.getKeyword() == "unevaluatedProperties" || validator.getKeyword() ==
                            "unevaluatedItems") {
                            _canShortCircuit = false
                        }
                    }
                }
                this.m_canShortCircuit = Some(_canShortCircuit)
                return _canShortCircuit

            case Some(canShortCircuitValue) => return canShortCircuitValue
        }
    }

    // cjlint-ignore -start !G.ITF.04
    public func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        if (shouldValidateSchema) {
            return validate(executionContext, node, rootNode, instanceLocation, true)
        }
        for (schema in this.schemas) {
            // Walk through the schema
            schema.walk(executionContext, node, rootNode, instanceLocation, false);
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(this.schemas)
        canShortCircuit()
    }
}
