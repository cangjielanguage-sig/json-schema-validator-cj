package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

/**
 * JsonValidator for items from V2020-12.
 */
public class ItemsValidator202012 <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ItemsValidator202012(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ITEMS_202012),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ITEMS_202012,
        newInstance
    )

    private let schema: JsonSchema
    private let prefixCount: Int64
    private let additionalItems: Bool
    private var hasUnevaluatedItemsValidator: ?Bool = None

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.FUN.02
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

        let prefixItemsNode = parentSchema?
            .getSchemaNode()
            .asObject()
            .get("prefixItems")
        if (let Some(prefixItemsPresent) <- prefixItemsNode && let Some(prefixItems) <- prefixItemsPresent) {
            if (prefixItems.isJsArray()) {
                prefixCount = prefixItems.asArray().size()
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

    // cjlint-ignore -start !G.ITF.04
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
                let path = instanceLocation.append(i.toString())
                // validate with item schema (the whole array has the same item schema)
                var results: Set<ValidationMessage> = HashSet<ValidationMessage>()

                match (nodeArray.get(i)) {
                    case Option<JsonValue>.Some(arrayItem) =>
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
                    case Option<JsonValue>.None => ()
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
                                .setValue(JsonNodeAnnotationValue.BoolValue(true))
                                .build())
                }
            }

            return errors.getOrDefault({=> HashSet<ValidationMessage>()})
        }

        return HashSet<ValidationMessage>()
    }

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
                var currentNode: ?JsonValue = nodeArray.get(i)
                if (let Some(n) <- currentNode && n.isJsNull() && let Some(defNode) <- defaultNode) {
                    nodeArray.set(i, defNode)
                    currentNode = defNode
                }
                // Walk the schema.
                walkSchema(
                    executionContext,
                    schema,
                    currentNode,
                    rootNode,
                    instanceLocation.append(i.toString()),
                    shouldValidateSchema,
                    validationMessages
                )
                if (let Some(_) <- currentNode) {
                    evaluated = true
                }
            }

            if (evaluated) {
                if (collectAnnotations() || collectAnnotations(executionContext)) {
                    // Applies to all
                    putAnnotation(executionContext) {
                        annotationBuilder => annotationBuilder
                            .setInstanceLocation(instanceLocation)
                            .setValue(JsonNodeAnnotationValue.BoolValue(true))
                    }
                }
            }
        } else {
            // If the node is not an Array, e.g. Object or null then the instance is null.
            // The instance location starts at the end of the prefix count.
            walkSchema(
                executionContext,
                schema,
                JsonValue.fromStr("null"),
                rootNode,
                instanceLocation.append(prefixCount.toString()),
                shouldValidateSchema,
                validationMessages
            )
        }

        return validationMessages
    }
    // cjlint-ignore -end !G.ITF.04

    private static func getDefaultNode(schema: JsonSchema): ?JsonValue {
        if (let Some(defaultNode) <- schema.getSchemaNode().tryObjectField("default")) {
            return defaultNode
        }
        if (let Some(schemaRef) <- JsonSchemaRefs.from(schema) && let Some(schema) <- schemaRef.getSchema()) {
            return getDefaultNode(schema)
        }
        return None
    }

    private func walkSchema(
        executionContext: ExecutionContext,
        walkSchema: JsonSchema,
        node: ?JsonValue,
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
                all: walkSchema.walk(executionContext, node ?? NULL_NODE, rootNode, instanceLocation,
                    shouldValidateSchema))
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
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.FUN.01
}
