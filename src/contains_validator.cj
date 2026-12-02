package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.List
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdxlocal.StringCacheManager

public class ContainsValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()
    private static const CONTAINS_MAX = "contains.max"
    private static const CONTAINS_MIN = "contains.min"

    private let schema: ?JsonSchema
    private let isMinV201909: Bool
    private let min: ?Int64
    private let max: ?Int64
    private var hasUnevaluatedItemsValidatorCached: ?Bool = None

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContainsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONTAINS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONTAINS,
        NEW_INSTANCE
    )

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

        // Draft 6 added the contains keyword but maxContains and minContains first
        // appeared in Draft 2019-09 so the semantics of the validation changes slightly.
        isMinV201909 = if (let Some(spec) <- validationContext.getMetaSchema().getSpecification()) {
            VersionCode.MinV201909.getVersions().contains(spec)
        } else {
            false
        }

        var currentMax: ?Int64 = None
        var currentMin: ?Int64 = None
        var foundSchema: ?JsonSchema = None

        if (schemaNode.isJsObject() || schemaNode.isJsBool()) {
            foundSchema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)

            if (let Some(parentSchema) <- parentSchema) {
                let parentSchemaNode = parentSchema.getSchemaNode()
                if (parentSchemaNode.isJsObject()) {
                    // Check for maxContains
                    let maxNode = parentSchemaNode.tryCastNumericAsIntField(
                        ValidatorTypeCodeValues.MAX_CONTAINS_WRAPPER)
                    if (let Some(maxValue) <- maxNode) {
                        currentMax = maxValue
                    }

                    // Check for minContains  
                    let minNode = parentSchemaNode.tryCastNumericAsIntField(
                        ValidatorTypeCodeValues.MIN_CONTAINS_WRAPPER)
                    if (let Some(minValue) <- minNode) {
                        currentMin = minValue
                    }
                }
            }
        }

        schema = foundSchema
        max = currentMax
        min = currentMin

        // LOGGER.debug(
        //     "Loaded ContainsValidator with schema=${schema?.toString() ?? "null"}, min=${min?.toString() ?? "null"}, max=${max?.toString() ?? "null"}",
        //     [])
    }

    public func validate( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // ignores non-arrays
        var actual = 0
        var nodeArrayIndex = 0
        let indexes = ArrayList<Int64>() // for the annotation

        // cjlint-ignore -start !G.VAR.02
        if (let Some(schema) <- schema && node.isJsArray()) {
            // cjlint-ignore -end !G.VAR.02

            // Save flag as nested schema evaluation shouldn't trigger fail fast
            // cjlint-ignore -start !G.VAR.02
            let failFast = executionContext.isFailFast()
            // cjlint-ignore -end !G.VAR.02
            try {
                let nodeArray = node.asArray()
                nodeArrayIndex = nodeArray.size()
                executionContext.setFailFast(false)
                let newContext = executionContext.copy()
                // cjlint-ignore -start !G.VAR.02
                for (i in 0..nodeArray.size()) {
                    // cjlint-ignore -end !G.VAR.02
                    if (let Some(iNode) <- nodeArray.get(i)) {
                        let path = instanceLocation.append(StringCacheManager.intern(i.toString()))
                        schema.validate(newContext, iNode, rootNode, path)
                        if (newContext.hasNoErrors()) {
                            actual++
                            indexes.add(i)
                        } else {
                            newContext.getValidationErrors().clear()
                        }
                    }
                }
                executionContext.restoreState(newContext)
            } finally {
                // Restore flag
                executionContext.setFailFast(failFast)
            }

            var m = 1 // default to 1 if "min" not specified
            if (let Some(minValue) <- min) {
                m = minValue
            }
            if (actual < m) {
                executionContext
                    .getValidationErrors()
                    .add(
                        all: boundsViolated(if (isMinV201909) {
                            ValidatorTypeCodeValues.MIN_CONTAINS
                        } else {
                            ValidatorTypeCodeValues.CONTAINS
                        }, executionContext.isFailFast(), node, instanceLocation, m))
            }

            // cjlint-ignore -start !G.VAR.02
            if (let Some(maxValue) <- max && actual > maxValue) {
                // cjlint-ignore -end !G.VAR.02
                executionContext
                    .getValidationErrors()
                    .add(
                        all: boundsViolated(if (isMinV201909) {
                            ValidatorTypeCodeValues.MAX_CONTAINS
                        } else {
                            ValidatorTypeCodeValues.CONTAINS
                        }, executionContext.isFailFast(), node, instanceLocation, maxValue))
            }
        }

        // cjlint-ignore -start !G.VAR.02
        let shouldCollectAnnotations = collectAnnotations()
        // cjlint-ignore -end !G.VAR.02
        if (let Some(schema) <- schema) {
            // This keyword produces an annotation value which is an array of the indexes to
            // which this keyword validates successfully when applying its subschema, in
            // ascending order. The value MAY be a boolean "true" if the subschema validates
            // successfully when applied to every index of the instance. The annotation MUST
            // be present if the instance array to which this keyword's schema applies is
            // empty.

            if (shouldCollectAnnotations || collectAnnotations(executionContext, "contains")) {
                if (actual == nodeArrayIndex) {
                    // evaluated all
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                    }
                } else {
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setValue(JsonNodeAnnotationValue.ValueOfArrayListOfInt(indexes))
                    }
                }
            }

            // Add minContains and maxContains annotations
            // cjlint-ignore -start !G.VAR.02
            if (let Some(minValue) <- min) {
                // cjlint-ignore -end !G.VAR.02
                let minContainsKeyword = "minContains"
                if (shouldCollectAnnotations || collectAnnotations(executionContext, minContainsKeyword)) {
                    // Omitted keywords MUST NOT produce annotation results. However, as described
                    // in the section for contains, the absence of this keyword's annotation causes
                    // contains to assume a minimum value of 1.
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setEvaluationPath(evaluationPath.append(MIN_CONTAINS_WRAPPER))
                            .setSchemaLocation(schemaLocation.append(MIN_CONTAINS_WRAPPER))
                            .setKeyword(minContainsKeyword)
                            .setValue(JsonNodeAnnotationValue.ValueOfInt(minValue))
                    }
                }
            }

            // cjlint-ignore -start !G.VAR.02
            if (let Some(maxValue) <- max) {
                // cjlint-ignore -end !G.VAR.02
                let maxContainsKeyword = "maxContains"
                if (shouldCollectAnnotations || collectAnnotations(executionContext, maxContainsKeyword)) {
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setEvaluationPath(evaluationPath.append(MAX_CONTAINS_WRAPPER))
                            .setSchemaLocation(schemaLocation.append(MAX_CONTAINS_WRAPPER))
                            .setKeyword(maxContainsKeyword)
                            .setValue(JsonNodeAnnotationValue.ValueOfInt(maxValue))
                    }
                }
            }
        }
    }

    public override func preloadJsonSchema(): Unit {
        if (let Some(schema) <- schema) {
            schema.initializeValidators()
        }
        collectAnnotations() // cache the flag
    }

    private func boundsViolated(
        validatorType: String,
        failFast: Bool,
        instanceNode: JsonValue,
        instanceLocation: JsonNodePath,
        bounds: Int64
    ): Set<ValidationMessage> {
        let errorMessageType = ValidatorTypeCodeValues.getErrorMessageType(validatorType)
        var messageKey = ValidatorTypeCodeValues.CONTAINS
        if (validatorType == ValidatorTypeCodeValues.MIN_CONTAINS) {
            messageKey = CONTAINS_MIN
        }
        if (validatorType == ValidatorTypeCodeValues.MAX_CONTAINS) {
            messageKey = CONTAINS_MAX
        }

        HashSet<ValidationMessage>(
            message()
                .setInstanceNode(instanceNode)
                .setInstanceLocation(instanceLocation)
                .setMessageKey(messageKey)
                .setFailFast(failFast)
                // schemaNode 渲染必须解包 ?JsonSchema：?. 链整体类型为 ?String，
                // Option 作为 ToString 渲染会泄露 Some({...}) 包装（RC2）
                .setArguments([bounds.toString(), containsSchemaText()])
                .setCode(errorMessageType.getErrorCode())
                .setType(validatorType)
                .build())
    }

    private func containsSchemaText(): String {
        return match (schema) {
            case Option<JsonSchema>.Some(schemaLocal) => schemaLocal.getSchemaNode().toString()
            case Option<JsonSchema>.None => String.empty
        }
    }

    /**
     * Determine if annotations must be collected for evaluation.
     * <p>
     * This will be collected regardless of whether it is needed for reporting.
     *
     * @return true if annotations must be collected for evaluation.
     */
    private func collectAnnotations(): Bool {
        return hasUnevaluatedItemsValidator()
    }

    private func hasUnevaluatedItemsValidator(): Bool {
        if (let Some(cached) <- hasUnevaluatedItemsValidatorCached) {
            return cached
        }

        let result = hasAdjacentKeywordInEvaluationPath("unevaluatedItems")
        hasUnevaluatedItemsValidatorCached = result
        return result
    }
}
