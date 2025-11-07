package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import std.collection.List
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
    private let allowedProperties: HashSet<String>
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
            parent.getSchemaNode().tryObjectField("properties")
        } else {
            Option<JsonObject>.None
        }

        if (let Some(properties) <- propertiesNode) {
            allowedProperties = HashSet<String>()
            let fields = properties.asObject().getFields()
            if (!fields.isEmpty()) {
                for ((key, _) in fields) {
                    allowedProperties.add(key)
                }
            }
        } else {
            allowedProperties = HashSet<String>()
        }

        let patternPropertiesNode = if (let Some(parent) <- parentSchema) {
            parent.getSchemaNode().tryObjectField(PatternPropertiesValidator.PROPERTY)
        } else {
            Option<JsonObject>.None
        }

        if (let Some(patternProps) <- patternPropertiesNode) {
            patternProperties = ArrayList<Regex>()
            patternProps.tryObjectFields {
                key: String, _: JsonValue =>
                    patternProperties.add(Regex(key))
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
    ): Set<ValidationMessage> {
        return validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (!node.isJsObject()) {
            // ignore no object
            return HashSet<ValidationMessage>()
        }

        let collectAnnotations = collectAnnotations() || collectAnnotations(executionContext)
        let matchedInstancePropertyNames: Box<?Set<String>> = Box(Option<Set<String>>.None) // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

        // if allowAdditionalProperties is true, add all the properties as evaluated.
        if (allowAdditionalProperties && collectAnnotations) {
            node.tryObjectFields {
                key: String, _: JsonValue =>
                    if (let Some(propertyNames) <- matchedInstancePropertyNames.value) {
                        propertyNames.add(key)
                    } else {
                        let newSet = HashSet<String>()
                        newSet.add(key)
                        matchedInstancePropertyNames.value = newSet
                    }
                    ()
            }
        }

        let errors = validateProperties(executionContext, node, rootNode, instanceLocation, walk)

        if (collectAnnotations) {
            putAnnotation(executionContext) {
                annotationBuilder => annotationBuilder
                    .setInstanceLocation(instanceLocation)
                    .setValue(
                        JsonNodeAnnotationValue.ValueOfSet(
                            matchedInstancePropertyNames.value.getOrDefault({=> HashSet<String>()})))
            }
        }

        return errors
    }

    public func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Set<ValidationMessage> {
        if (shouldValidateSchema && !refEq(node, NULL_NODE)) {
            return validate(executionContext, node, rootNode, instanceLocation, true)
        }

        if (refEq(node, NULL_NODE) || node.isJsNull() || !node.isJsObject()) {
            // ignore no object
            return HashSet<ValidationMessage>()
        }

        // Else continue walking.
        let fields = node.asObject().getFields()
        if (fields.isEmpty()) {
            return HashSet<ValidationMessage>()
        }
        for ((pname, _) in fields) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            // skip the context items
            if (pname.startsWith("#")) {
                continue
            }
            // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
            // Splitting && operation to two "if" opeartions reduces code readability.
            if (!allowedProperties.contains(pname) && !handledByPatternProperties(pname)) { // cjlint-ignore !G.EXP.03
                if (allowAdditionalProperties) {
                    // cjlint-ignore -start !G.VAR.02
                    if (let Some(additionalSchema) <- additionalPropertiesSchema) {
                        // cjlint-ignore -end !G.VAR.02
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
            }
        }
        return HashSet<ValidationMessage>()
    }

    private func validateProperties(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        var errors = LazyHashSet<ValidationMessage>()

        // cjlint-ignore -start !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
        let fields = node.asObject().getFields()
        if (fields.isEmpty()) {
            return errors
        }
        for ((pname, entry) in fields) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
            // cjlint-ignore -end !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            // skip the context items
            if (pname.startsWith("#")) {
                continue
            }
            // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
            // Splitting && operation to two "if" opeartions reduces code readability.
            if (!allowedProperties.contains(pname) && !handledByPatternProperties(pname)) { // cjlint-ignore !G.EXP.03
                if (!allowAdditionalProperties) {
                    errors.add(
                        message()
                            .setInstanceNode(node)
                            .setProperty(pname)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([pname])
                            .build())
                } else {
                    if (let Some(additionalSchema) <- additionalPropertiesSchema) {
                        let results = if (!walk) {
                            additionalSchema.validate(executionContext, entry, rootNode, instanceLocation.append(pname))
                        } else {
                            additionalSchema.walk(executionContext, entry, rootNode, instanceLocation.append(pname),
                                true)
                        }
                        if (!results.isEmpty()) {
                            errors.add(all: results)
                        }
                    }
                }
            }
        }
        return errors
    }

    private func handledByPatternProperties(pname: String): Bool {
        if (patternProperties.isEmpty()) {
            return false
        }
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
