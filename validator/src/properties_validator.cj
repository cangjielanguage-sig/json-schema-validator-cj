package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.ArrayList
import std.collection.List
import std.collection.Map
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import stdx.FCMPString
import stdx.StringCacheManager

// cjlint-ignore -start !G.VAR.02
public class PropertiesValidator <: BaseJsonValidator {
    public static const PROPERTY: String = "properties"

    private let schemas: HashMap<FCMPString, JsonSchema>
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

        // Parse schema node to extract property schemas
        schemaNode.tryObjectFields {
            pname: FCMPString, pvalue: JsonValue =>
                let propertySchema = validationContext.newSchema(
                    schemaLocation.append(pname.value),
                    evaluationPath.append(pname.value),
                    pvalue,
                    parentSchema
                )
                schemas.add(pname, propertySchema)
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    // cjlint-ignore -start !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // [Optimization] Check execution сontext first as it is usually false
        let collectAnnotations = collectAnnotations(executionContext) || collectAnnotations()

        // [Optimization] Pre-allocate HashSet with known capacity before the loop
        var matchedInstancePropertyNames: ?Set<String> = if (collectAnnotations) {
            HashSet<String>(schemas.size)
        } else {
            Option<Set<String>>.None
        }

        let isJsObject = node.isJsObject()
        if (!schemas.isEmpty() && (isJsObject || walk)) {
            let n = if (isJsObject) {
                node.asObject()
            } else {
                JsonObject()
            }
            let fields = n.getFields()
            if (schemas.size < fields.size || walk) {
                for ((propertyName, propertySchema) in schemas) {
                    if (let Some(propertyNode) <- fields.get(propertyName)) {
                        let path = instanceLocation.append(propertyName)
                        if (collectAnnotations) {
                            if (matchedInstancePropertyNames.isNone()) {
                                matchedInstancePropertyNames = HashSet<String>()
                            }
                            matchedInstancePropertyNames?.add(propertyName)
                        }
                        if (!walk) {
                            // Validate the child element(s)
                            propertySchema.validate(executionContext, propertyNode, rootNode, path)
                        } else {
                            // Check if walker is enabled. If it is enabled it is up to the walker implementation to decide about the validation.
                            walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation,
                                true, validationContext.getConfig().getPropertyWalkListenerRunner())
                        }
                    } else {
                        if (walk) {
                            // This tries to make the walk listener consistent between when validation is
                            // enabled or disabled as when validation is disabled it will walk where node is
                            // null.
                            // The actual walk needs to be skipped as the validators assume that node is not
                            // null.
                            walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation,
                                true, validationContext.getConfig().getPropertyWalkListenerRunner())
                        }
                    }
                }
            } else {
                for ((propertyName, propertyNode) in fields) {
                    if (let Some(propertySchema) <- schemas.get(propertyName)) {
                        let path = instanceLocation.append(propertyName)
                        if (collectAnnotations) {
                            if (matchedInstancePropertyNames.isNone()) {
                                matchedInstancePropertyNames = HashSet<String>()
                            }
                            matchedInstancePropertyNames?.add(propertyName)
                        }
                        if (!walk) {
                            // Validate the child element(s)
                            propertySchema.validate(executionContext, propertyNode, rootNode, path)
                        } else {
                            // Check if walker is enabled. If it is enabled it is up to the walker implementation to decide about the validation.
                            walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation,
                                true, validationContext.getConfig().getPropertyWalkListenerRunner())
                        }
                    }
                }
            }
        }

        if (collectAnnotations) {
            executionContext
                .getAnnotations()
                .add(
                    JsonNodeAnnotationBuilder()
                        .setInstanceLocation(instanceLocation)
                        .setEvaluationPath(evaluationPath)
                        .setSchemaLocation(schemaLocation)
                        .setKeyword(getKeyword())
                        .setValue(JsonNodeAnnotationValue.ValueOfSet(matchedInstancePropertyNames ?? HashSet<String>())) // cjlint-ignore !G.EXP.03
                        .build())
        }
    }
    // cjlint-ignore -end !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.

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
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            let propertyWalkListenerRunner = validationContext.getConfig().getPropertyWalkListenerRunner()
            if (schemas.isEmpty()) {
                return
            }
            for ((propertyName, propertySchema) in schemas) {
                walkSchema(executionContext, propertyName, propertySchema, node, rootNode, instanceLocation,
                    shouldValidateSchema, propertyWalkListenerRunner)
            }
        }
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
        if (schemas.isEmpty()) {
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
        let path = instanceLocation.append(propertyName.value)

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
