package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.Map
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import stdx.FCMPString
import stdx.StringCacheManager

// cjlint-ignore -start !G.VAR.02
public class PropertiesValidator <: BaseJsonValidator {
    public static const PROPERTY: String = "properties"

    private let schemas: HashMap<FCMPString, JsonSchema>
    private var schemasSize: Int = 0
    private var hasUnevaluatedPropertiesValidator: ?Bool = None

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema, 
            validationContext: ValidationContext => PropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.PROPERTIES,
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

        schemas = HashMap<FCMPString, JsonSchema>()

        schemaNode.tryObjectFields {
            pname: FCMPString, pvalue: JsonValue =>
                let propertySchema = validationContext.newSchema(
                    schemaLocation.append(pname),
                    evaluationPath.append(pname),
                    pvalue,
                    parentSchema
                )
                schemas.add(pname, propertySchema)
        }
        schemasSize = schemas.size
    }

    // cjlint-ignore -start !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (schemasSize == 0 || !node.isJsObject()) {
            if (collectAnnotations(executionContext) || collectAnnotations()) {
                emitEmptyAnnotation(executionContext, instanceLocation)
            }
            return
        }

        let needAnnotations = collectAnnotations(executionContext) || collectAnnotations()
        let n = node.asObject()
        let fields = n.getFields()

        if (!needAnnotations) {
            if (schemasSize < fields.size) {
                for ((propertyName, propertySchema) in schemas) {
                    if (let Some(propertyNode) <- fields.get(propertyName)) {
                        propertySchema.validate(executionContext, propertyNode, rootNode,
                            instanceLocation.append(propertyName))
                    }
                }
            } else {
                for ((propertyName, propertyNode) in fields) {
                    if (let Some(propertySchema) <- schemas.get(propertyName)) {
                        propertySchema.validate(executionContext, propertyNode, rootNode,
                            instanceLocation.append(propertyName))
                    }
                }
            }
            return
        }

        var matchedInstancePropertyNames = HashSet<String>(schemasSize)
        if (schemasSize < fields.size) {
            for ((propertyName, propertySchema) in schemas) {
                if (let Some(propertyNode) <- fields.get(propertyName)) {
                    matchedInstancePropertyNames.add(propertyName.value)
                    propertySchema.validate(executionContext, propertyNode, rootNode,
                        instanceLocation.append(propertyName))
                }
            }
        } else {
            for ((propertyName, propertyNode) in fields) {
                if (let Some(propertySchema) <- schemas.get(propertyName)) {
                    matchedInstancePropertyNames.add(propertyName.value)
                    propertySchema.validate(executionContext, propertyNode, rootNode,
                        instanceLocation.append(propertyName))
                }
            }
        }
        emitAnnotation(executionContext, instanceLocation, matchedInstancePropertyNames)
    }
    // cjlint-ignore -end !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.

    protected func validateWalk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        let needAnnotations = collectAnnotations(executionContext) || collectAnnotations()
        var matchedInstancePropertyNames: ?Set<String> = if (needAnnotations) {
            HashSet<String>(schemasSize)
        } else {
            Option<Set<String>>.None
        }

        let isJsObject = node.isJsObject()
        if (schemasSize > 0 && isJsObject) {
            let n = node.asObject()
            let fields = n.getFields()
            let propertyWalkListenerRunner = validationContext.getConfig().getPropertyWalkListenerRunner()
            for ((propertyName, propertySchema) in schemas) {
                if (fields.get(propertyName).isSome()) {
                    if (needAnnotations) {
                        matchedInstancePropertyNames?.add(propertyName.value)
                    }
                    walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation, true,
                        propertyWalkListenerRunner)
                } else {
                    walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation, true,
                        propertyWalkListenerRunner)
                }
            }
        } else if (schemasSize > 0) {
            let propertyWalkListenerRunner = validationContext.getConfig().getPropertyWalkListenerRunner()
            for ((propertyName, propertySchema) in schemas) {
                walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation, true,
                    propertyWalkListenerRunner)
            }
        }

        if (needAnnotations) {
            emitAnnotation(executionContext, instanceLocation, matchedInstancePropertyNames ?? HashSet<String>()) // cjlint-ignore !G.EXP.03
        }
    }

    public override func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        if (validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyPropertyDefaults() &&
            !refEq(node, NULL_NODE) && node.isJsObject()) {
            applyPropertyDefaults(node)
        }

        if (shouldValidateSchema) {
            validateWalk(executionContext, node, rootNode, instanceLocation)
        } else {
            if (schemasSize == 0) {
                return
            }
            let propertyWalkListenerRunner = validationContext.getConfig().getPropertyWalkListenerRunner()
            for ((propertyName, propertySchema) in schemas) {
                walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation,
                    shouldValidateSchema, propertyWalkListenerRunner)
            }
        }
    }

    private func emitEmptyAnnotation(executionContext: ExecutionContext, instanceLocation: JsonNodePath): Unit {
        emitAnnotation(executionContext, instanceLocation, HashSet<String>())
    }

    private func emitAnnotation(executionContext: ExecutionContext, instanceLocation: JsonNodePath, matched: Set<String>): Unit {
        executionContext
            .getAnnotations()
            .add(
                JsonNodeAnnotationBuilder()
                    .setInstanceLocation(instanceLocation)
                    .setEvaluationPath(evaluationPath)
                    .setSchemaLocation(schemaLocation)
                    .setKeyword(getKeyword())
                    .setValue(JsonNodeAnnotationValue.ValueOfSet(matched))
                    .build())
    }

    private func collectAnnotations(): Bool {
        getHasUnevaluatedPropertiesValidator()
    }

    private func getHasUnevaluatedPropertiesValidator(): Bool {
        if (hasUnevaluatedPropertiesValidator.isNone()) {
            hasUnevaluatedPropertiesValidator = hasAdjacentKeywordInEvaluationPath("unevaluatedProperties")
        }
        hasUnevaluatedPropertiesValidator ?? false
    }

    private func applyPropertyDefaults(node: JsonValue): Unit {
        if (schemasSize == 0) {
            return
        }

        for ((propertyName, propertySchema) in schemas) {
            let propertyNode = node.tryObjectField(propertyName)
            let defaultNode = getDefaultNode(propertySchema)

            if (let Some(defaultValue) <- defaultNode) {
                if (propertyNode.isNone() || (node.tryNullField(propertyName).isSome() &&
                    validationContext.getConfig().getApplyDefaultsStrategy().shouldApplyPropertyDefaultsIfNull())) {
                    (node as JsonObject)?.put(propertyName, defaultValue)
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

    private func walkSchema( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        propertyName: FCMPString,
        propertySchema: JsonSchema,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool,
        propertyWalkListenerRunner: WalkListenerRunner
    ): Unit {
        let propertyNode = node.tryNestedField(propertyName)
        let path = instanceLocation.append(propertyName)

        let executeWalk = propertyWalkListenerRunner.runPreWalkListeners(
            executionContext,
            ValidatorTypeCodeValues.PROPERTIES,
            propertyNode ?? NULL_NODE,
            rootNode,
            path,
            propertySchema,
            this
        )

        if (executeWalk) {
            propertySchema.walk(executionContext, propertyNode ?? NULL_NODE, rootNode, path, shouldValidateSchema)
        }

        propertyWalkListenerRunner.runPostWalkListeners(
            executionContext,
            ValidatorTypeCodeValues.PROPERTIES,
            propertyNode ?? NULL_NODE,
            rootNode,
            path,
            propertySchema,
            this,
            executionContext.getValidationErrors()
        )
    }

    public func getSchemas(): Map<FCMPString, JsonSchema> {
        schemas
    }

    public override func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemas.values())
        collectAnnotations() // cache the flag
    }
}
// cjlint-ignore -end !G.VAR.02
