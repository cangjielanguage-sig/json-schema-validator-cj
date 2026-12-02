package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonObject
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.ArrayList
import std.collection.map
import std.collection.collectArrayList
import std.regex.Regex
import std.regex.RegexFlag
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdxlocal.StringCacheManager
import stdxlocal.FCMPString

public class PatternPropertiesValidator <: BaseJsonValidator {
    public static const PROPERTY: String = "patternProperties"
    public static let PROPERTY_WRAPPER: FCMPString = StringCacheManager.intern(PROPERTY)
    private let schemas: ArrayList<(Regex, JsonSchema)>
    private var hasUnevaluatedPropertiesValidatorFlag: ?Bool = None

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => PatternPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN_PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.PATTERN_PROPERTIES,
        NEW_INSTANCE
    )

    /**
     * @throws JsonSchemaException when 'patternProperties' is not an object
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

        if (!schemaNode.isJsObject()) {
            throw JsonSchemaException("patternProperties must be an object node")
        }

        this.schemas = ArrayList<(Regex, JsonSchema)>()
        let object = schemaNode.asObject()
        let fields = object.getFields()
        if (fields.isEmpty()) {
            return
        }
        for ((name, node) in fields) {
            let pattern = Regex(name.value, [RegexFlag.Unicode])
            let schema = validationContext.newSchema(
                schemaLocation.append(name),
                evaluationPath.append(name),
                node,
                parentSchema
            )
            this.schemas.add((pattern, schema))
        }
    }

    // cjlint-ignore -start !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (!node.isJsObject()) {
            return
        }

        var matchedInstancePropertyNames = LazyHashSet<String>()
        let object = node.asObject()
        let fields = object.getFields()
        // [Optimization] Check execution сontext first as it is usually false
        let collectAnnotations = collectAnnotations(executionContext) || collectAnnotations() // cjlint-ignore !G.EXP.03 Right operand include side effect

        // cjlint-ignore -start !G.VAR.02
        if (!fields.isEmpty() && !this.schemas.isEmpty()) {
            for ((name, n) in fields) {
                for ((pattern, schema) in this.schemas) {
                    // cjlint-ignore -end !G.VAR.02
                    if (pattern.matches(name.value)) {
                        let path = instanceLocation.append(name)
                        let errorCountBefore = executionContext.getValidationErrors().size
                        schema.validate(executionContext, n, rootNode, path)
                        let errorCountAfter = executionContext.getValidationErrors().size

                        if (errorCountAfter == errorCountBefore) {
                            if (collectAnnotations) {
                                matchedInstancePropertyNames.add(name.value)
                            }
                        }
                    }
                }
            }
        }

        if (collectAnnotations) {
            let annotation = JsonNodeAnnotation(
                instanceLocation,
                getSchemaLocation(),
                getEvaluationPath(),
                getKeyword(),
                JsonNodeAnnotationValue.ValueOfSet(matchedInstancePropertyNames)
            )
            executionContext.getAnnotations().add(annotation)
        }
    }
    // cjlint-ignore -end !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.

    private func collectAnnotations(): Bool {
        return hasUnevaluatedPropertiesValidator()
    }

    private func hasUnevaluatedPropertiesValidator(): Bool {
        if (this.hasUnevaluatedPropertiesValidatorFlag.isNone()) {
            this.hasUnevaluatedPropertiesValidatorFlag = hasAdjacentKeywordInEvaluationPath("unevaluatedProperties")
        }
        return this.hasUnevaluatedPropertiesValidatorFlag.getOrDefault() {false}
    }

    public override func preloadJsonSchema(): Unit {
        let list = ArrayList<JsonSchema>()
        if (!this.schemas.isEmpty()) {
            for ((_, schema) in this.schemas) {
                list.add(schema)
            }
        }
        preloadJsonSchemas(list)
        collectAnnotations() // cache the flag
    }
}
