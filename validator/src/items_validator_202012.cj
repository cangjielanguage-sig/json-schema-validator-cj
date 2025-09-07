package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

/**
 * JsonValidator for items from V2020-12.
 */
public class ItemsValidator202012 <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ItemsValidator202012(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ITEMS_202012),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ITEMS_202012,
        NEW_INSTANCE
    )

    private let schema: JsonSchema
    private let prefixCount: Int64
    private let additionalItems: Bool
    private var hasUnevaluatedItemsValidator: ?Bool = None

    /**
     * @throws IllegalArgumentException when 'prefixItems' is not an array or when 'items' is not a valid JSON Schema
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

        let prefixItemsNode = parentSchema?.getSchemaNode().asObject().get("prefixItems")
        if (let Some(prefixItemsPresent) <- prefixItemsNode && let Some(prefixItems) <- prefixItemsPresent) {
            if (prefixItems.isJsArray()) {
                prefixCount = prefixItems.asArray().size()
            } else if (refEq(prefixItems, NULL_NODE)) {
                prefixCount = 0
            } else {
                throw IllegalArgumentException("The value of 'prefixItems' must be an array of JSON Schema.")
            }
        } else {
            prefixCount = 0
        }

        if (schemaNode.isJsObject() || schemaNode.isJsBool()) {
            schema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
        } else {
            throw IllegalArgumentException("The value of 'items' MUST be a valid JSON Schema.")
        }

        additionalItems = schemaNode.tryAsBool() ?? true
    }

    // cjlint-ignore -start !G.FUN.01 The function is recommended to have no more than 50 lines of code.
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // ignores non-arrays
        if (node.isJsArray()) {
            var errors: ?Set<ValidationMessage> = None
            var evaluated = false
            let nodeArray = node.asArray()

            for (i in prefixCount..nodeArray.size()) {
                // cjlint-ignore -start !G.VAR.02
                let path = instanceLocation.append(i.toString())
                // validate with item schema (the whole array has the same item schema)
                var results: Set<ValidationMessage> = HashSet<ValidationMessage>()
                // cjlint-ignore -end !G.VAR.02
                if (let Some(arrayItem) <- nodeArray.get(i)) {
                    if (additionalItems) {
                        results = schema.validate(executionContext, arrayItem, rootNode, path)
                    } else {
                        // This handles the case where "items": false as the boolean false schema doesn't
                        // generate a helpful message
                        let validationMessage = message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([i.toString()])
                            .build()
                        results = HashSet<ValidationMessage>()
                        results.add(validationMessage)
                    }

                    if (!results.isEmpty()) {
                        if (errors.isNone()) {
                            errors = HashSet<ValidationMessage>()
                        }
                        errors?.add(all: results)
                    }
                    evaluated = true
                }
            }

            if (evaluated) {
                if (collectAnnotations() || collectAnnotations(executionContext)) {
                    // Applies to all
                    executionContext
                        .getAnnotations()
                        .add(
                            JsonNodeAnnotationBuilder()
                                .setInstanceLocation(instanceLocation)
                                .setEvaluationPath(evaluationPath)
                                .setSchemaLocation(schemaLocation)
                                .setKeyword(getKeyword())
                                .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                                .build())
                }
            }

            return errors.getOrDefault({=> HashSet<ValidationMessage>()})
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.FUN.01 The function is recommended to have no more than 50 lines of code.

    public override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        let validationMessages = HashSet<ValidationMessage>()

        if (node.isJsArray()) {
            let nodeArray = node.asArray()
            var defaultNode: ?JsonValue = None
            if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyArrayDefaults()) {
                defaultNode = getDefaultNode(schema)
            }

            var evaluated = false
            for (i in prefixCount..nodeArray.size()) {
                var n: ?JsonValue = nodeArray.get(i)
                if (let Some(cn) <- n && cn.isJsNull() && let Some(defaultNode) <- defaultNode) {
                    nodeArray.set(i, defaultNode)
                    n = defaultNode
                }
                // Walk the schema.
                walkSchema(
                    executionContext,
                    schema,
                    n ?? NULL_NODE,
                    rootNode,
                    instanceLocation.append(i.toString()),
                    shouldValidateSchema,
                    validationMessages
                )
                if (!refEq(n ?? NULL_NODE, NULL_NODE)) {
                    evaluated = true
                }
            }

            if (evaluated) {
                if (collectAnnotations() || collectAnnotations(executionContext)) {
                    // Applies to all
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                    }
                }
            }
        } else {
            // If the node is not an Array, e.g. JsObject or None then the instance is null.
            // The instance location starts at the end of the prefix count.
            walkSchema(executionContext, schema, NULL_NODE, rootNode, instanceLocation.append(prefixCount.toString()),
                shouldValidateSchema, validationMessages)
        }

        return validationMessages
    }

    private static func getDefaultNode(schema: JsonSchema): ?JsonValue {
        var result = schema.getSchemaNode().tryNestedField("default")
        if (refEq(result ?? NULL_NODE, NULL_NODE) && let Some(schemaRef) <- JsonSchemaRefs.from(schema)) {
            if (let Some(schema) <- schemaRef.getSchema()) {
                result = getDefaultNode(schema)
            }
        }
        result
    }

    private func walkSchema( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        walkSchema: JsonSchema,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool,
        validationMessages: Set<ValidationMessage>
    ): Unit {
        let executeWalk = validationContext
            .getConfig()
            .getItemWalkListenerRunner()
            .runPreWalkListeners(
                executionContext,
                ValidatorTypeCodeValues.ITEMS,
                node,
                rootNode,
                instanceLocation,
                walkSchema,
                this
            )

        if (executeWalk) {
            validationMessages.add(
                all: walkSchema.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema))
        }

        validationContext
            .getConfig()
            .getItemWalkListenerRunner()
            .runPostWalkListeners(
                executionContext,
                ValidatorTypeCodeValues.ITEMS,
                node,
                rootNode,
                instanceLocation,
                walkSchema,
                this,
                validationMessages
            )
    }

    public func getSchema(): JsonSchema {
        return schema
    }

    public override func preloadJsonSchema(): Unit {
        schema.initializeValidators()
        collectAnnotations() // cache the flag
    }

    /**
     * Determine if annotations must be collected for evaluation.
     * <p>
     * This will be collected regardless of whether it is needed for reporting.
     *
     * @return true if annotations must be collected for evaluation.
     */
    private func collectAnnotations(): Bool {
        return hasUnevaluatedItemsValidatorCached()
    }

    private func hasUnevaluatedItemsValidatorCached(): Bool {
        if (let Some(cached) <- hasUnevaluatedItemsValidator) {
            return cached
        }

        let result = hasAdjacentKeywordInEvaluationPath("unevaluatedItems")
        hasUnevaluatedItemsValidator = result
        return result
    }
}
