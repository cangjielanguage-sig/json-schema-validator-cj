package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.List
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class ContainsValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()
    private static const CONTAINS_MAX = "contains.max"
    private static const CONTAINS_MIN = "contains.min"

    private let schema: ?JsonSchema
    private let isMinV201909: Bool
    private let min: ?Int64
    private let max: ?Int64
    private var hasUnevaluatedItemsValidatorCached: ?Bool = None

    public static let newInstance: ValidatorFactory = {
        typeCode => {
            schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContainsValidator(
                typeCode,
                schemaLocation,
                evaluationPath,
                schemaNode,
                parentSchema,
                validationContext
            )
        }
    }

    // cjlint-ignore -start !G.FUN.02
    public init(
        typeCode: ValidatorTypeCode,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, typeCode, validationContext)

        // Draft 6 added the contains keyword but maxContains and minContains first
        // appeared in Draft 2019-09 so the semantics of the validation changes slightly.
        // TODO: MinV201909 is not ported yet, use VersionCode as substitute
        this.isMinV201909 = if (let Some(spec) <- this.validationContext.getMetaSchema().getSpecification()) {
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
                    let maxNode = parentSchemaNode.tryIntField(ValidatorTypeCodeValues.MAX_CONTAINS)
                    if (let Some(maxValue) <- maxNode) {
                        currentMax = maxValue
                    }

                    // Check for minContains  
                    let minNode = parentSchemaNode.tryIntField(ValidatorTypeCodeValues.MIN_CONTAINS)
                    if (let Some(minValue) <- minNode) {
                        currentMin = minValue
                    }
                }
            }
        }

        schema = foundSchema
        max = currentMax
        min = currentMin

        LOGGER.debug(
            "Loaded ContainsValidator with schema=${schema?.toString() ?? "null"}, min=${min?.toString() ?? "null"}, max=${max?.toString() ?? "null"}",
            [])
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.FUN.02
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // ignores non-arrays
        var results: ?Set<ValidationMessage> = None
        var actual = 0
        var nodeArrayIndex = 0
        let indexes = ArrayList<Int64>() // for the annotation

        if (let Some(schema) <- schema && node.isJsArray()) {

            // Save flag as nested schema evaluation shouldn't trigger fail fast
            // cjlint-ignore -start !G.VAR.02
            let failFast = executionContext.isFailFast()
            // cjlint-ignore -end !G.VAR.02
            try {
                let nodeArray = node.asArray()
                executionContext.setFailFast(false)
                for (i in 0..nodeArray.size()) {
                    nodeArrayIndex = i
                    if (let Some(iNode) <- nodeArray.get(i)) {
                        let path = instanceLocation.append(i.toString())
                        if (schema.validate(executionContext, iNode, rootNode, path).isEmpty()) {
                            actual++
                            indexes.add(i)
                        }
                    }
                }
            } finally {
                // Restore flag
                executionContext.setFailFast(failFast)
            }

            var m = 1 // default to 1 if "min" not specified
            if (let Some(minValue) <- min) {
                m = minValue
            }

            if (actual < m) {
                let validatorType = if (isMinV201909) {
                    ValidatorTypeCode.MIN_CONTAINS
                } else {
                    ValidatorTypeCode.CONTAINS
                }
                results = boundsViolated(validatorType, executionContext.isFailFast(), node, instanceLocation, m)
            }

            if (let Some(maxValue) <- max && actual > maxValue) {
                let validatorType = if (isMinV201909) {
                    ValidatorTypeCode.MAX_CONTAINS
                } else {
                    ValidatorTypeCode.CONTAINS
                }
                results = boundsViolated(validatorType, executionContext.isFailFast(), node, instanceLocation, maxValue)
            }
        }

        let shouldCollectAnnotations = collectAnnotations()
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
                            .setValue(JsonNodeAnnotationValue.StringValue("true")) // TODO: Should be BoolValue when available
                    }
                } else {
                    // TODO: Convert ArrayList<Int64> to proper annotation value
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setValue(JsonNodeAnnotationValue.StringValue(indexes.toString())) // TODO: Should be array value
                    }
                }
            }

            // Add minContains and maxContains annotations
            if (let Some(minValue) <- min) {
                let minContainsKeyword = "minContains"
                if (shouldCollectAnnotations || collectAnnotations(executionContext, minContainsKeyword)) {
                    // Omitted keywords MUST NOT produce annotation results. However, as described
                    // in the section for contains, the absence of this keyword's annotation causes
                    // contains to assume a minimum value of 1.
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setEvaluationPath(evaluationPath.append(minContainsKeyword))
                            .setSchemaLocation(schemaLocation.append(minContainsKeyword))
                            .setKeyword(minContainsKeyword)
                            .setValue(JsonNodeAnnotationValue.StringValue(minValue.toString())) // TODO: Should be IntValue when available
                    }
                }
            }

            if (let Some(maxValue) <- max) {
                let maxContainsKeyword = "maxContains"
                if (shouldCollectAnnotations || collectAnnotations(executionContext, maxContainsKeyword)) {
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setEvaluationPath(evaluationPath.append(maxContainsKeyword))
                            .setSchemaLocation(schemaLocation.append(maxContainsKeyword))
                            .setKeyword(maxContainsKeyword)
                            .setValue(JsonNodeAnnotationValue.StringValue(maxValue.toString())) // TODO: Should be IntValue when available
                    }
                }
            }
        }

        return results ?? HashSet<ValidationMessage>()
    }

    public override func preloadJsonSchema(): Unit {
        if (let Some(schema) <- schema) {
            schema.initializeValidators()
        }
        collectAnnotations() // cache the flag
    }

    private func boundsViolated(
        validatorTypeCode: ValidatorTypeCode,
        failFast: Bool,
        instanceNode: JsonValue,
        instanceLocation: JsonNodePath,
        bounds: Int64
    ): Set<ValidationMessage> {
        var messageKey = "contains"
        if (ValidatorTypeCode.MIN_CONTAINS == validatorTypeCode) {
            messageKey = CONTAINS_MIN
        } else if (ValidatorTypeCode.MAX_CONTAINS == validatorTypeCode) {
            messageKey = CONTAINS_MAX
        }

        return HashSet<ValidationMessage>(
            message()
                .setInstanceNode(instanceNode)
                .setInstanceLocation(instanceLocation)
                .setMessageKey(messageKey)
                .setFailFast(failFast)
                .setArguments([bounds.toString(), schema?.getSchemaNode().toString()])
                .setCode(validatorTypeCode.getErrorCode())
                .setType(validatorTypeCode.getValue())
                .build())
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
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.ITF.04
}
