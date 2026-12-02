package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.Map
import std.collection.ArrayList
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

// cjlint-ignore -start !G.VAR.02

public class PropertiesValidator <: BaseJsonValidator {
    public static const PROPERTY: String = "properties"

    private let schemas: HashMap<FCMPString, JsonSchema>
    // Open-addressing probe table mirroring `schemas` (insertion order kept
    // by the idx arrays; iteration still goes through `schemas` to preserve
    // the existing traversal order). Probing uses the cached FCMPString
    // content hash plus reference equality over interned instances, which
    // skips the generic HashMap hash/equals interface dispatch on the hot
    // validate path. Misses stop at the first empty slot (load <= 0.5).
    private let propKeys: Array<FCMPString>
    private let propSchemas: Array<JsonSchema>
    private let hashSlots: Array<Int64>
    private let hashMask: Int64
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

        // Build into locals first: member access is restricted until all
        // non-default-initialized members are assigned.
        let localSchemas = HashMap<FCMPString, JsonSchema>()
        let keyList = ArrayList<FCMPString>()
        let schemaList = ArrayList<JsonSchema>()

        schemaNode.tryObjectFields {
            pname: FCMPString, pvalue: JsonValue =>
                let propertySchema = validationContext.newSchema(
                    schemaLocation.append(pname),
                    evaluationPath.append(pname),
                    pvalue,
                    parentSchema
                )
                localSchemas.add(pname, propertySchema)
                keyList.add(pname)
                schemaList.add(propertySchema)
        }
        schemas = localSchemas
        schemasSize = localSchemas.size
        let keyArr = keyList.toArray()
        let schemaArr = schemaList.toArray()
        propKeys = keyArr
        propSchemas = schemaArr

        // Open-addressing slots at load factor <= 0.5 (miss probe stops at
        // the first empty slot; minimum capacity 8).
        let n = localSchemas.size
        var cap: Int64 = 8
        while (cap < n * 2) {
            cap = cap * 2
        }
        let mask: Int64 = cap - 1
        let slots = Array<Int64>(cap, repeat: -1)
        for (idx in 0..n) {
            var slot = keyArr[idx].cachedHash() & mask
            while (slots[slot] >= 0) {
                slot = (slot + 1) & mask
            }
            slots[slot] = idx
        }
        hashSlots = slots
        hashMask = mask
    }

    /**
     * Probes the property schemas by key through the open-addressing mirror
     * table: cached content hash -> slot walk with reference equality.
     * Semantics match `schemas.get(key)` because FCMPString equality is
     * reference equality over interned instances and both lookups miss on
     * non-interned content-equal keys.
     */
    private func findSchemaBy(propertyName: FCMPString): ?JsonSchema {
        let idx = probeIndex(propertyName)
        if (idx >= 0) {
            return Some(this.propSchemas[idx])
        }
        return None
    }

    /**
     * Probes the open-addressing table for the property index; -1 on miss.
     * Shared by the schema lookup and the path-reuse cache.
     */
    private func probeIndex(propertyName: FCMPString): Int64 {
        let slots = this.hashSlots
        let keys = this.propKeys
        let mask = this.hashMask
        var slot = propertyName.cachedHash() & mask
        var idx = slots[slot]
        while (idx >= 0) {
            if (refEq(keys[idx], propertyName)) {
                return idx
            }
            slot = (slot + 1) & mask
            idx = slots[slot]
        }
        return -1
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        let needAnnotations = collectAnnotations(executionContext) || collectAnnotations()
        if (schemasSize == 0 || !node.isJsObject()) {
            if (needAnnotations) {
                emitEmptyAnnotation(executionContext, instanceLocation)
            }
            return
        }

        let n = node.asObject()
        let fields = n.getFields()

        if (!needAnnotations) {
            if (schemasSize < fields.size) {
                for (idx in 0..schemasSize) {
                    let propertyName = propKeys[idx]
                    if (let Some(propertyNode) <- n.get(propertyName)) {
                        propSchemas[idx].validate(executionContext, propertyNode, rootNode,
                            instanceLocation.append(propertyName))
                    }
                }
            } else {
                for ((propertyName, propertyNode) in fields) {
                    let idx = probeIndex(propertyName)
                    if (idx >= 0) {
                        propSchemas[idx].validate(executionContext, propertyNode, rootNode,
                            instanceLocation.append(propertyName))
                    }
                }
            }
            return
        }

        var matchedInstancePropertyNames = HashSet<String>(schemasSize)
        if (schemasSize < fields.size) {
            for (idx in 0..schemasSize) {
                let propertyName = propKeys[idx]
                if (let Some(propertyNode) <- n.get(propertyName)) {
                    matchedInstancePropertyNames.add(propertyName.value)
                    propSchemas[idx].validate(executionContext, propertyNode, rootNode,
                        instanceLocation.append(propertyName))
                }
            }
        } else {
            for ((propertyName, propertyNode) in fields) {
                let idx = probeIndex(propertyName)
                if (idx >= 0) {
                    matchedInstancePropertyNames.add(propertyName.value)
                    propSchemas[idx].validate(executionContext, propertyNode, rootNode,
                        instanceLocation.append(propertyName))
                }
            }
        }
        emitAnnotation(executionContext, instanceLocation, matchedInstancePropertyNames)
    }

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
