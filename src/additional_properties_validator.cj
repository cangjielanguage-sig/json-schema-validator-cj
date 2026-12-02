package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonKind
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.List
import std.collection.forEach
import std.regex.Regex

public class AdditionalPropertiesValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => AdditionalPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ADDITIONAL_PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ADDITIONAL_PROPERTIES,
        NEW_INSTANCE
    )

    private let allowAdditionalProperties: Bool
    private let additionalPropertiesSchema: ?JsonSchema
    private let allowedProperties: HashSet<FCMPString>
    private let patternProperties: ArrayList<Regex>
    private var hasUnevaluatedPropertiesValidator: ?Bool = None

    public init( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)

        if (schemaNode.isJsBool()) {
            allowAdditionalProperties = schemaNode.tryAsBool().getOrDefault {=> false}
            additionalPropertiesSchema = None
        } else if (schemaNode.isJsObject()) {
            allowAdditionalProperties = true
            additionalPropertiesSchema = validationContext.newSchema(
                schemaLocation,
                evaluationPath,
                schemaNode,
                parentSchema
            )
        } else {
            allowAdditionalProperties = false
            additionalPropertiesSchema = None
        }

        let propertiesNode = if (let Some(parent) <- parentSchema) {
            parent.getSchemaNode().tryObjectField(PROPERTIES_WRAPPER)
        } else {
            Option<JsonObject>.None
        }

        if (let Some(properties) <- propertiesNode) {
            allowedProperties = HashSet<FCMPString>()
            let fields = properties.asObject().getFields()
            if (!fields.isEmpty()) {
                for ((key, _) in fields) {
                    allowedProperties.add(key)
                }
            }
        } else {
            allowedProperties = HashSet<FCMPString>()
        }

        let patternPropertiesNode = if (let Some(parent) <- parentSchema) {
            parent.getSchemaNode().tryObjectField(PatternPropertiesValidator.PROPERTY_WRAPPER)
        } else {
            Option<JsonObject>.None
        }

        if (let Some(patternProps) <- patternPropertiesNode) {
            patternProperties = ArrayList<Regex>()
            patternProps.tryObjectFields {
                key: FCMPString, _: JsonValue =>
                    patternProperties.add(Regex(key.value))
                    ()
            }
        } else {
            patternProperties = ArrayList<Regex>()
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        let objectNode = node.tryAsObject()
        if (objectNode.isNone()) {
            // ignore no object
            return
        }

        // [Optimization] Check execution сontext first as it is usually false
        let collectAnnotations = collectAnnotations(executionContext) || collectAnnotations()

        if (let Some(object) <- objectNode) {
            validateProperties(executionContext, object, rootNode, instanceLocation, walk)
        }

        if (collectAnnotations) {
            // if allowAdditionalProperties is true, add all the properties as evaluated.
            let matchedInstancePropertyNames: ?Set<String> = if (allowAdditionalProperties && collectAnnotations) {
                if (let Some(object) <- objectNode) {
                    let fields = object.getFields()
                    if (fields.isEmpty()) {
                        Option<Set<String>>.None
                    } else {
                        let stringKeys = HashSet<String>(fields.size)
                        for ((key, _) in fields) {
                            stringKeys.add(key.value)
                        }
                        Option<Set<String>>.Some(stringKeys)
                    }
                } else {
                    Option<Set<String>>.None
                }
            } else {
                Option<Set<String>>.None
            }
            putAnnotation(executionContext) {
                annotationBuilder => annotationBuilder
                    .setInstanceLocation(instanceLocation)
                    .setValue(
                        JsonNodeAnnotationValue.ValueOfSet(
                            matchedInstancePropertyNames.getOrDefault({=> HashSet<String>()})))
            }
        }
    }

    public func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            validate(executionContext, node, rootNode, instanceLocation, true)
            return
        }

        if (refEq(node, NULL_NODE) || node.isJsNull() || !node.isJsObject()) {
            // ignore no object
            return
        }

        // [OPT] Early exit if no additional properties schema to walk
        if (!allowAdditionalProperties || additionalPropertiesSchema.isNone()) {
            return
        }

        // Else continue walking.
        let fields = node.asObject().getFields()
        if (fields.isEmpty()) {
            return
        }

        // [OPT] Check if we have pattern properties to avoid repeated isEmpty() calls
        let hasPatternProperties = !patternProperties.isEmpty()
        let additionalSchema = if (let Some(s) <- additionalPropertiesSchema) { s } else { return } // cjlint-ignore !G.VAR.02 loop-invariant: hoisted out of the for below, per-iteration unwrap would be wasted work; Some guaranteed by the early return above

        for ((pname, _) in fields) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let pnameValue = pname.value
            // skip the context items
            if (pnameValue.startsWith("#")) {
                continue
            }
            // [OPT] Fast path: check allowedProperties first (HashSet O(1) lookup)
            if (allowedProperties.contains(pname)) {
                continue
            }
            // [OPT] Only check pattern properties if we have any
            if (hasPatternProperties && handledByPatternPropertiesUnchecked(pnameValue)) {
                continue
            }
            // Property is additional - walk it
            if (let Some(entry) <- node.tryObjectField(pname)) {
                additionalSchema.walk(
                    executionContext,
                    entry,
                    rootNode,
                    instanceLocation.append(pname),
                    shouldValidateSchema
                )
            }
        }
    }

    private func validateProperties(
        executionContext: ExecutionContext,
        node: JsonObject,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        // cjlint-ignore -start !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
        let fields = node.getFields()
        if (fields.isEmpty()) {
            return
        }

        // [OPT] Check if we have pattern properties to avoid repeated isEmpty() calls
        let hasPatternProperties = !patternProperties.isEmpty()

        for ((pname, entry) in fields) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
            // cjlint-ignore -end !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let pnameValue = pname.value
            // skip the context items
            if (pnameValue.startsWith("#")) {
                continue
            }
            // [OPT] Fast path: check allowedProperties first (HashSet O(1) lookup)
            if (allowedProperties.contains(pname)) {
                continue
            }
            // [OPT] Only check pattern properties if we have any
            if (hasPatternProperties && handledByPatternPropertiesUnchecked(pnameValue)) {
                continue
            }
            // Property is not allowed by properties or patternProperties
            if (!allowAdditionalProperties) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setProperty(pnameValue)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([pnameValue])
                            .build())
            } else {
                if (let Some(additionalSchema) <- additionalPropertiesSchema) {
                    let path = instanceLocation.append(pname)
                    if (!walk) {
                        additionalSchema.validate(executionContext, entry, rootNode, path)
                    } else {
                        additionalSchema.walk(executionContext, entry, rootNode, path, true)
                    }
                }
            }
        }
    }

    private func handledByPatternProperties(pname: String): Bool {
        if (patternProperties.isEmpty()) {
            return false
        }
        return handledByPatternPropertiesUnchecked(pname)
    }

    // [OPT] Version without isEmpty() check for use when we already know patternProperties is not empty
    private func handledByPatternPropertiesUnchecked(pname: String): Bool {
        for (i in 0..patternProperties.size) {
            if (patternProperties[i].matches(pname)) {
                return true
            }
        }
        return false
    }

    private func collectAnnotations(): Bool {
        return getHasUnevaluatedPropertiesValidator()
    }

    private func getHasUnevaluatedPropertiesValidator(): Bool {
        if (hasUnevaluatedPropertiesValidator.isNone()) {
            hasUnevaluatedPropertiesValidator = hasAdjacentKeywordInEvaluationPath("unevaluatedProperties")
        }
        return hasUnevaluatedPropertiesValidator ?? false
    }

    public override func preloadJsonSchema(): Unit {
        if (let Some(additionalSchema) <- additionalPropertiesSchema) {
            additionalSchema.initializeValidators()
        }
        collectAnnotations() // cache the flag
    }
}
