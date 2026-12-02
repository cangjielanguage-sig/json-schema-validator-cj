package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList
import stdxlocal.StringCacheManager

public class ItemsValidator <: BaseJsonValidator {
    private static const PROPERTY_ADDITIONAL_ITEMS = "additionalItems"
    private static let PROPERTY_ADDITIONAL_ITEMS_WRAPPER = StringCacheManager.intern(PROPERTY_ADDITIONAL_ITEMS)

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
            let array = schemaNode.asArray()
            tupleSchema = ArrayList<JsonSchema>(array.size())
            let size = array.size()
            if (size > 0) {
                for (i in 0..size) {
                    if (let Some(child) <- array.get(i)) {
                        tupleSchema.add(
                            validationContext.newSchema(
                                schemaLocation.append(i),
                                evaluationPath.append(i),
                                child,
                                parentSchema
                            )
                        )
                    }
                }
            }

            if (let Some(parent) <- parentSchema) {
                let parentSchemaNode = parent.getSchemaNode()
                if (parentSchemaNode.isJsObject()) {
                    let parentObject = parentSchemaNode.asObject()
                    foundAdditionalItemsSchemaNode = parentObject.tryNestedField(PROPERTY_ADDITIONAL_ITEMS_WRAPPER)
                    if (let Some(boolField) <- parentObject.tryBoolField(PROPERTY_ADDITIONAL_ITEMS_WRAPPER)) {
                        foundAdditionalItems = boolField
                    } else if (let Some(someParentObject) <- parentObject.tryObjectField(
                        PROPERTY_ADDITIONAL_ITEMS_WRAPPER)) {
                        foundAdditionalSchema = validationContext.newSchema(
                            parent.getSchemaLocation().append(PROPERTY_ADDITIONAL_ITEMS_WRAPPER),
                            parent.getEvaluationPath().append(PROPERTY_ADDITIONAL_ITEMS_WRAPPER),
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
            additionalItemsEvaluationPath = parent.getEvaluationPath().append(PROPERTY_ADDITIONAL_ITEMS_WRAPPER)
            additionalItemsSchemaLocation = parent.getSchemaLocation().append(PROPERTY_ADDITIONAL_ITEMS_WRAPPER)
        } else {
            additionalItemsEvaluationPath = evaluationPath.append(PROPERTY_ADDITIONAL_ITEMS_WRAPPER)
            additionalItemsSchemaLocation = schemaLocation.append(PROPERTY_ADDITIONAL_ITEMS_WRAPPER)
        }
        additionalItemsSchemaNode = foundAdditionalItemsSchemaNode
    }

    public override func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (!node.isJsArray() && !validationContext.getConfig().isTypeLoose()) {
            // ignores non-arrays
            return
        }

        // [Optimization] Check execution сontext first as it is usually false
        let shouldCollectAnnotations = collectAnnotations(executionContext) || collectAnnotations()

        // Add items annotation
        if (shouldCollectAnnotations) {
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

        var hasAdditionalItem = false

        if (node.isJsArray()) {
            let nodeArray = node.asArray()
            let size = nodeArray.size()
            if (size > 0) {
                for (i in 0..size) {
                    if (let Some(value) <- nodeArray.get(i)) {
                        if (doValidate(executionContext, i, value, rootNode, instanceLocation)) {
                            hasAdditionalItem = true
                        }
                    }
                }
            }
        } else {
            if (doValidate(executionContext, 0, node, rootNode, instanceLocation)) {
                hasAdditionalItem = true
            }
        }

        if (hasAdditionalItem) {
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
    }

    private func doValidate(
        executionContext: ExecutionContext,
        i: Int,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Bool {
        var isAdditionalItem = false
        let path = instanceLocation.append(i)

        if (let Some(itemSchema) <- schema) {
            // validate with item schema (the whole array has the same item schema)
            itemSchema.validate(executionContext, node, rootNode, path)
        } else if (!tupleSchema.isEmpty()) {
            if (i < tupleSchema.size) {
                // validate against tuple schema
                tupleSchema[i].validate(executionContext, node, rootNode, path)
            } else {
                // cjlint-ignore -start !G.VAR.02
                if (let Some(addItems) <- additionalItems && addItems) {
                    // cjlint-ignore -end !G.VAR.02
                    isAdditionalItem = true
                }

                if (let Some(addSchema) <- additionalSchema) {
                    isAdditionalItem = true
                    // validate against additional item schema
                    addSchema.validate(executionContext, node, rootNode, path)
                } else if (let Some(addItems) <- additionalItems) {
                    if (!addItems) {
                        // no additional item allowed, add error
                        executionContext
                            .getValidationErrors()
                            .add(
                                message()
                                    .setInstanceNode(rootNode)
                                    .setInstanceLocation(instanceLocation)
                                    .setType("additionalItems")
                                    .setMessageKey("additionalItems")
                                    .setEvaluationPath(additionalItemsEvaluationPath)
                                    .setSchemaLocation(additionalItemsSchemaLocation)
                                    .setSchemaNode(additionalItemsSchemaNode)
                                    .setFailFast(executionContext.isFailFast())
                                    .setArguments([i.toString()])
                                    .build())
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
    ): Unit {
        // [Optimization] Check execution сontext first as it is usually false
        let shouldCollectAnnotations = collectAnnotations(executionContext) || collectAnnotations()

        // Add items annotation
        if (shouldCollectAnnotations) {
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
                    instanceLocation.append(StringCacheManager.intern("0")),
                    shouldValidateSchema,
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
    }

    private static func getDefaultNode(schema: JsonSchema): ?JsonValue {
        var result = schema.getSchemaNode().tryNestedField(DEFAULT_WRAPPER)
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
        keyword: String
    ): Unit {
        let executeWalk = validationContext.getConfig().getItemWalkListenerRunner().runPreWalkListeners(
            executionContext,
            keyword,
            node,
            rootNode,
            instanceLocation,
            walkSchema,
            this
        )
        if (executeWalk) {
            walkSchema.walk(
                executionContext,
                node,
                rootNode,
                instanceLocation,
                shouldValidateSchema
            )
        }
        validationContext.getConfig().getItemWalkListenerRunner().runPostWalkListeners(
            executionContext,
            keyword,
            node,
            rootNode,
            instanceLocation,
            walkSchema,
            this,
            executionContext.getValidationErrors()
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
    // cjlint-ignore -end !G.FUN.01
}
