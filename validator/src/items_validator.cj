package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.map
import std.collection.forEach
import std.collection.enumerate
import std.collection.collectArrayList
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList

public class ItemsValidator <: BaseJsonValidator {
    private static const PROPERTY_ADDITIONAL_ITEMS = "additionalItems"

    private let schema: ?JsonSchema
    private let tupleSchema: List<JsonSchema>
    private let additionalItems: ?Bool
    private let additionalSchema: ?JsonSchema

    private var hasUnevaluatedItemsValidatorCached: ?Bool = None

    private let additionalItemsEvaluationPath: JsonNodePath
    private let additionalItemsSchemaLocation: SchemaLocation
    private let additionalItemsSchemaNode: ?JsonValue

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ITEMS,
        NEW_INSTANCE
    )

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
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

        var foundAdditionalItems: ?Bool = None
        var foundSchema: ?JsonSchema = None
        var foundAdditionalSchema: ?JsonSchema = None
        // cjlint-ignore -start !G.VAR.02
        var foundAdditionalItemsSchemaNode: ?JsonValue = None
        // cjlint-ignore -end !G.VAR.02

        if (schemaNode.isJsObject() || schemaNode.isJsBool()) {
            foundSchema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
            tupleSchema = ArrayList<JsonSchema>()
        } else if (schemaNode.isJsArray()) {
            tupleSchema = schemaNode.asArray().getItems() |> enumerate |>
                map {
                entry: (Int64, JsonValue) => validationContext.newSchema(
                    schemaLocation.append(entry[0]),
                    evaluationPath.append(entry[0]),
                    entry[1],
                    parentSchema
                )
            } |> collectArrayList

            if (let Some(parent) <- parentSchema) {
                let parentSchemaNode = parent.getSchemaNode()
                if (parentSchemaNode.isJsObject()) {
                    let parentObject = parentSchemaNode.asObject()
                    foundAdditionalItemsSchemaNode = parentObject.tryNestedField(PROPERTY_ADDITIONAL_ITEMS)
                    if (let Some(boolField) <- parentObject.tryBoolField(PROPERTY_ADDITIONAL_ITEMS)) {
                        foundAdditionalItems = boolField
                    } else if (let Some(someParentObject) <- parentObject.tryObjectField(PROPERTY_ADDITIONAL_ITEMS)) {
                        foundAdditionalSchema = validationContext.newSchema(
                            parent.getSchemaLocation().append(PROPERTY_ADDITIONAL_ITEMS),
                            parent.getEvaluationPath().append(PROPERTY_ADDITIONAL_ITEMS),
                            someParentObject,
                            parentSchema
                        )
                    }
                }
            }
        } else {
            tupleSchema = ArrayList<JsonSchema>()
        }

        additionalItems = foundAdditionalItems
        schema = foundSchema
        additionalSchema = foundAdditionalSchema

        if (let Some(parent) <- parentSchema) {
            additionalItemsEvaluationPath = parent.getEvaluationPath().append(PROPERTY_ADDITIONAL_ITEMS)
            additionalItemsSchemaLocation = parent.getSchemaLocation().append(PROPERTY_ADDITIONAL_ITEMS)
        } else {
            additionalItemsEvaluationPath = evaluationPath.append(PROPERTY_ADDITIONAL_ITEMS)
            additionalItemsSchemaLocation = schemaLocation.append(PROPERTY_ADDITIONAL_ITEMS)
        }
        additionalItemsSchemaNode = foundAdditionalItemsSchemaNode
    }

    public override func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (!node.isJsArray() && !validationContext.getConfig().isTypeLoose()) {
            // ignores non-arrays
            return HashSet<ValidationMessage>()
        }

        let shouldCollectAnnotations = collectAnnotations()

        // Add items annotation
        if (shouldCollectAnnotations || collectAnnotations(executionContext)) {
            if (let Some(_) <- schema) {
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
            } else if (!tupleSchema.isEmpty()) {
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
                                .setValue(JsonNodeAnnotationValue.ValueOfInt(schemas))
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
                                .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                                .build())
                }
            }
        }

        let hasAdditionalItem = Box(false)
        let errors = HashSet<ValidationMessage>()

        if (node.isJsArray()) {
            node.asArray().getItems() |> enumerate |>
                forEach {
                entry: (Int64, JsonValue) => if (doValidate(executionContext, errors, entry[0], entry[1], rootNode,
                    instanceLocation)) {
                    hasAdditionalItem.value = true
                }
            }
        } else {
            if (doValidate(executionContext, errors, 0, node, rootNode, instanceLocation)) {
                hasAdditionalItem.value = true
            }
        }

        if (hasAdditionalItem.value) {
            if (shouldCollectAnnotations || collectAnnotations(executionContext, "additionalItems")) {
                executionContext
                    .getAnnotations()
                    .add(
                        JsonNodeAnnotationBuilder()
                            .setInstanceLocation(instanceLocation)
                            .setEvaluationPath(additionalItemsEvaluationPath)
                            .setSchemaLocation(additionalItemsSchemaLocation)
                            .setKeyword("additionalItems")
                            .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                            .build())
            }
        }

        return errors
    }

    private func doValidate(
        executionContext: ExecutionContext,
        errors: HashSet<ValidationMessage>,
        i: Int,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Bool {
        var isAdditionalItem = false
        let path = instanceLocation.append(i)

        if (let Some(itemSchema) <- schema) {
            // validate with item schema (the whole array has the same item schema)
            let results = itemSchema.validate(executionContext, node, rootNode, path)
            if (!results.isEmpty()) {
                errors.add(all: results)
            }
        } else if (!tupleSchema.isEmpty()) {
            if (i < tupleSchema.size) {
                // validate against tuple schema
                let results = tupleSchema[i].validate(executionContext, node, rootNode, path)
                if (!results.isEmpty()) {
                    errors.add(all: results)
                }
            } else {
                // cjlint-ignore -start !G.VAR.02
                if (let Some(addItems) <- additionalItems && addItems) {
                    // cjlint-ignore -end !G.VAR.02
                    isAdditionalItem = true
                }

                if (let Some(addSchema) <- additionalSchema) {
                    isAdditionalItem = true
                    // validate against additional item schema
                    let results = addSchema.validate(executionContext, node, rootNode, path)
                    if (!results.isEmpty()) {
                        errors.add(all: results)
                    }
                } else if (let Some(addItems) <- additionalItems) {
                    if (!addItems) {
                        // no additional item allowed, return error
                        let validationMessage = message()
                            .setInstanceNode(rootNode)
                            .setInstanceLocation(instanceLocation)
                            .setType("additionalItems")
                            .setMessageKey("additionalItems")
                            .setEvaluationPath(additionalItemsEvaluationPath)
                            .setSchemaLocation(additionalItemsSchemaLocation)
                            .setSchemaNode(additionalItemsSchemaNode)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([i.toString()])
                            .build()
                        errors.add(validationMessage)
                    }
                }
            }
        }
        return isAdditionalItem
    }

    public override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        let validationMessages = HashSet<ValidationMessage>()
        let shouldCollectAnnotations = collectAnnotations()

        // Add items annotation
        if (shouldCollectAnnotations || collectAnnotations(executionContext)) {
            if (let Some(_) <- schema) {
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
            } else if (!tupleSchema.isEmpty()) {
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
                                .setValue(JsonNodeAnnotationValue.ValueOfInt(schemas))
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
                                .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                                .build())
                }
            }
        }

        if (let Some(itemSchema) <- schema) {
            // Walk the schema
            if (node.isJsArray()) {
                let nodeArray = node.asArray()
                let count = max(1, nodeArray.size())
                var defaultNode: ?JsonValue = None
                if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyArrayDefaults()) {
                    defaultNode = getDefaultNode(itemSchema)
                }

                for (i in 0..count) {
                    if (let Some(n) <- nodeArray.get(i)) {
                        // cjlint-ignore -start !G.VAR.02
                        var currentNode = n
                        // cjlint-ignore -end !G.VAR.02
                        if (n.isJsNull() && let Some(defNode) <- defaultNode) {
                            nodeArray.set(i, defNode)
                            currentNode = defNode
                        }
                        walkSchema(
                            executionContext,
                            itemSchema,
                            currentNode,
                            rootNode,
                            instanceLocation.append(i),
                            shouldValidateSchema,
                            validationMessages,
                            ValidatorTypeCodeValues.ITEMS
                        )
                    }
                }
            } else {
                walkSchema(
                    executionContext,
                    itemSchema,
                    NULL_NODE,
                    rootNode,
                    instanceLocation.append("0"),
                    shouldValidateSchema,
                    validationMessages,
                    ValidatorTypeCodeValues.ITEMS
                )
            }
        } else if (!tupleSchema.isEmpty()) {
            let prefixItems = tupleSchema.size
            for (i in 0..prefixItems) {
                // walk tuple schema
                if (node.isJsArray()) {
                    let nodeArray = node.asArray()
                    var defaultNode: ?JsonValue = None
                    if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyArrayDefaults()) {
                        defaultNode = getDefaultNode(tupleSchema[i])
                    }
                    var currentNode: ?JsonValue = nodeArray.get(i)
                    if (let Some(n) <- currentNode && n.isJsNull() && let Some(defNode) <- defaultNode) {
                        nodeArray.set(i, defNode)
                        currentNode = defNode
                    }
                    walkSchema(
                        executionContext,
                        tupleSchema[i],
                        currentNode ?? NULL_NODE,
                        rootNode,
                        instanceLocation.append(i),
                        shouldValidateSchema,
                        validationMessages,
                        ValidatorTypeCodeValues.ITEMS
                    )
                } else {
                    walkSchema(
                        executionContext,
                        tupleSchema[i],
                        NULL_NODE,
                        rootNode,
                        instanceLocation.append(i),
                        shouldValidateSchema,
                        validationMessages,
                        ValidatorTypeCodeValues.ITEMS
                    )
                }
            }

            if (let Some(addSchema) <- additionalSchema) {
                var hasAdditionalItem = false
                let additionalItems = max(1, if (node.isJsArray()) {
                    node.asArray().size()
                } else {
                    0
                } - prefixItems)

                for (x in 0..additionalItems) {
                    let i = x + prefixItems
                    // walk additional item schema
                    if (node.isJsArray()) {
                        let nodeArray = node.asArray()
                        var defaultNode: ?JsonValue = None
                        if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyArrayDefaults()) {
                            defaultNode = getDefaultNode(addSchema)
                        }
                        var currentNode: ?JsonValue = nodeArray.get(i)
                        if (let Some(n) <- currentNode && n.isJsNull() && let Some(defNode) <- defaultNode) {
                            nodeArray.set(i, defNode)
                            currentNode = defNode
                        }
                        walkSchema(
                            executionContext,
                            addSchema,
                            currentNode ?? NULL_NODE,
                            rootNode,
                            instanceLocation.append(i),
                            shouldValidateSchema,
                            validationMessages,
                            PROPERTY_ADDITIONAL_ITEMS
                        )
                        if (!refEq(currentNode ?? NULL_NODE, NULL_NODE)) {
                            hasAdditionalItem = true
                        }
                    } else {
                        walkSchema(
                            executionContext,
                            addSchema,
                            NULL_NODE,
                            rootNode,
                            instanceLocation.append(i),
                            shouldValidateSchema,
                            validationMessages,
                            PROPERTY_ADDITIONAL_ITEMS
                        )
                    }
                }

                if (hasAdditionalItem) {
                    if (shouldCollectAnnotations || collectAnnotations(executionContext, "additionalItems")) {
                        putAnnotation(executionContext) {
                            annotationBuilder => annotationBuilder
                                .setInstanceLocation(instanceLocation)
                                .setEvaluationPath(additionalItemsEvaluationPath)
                                .setSchemaLocation(additionalItemsSchemaLocation)
                                .setKeyword("additionalItems")
                                .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                        }
                    }
                }
            }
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

    private func walkSchema(
        executionContext: ExecutionContext,
        walkSchema: JsonSchema,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool,
        validationMessages: HashSet<ValidationMessage>,
        keyword: String
    ): Unit {
        let executeWalk = validationContext
            .getConfig()
            .getItemWalkListenerRunner()
            .runPreWalkListeners(
                executionContext,
                keyword,
                node,
                rootNode,
                instanceLocation,
                walkSchema,
                this
            )
        if (executeWalk) {
            validationMessages.add(
                all: walkSchema.walk(
                    executionContext,
                    node,
                    rootNode,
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
                keyword,
                node,
                rootNode,
                instanceLocation,
                walkSchema,
                this,
                validationMessages
            )
    }

    public func getSchema(): ?JsonSchema {
        return schema
    }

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

    public override func preloadJsonSchema(): Unit {
        if (let Some(itemSchema) <- schema) {
            itemSchema.initializeValidators()
        }
        preloadJsonSchemas(tupleSchema)
        if (let Some(addSchema) <- additionalSchema) {
            addSchema.initializeValidators()
        }
        collectAnnotations() // cache the flag
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
    // cjlint-ignore -end !G.FUN.01
}
