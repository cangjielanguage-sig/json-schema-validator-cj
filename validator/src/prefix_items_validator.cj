package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList

/**
 * JsonValidator for prefixItems.
 */
public class PrefixItemsValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => PrefixItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PREFIX_ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.PREFIX_ITEMS,
        newInstance
    )

    private let tupleSchema: List<JsonSchema>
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
        super(
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            errorMessageType,
            validatorKeyword,
            validationContext
        )

        if (schemaNode.isJsArray()) {
            let schemaArray = schemaNode.asArray()
            if (schemaArray.size() > 0) {
                tupleSchema = ArrayList<JsonSchema>(schemaArray.size())
                for (i in 0..schemaArray.size()) {
                    if (let Some(s) <- schemaArray.get(i)) {
                        let schema = validationContext.newSchema(
                            schemaLocation.append(i), 
                            evaluationPath.append(i), 
                            s,
                            parentSchema
                        )
                        tupleSchema.add(schema)
                    }
                }
                return
            }
        }
        throw IllegalArgumentException("The value of 'prefixItems' MUST be a non-empty array of valid JSON Schemas.")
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
            let nodeArray = node.asArray()
            let count = min(nodeArray.size(), tupleSchema.size)

            for (i in 0..count) {
                let path = instanceLocation.append(i)
                if (let Some(nodeItem) <- nodeArray.get(i)) {
                    let results = tupleSchema[i].validate(executionContext, nodeItem, rootNode, path)
                    if (!results.isEmpty()) {
                        if (errors.isNone()) {
                            errors = HashSet<ValidationMessage>()
                        }
                        errors?.add(all: results)
                    }
                }
            }

            // Add annotation
            if (collectAnnotations() || collectAnnotations(executionContext)) {
                // Tuples
                let items = if (node.isJsArray()) {
                    node.asArray().size()
                } else {
                    1
                }
                let schemas = tupleSchema.size

                if (items > schemas) {
                    // More items than schemas so the keyword only applied to the number of schemas
                    executionContext
                        .getAnnotations()
                        .add(
                            JsonNodeAnnotationBuilder()
                                .setInstanceLocation(instanceLocation)
                                .setEvaluationPath(evaluationPath)
                                .setSchemaLocation(schemaLocation)
                                .setKeyword(getKeyword())
                                .setValue(JsonNodeAnnotationValue.IntValue(schemas))
                                .build())
                } else {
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
            let count = tupleSchema.size

            for (i in 0..count) {
                var currentNode: ?JsonValue = nodeArray.get(i)

                if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyArrayDefaults()) {
                    if (let Some(n) <- currentNode && n.isJsNull()) {
                        if (let Some(defaultNode) <- getDefaultNode(tupleSchema[i])) {
                            nodeArray.set(i, defaultNode)
                            currentNode = defaultNode
                        }
                    }
                }

                doWalk(
                    executionContext,
                    validationMessages,
                    i,
                    currentNode,
                    rootNode,
                    instanceLocation,
                    shouldValidateSchema,
                    getValidator()
                )
            }

            // Add annotation
            if (collectAnnotations() || collectAnnotations(executionContext)) {
                // Tuples
                let items = if (node.isJsArray()) {
                    node.asArray().size()
                } else {
                    1
                }
                let schemas = tupleSchema.size

                if (items > schemas) {
                    // More items than schemas so the keyword only applied to the number of schemas
                    executionContext
                        .getAnnotations()
                        .add(
                            JsonNodeAnnotationBuilder()
                                .setInstanceLocation(instanceLocation)
                                .setEvaluationPath(evaluationPath)
                                .setSchemaLocation(schemaLocation)
                                .setKeyword(getKeyword())
                                .setValue(JsonNodeAnnotationValue.IntValue(schemas))
                                .build())
                } else {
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
        } else {
            for (i in 0..tupleSchema.size) {
                doWalk(executionContext, validationMessages, i, Option<JsonValue>.None, rootNode, instanceLocation,
                    shouldValidateSchema, getValidator())
            }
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

        private func doWalk(
        executionContext: ExecutionContext,
        validationMessages: Set<ValidationMessage>,
        i: Int64,
        node: ?JsonValue,
        rootNode: ?JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool,
        validator: JsonValidator
    ): Unit {
        walkSchema(
            executionContext,
            tupleSchema[i],
            node,
            rootNode,
            instanceLocation.append(i),
            shouldValidateSchema,
            validationMessages,
            validator
        )
    }

    private func walkSchema(
        executionContext: ExecutionContext,
        walkSchema: JsonSchema,
        node: ?JsonValue,
        rootNode: ?JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool,
        validationMessages: Set<ValidationMessage>,
        validator: JsonValidator
    ): Unit {
        let executeWalk = validationContext
            .getConfig()
            .getItemWalkListenerRunner()
            .runPreWalkListeners(
                executionContext,
                ValidatorTypeCodeValues.PREFIX_ITEMS,
                node,
                rootNode,
                instanceLocation,
                walkSchema,
                validator
            )

        if (executeWalk) {
            let nodeValue = node ?? NULL_NODE
            let rootNodeValue = rootNode ?? NULL_NODE
            validationMessages.add(
                all: walkSchema.walk(
                    executionContext,
                    nodeValue,
                    rootNodeValue,
                    instanceLocation,
                    shouldValidateSchema
                )
            )
        }

        validationContext
            .getConfig()
            .getItemWalkListenerRunner()
            .runPostWalkListeners(
                executionContext,
                ValidatorTypeCodeValues.PREFIX_ITEMS,
                node,
                rootNode,
                instanceLocation,
                walkSchema,
                validator,
                validationMessages
            )
    }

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

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(tupleSchema)
        collectAnnotations() // cache the flag
    }
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.FUN.01

    private func getValidator(): JsonValidator {
        return PrefixItemsValidator(
            errorMessageType,
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
}
