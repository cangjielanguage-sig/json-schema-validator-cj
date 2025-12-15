package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList
import std.collection.filter
import std.collection.collectArray

/**
 * JsonValidator for unevaluatedItems.
 */
public class UnevaluatedItemsValidator <: BaseJsonValidator {
    public static var validateCounter: Int64 = 0
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => UnevaluatedItemsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.UNEVALUATED_ITEMS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.UNEVALUATED_ITEMS,
        NEW_INSTANCE
    )

    private let schema: JsonSchema
    private let isMinV202012: Bool
    private static let DEFAULT_VERSION: VersionFlag = VersionFlag.V201909

    /**
     * @throws IllegalArgumentException when 'unevaluatedItems' is not a valid JSON Schema
     */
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
            VALIDATOR_KEYWORD,
            validationContext
        )

        isMinV202012 = VersionCode
            .MinV202012
            .getVersions()
            .contains(validationContext.activeDialect() ?? DEFAULT_VERSION)

        if (schemaNode.isJsObject() || schemaNode.isJsBool()) {
            schema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
        } else {
            throw IllegalArgumentException("The value of 'unevaluatedItems' MUST be a valid JSON Schema.")
        }
    }

    public override func validate( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        if (!node.isJsArray()) {
            return
        }

        logDebug(executionContext, node, rootNode, instanceLocation)

        // Keywords renamed in 2020-12 items -> prefixItems additionalItems -> items
        // cjlint-ignore -start !G.VAR.02
        let itemsKeyword = if (isMinV202012) {
            "prefixItems"
        } else {
            "items"
        }
        // cjlint-ignore -end !G.VAR.02

        // Get all the valid adjacent annotations
        let validEvaluationPathFilter = {
            a: JsonNodeAnnotation => executionContext.getResults().isValid(instanceLocation, a.getEvaluationPath())
        }

        let adjacentEvaluationPathFilter = {
            a: JsonNodeAnnotation => a.getEvaluationPath().startsWith(evaluationPath.parent())
        }

        let instanceLocationAnnotations = executionContext.getAnnotations().asMap().get(instanceLocation) ??
            ArrayList<JsonNodeAnnotation>() // cjlint-ignore !G.EXP.03 Right operand include side effect

        var valid: Bool = false
        var validCount: Int64 = 0 // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

        // This indicates whether the "unevaluatedItems" subschema was used for
        // evaluated for setting the annotation
        var evaluated: Bool = false

        // If schema is "unevaluatedItems: true" this is valid
        if (getSchemaNode().tryAsBool().getOrDefault({=> false})) {
            valid = true
            // No need to actually evaluate since the schema is true but if there are any
            // items the annotation needs to be set
            if (node.asArray().size() != 0) {
                evaluated = true
            }
        } else {
            // Get all the "items" for the instanceLocation
            var itemsList = ArrayList<JsonNodeAnnotation>()
            if (!instanceLocationAnnotations.isEmpty()) {
                for (a in instanceLocationAnnotations) {
                    if (a.getKeyword() == itemsKeyword && adjacentEvaluationPathFilter(a) && validEvaluationPathFilter(
                        a)) {
                        itemsList.add(a)
                    }
                }
            }
            let items = itemsList.toArray()
            if (items.isEmpty()) {
                // The "items" wasn't applied meaning it is unevaluated if there is content
                valid = false
            } else {
                // Annotation results for "items" keywords from multiple schemas applied to the
                // same instance location are combined by setting the combined result to true if
                // any of the values are true, and otherwise retaining the largest numerical
                // value.
                if (!items.isEmpty()) {
                    for (i in 0..items.size) {
                        let annotation = items[i]
                        match (annotation.getValue()) {
                            case JsonNodeAnnotationValue.ValueOfInt(value) =>
                                if (validCount < value) {
                                    validCount = value
                                }
                            case JsonNodeAnnotationValue.ValueOfBool(true) =>
                                // The annotation "items: true"
                                valid = true
                            case _ => ()
                        }
                    }
                }
            }
            if (!valid) {
                if (checkAdditionalItemsAnnotations(instanceLocationAnnotations, validEvaluationPathFilter,
                    adjacentEvaluationPathFilter)) {
                    valid = true
                }
            }

            if (!valid) {
                if (checkUnevaluatedItemsAnnotations(instanceLocationAnnotations, validEvaluationPathFilter,
                    adjacentEvaluationPathFilter)) {
                    valid = true
                }
            }
        }
        if (!valid) {
            // Get all the "contains" for the instanceLocation
            let contains = ArrayList<JsonNodeAnnotation>()
            if (!instanceLocationAnnotations.isEmpty()) {
                for (i in 0..instanceLocationAnnotations.size) {
                    let a = instanceLocationAnnotations[i]
                    if (a.getKeyword() == "contains" && adjacentEvaluationPathFilter(a) && validEvaluationPathFilter(a)) {
                        contains.add(a)
                    }
                }
            }

            let containsEvaluated = HashSet<Int64>() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
            var containsEvaluatedAll: Bool = false // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

            if (!contains.isEmpty()) {
                for (i in 0..contains.size) {
                    let a = contains[i]
                    match (a.getValue()) {
                        case JsonNodeAnnotationValue.ValueOfArrayListOfInt(values) =>
                            if (!values.isEmpty()) {
                                for (j in 0..values.size) {
                                    containsEvaluated.add(values[j])
                                }
                            }
                        case JsonNodeAnnotationValue.ValueOfBool(true) => containsEvaluatedAll = true
                        case _ => ()
                    }
                }
            }

            let newContext = executionContext.copy()
            let evaluated = getValidationMessages(newContext, node, instanceLocation, validCount, containsEvaluated,
                containsEvaluatedAll)
            executionContext.restoreState(newContext)
            // cjlint-ignore -start !G.VAR.02
            let validationMessages = newContext.getValidationErrors()
            if (validationMessages.isEmpty()) {
                valid = true
            } else {
                executionContext.getValidationErrors().add(all: validationMessages)
            }
            if (evaluated) {
                valid = true
            }
            // cjlint-ignore -end !G.VAR.02
        }

        // If the "unevaluatedItems" subschema is applied to any positions within the
        // instance array, it produces an annotation result of boolean true, analogous
        // to the single schema behavior of "items". If any "unevaluatedItems" keyword
        // from any subschema applied to the same instance location produces an
        // annotation value of true, then the combined result from these keywords is
        // also true.
        if (evaluated) {
            executionContext
                .getAnnotations()
                .add(
                    JsonNodeAnnotationBuilder()
                        .setInstanceLocation(instanceLocation)
                        .setEvaluationPath(evaluationPath)
                        .setSchemaLocation(schemaLocation)
                        .setKeyword("unevaluatedItems")
                        .setValue(JsonNodeAnnotationValue.ValueOfBool(true))
                        .build())
        }
    }

    public override func preloadJsonSchema(): Unit {
        schema.initializeValidators()
    }

    private func checkAdditionalItemsAnnotations(instanceLocationAnnotations: List<JsonNodeAnnotation>,
        validEvaluationPathFilter: (JsonNodeAnnotation) -> Bool,
        adjacentEvaluationPathFilter: (JsonNodeAnnotation) -> Bool): Bool {
        // Check the additionalItems annotation
        // If the "additionalItems" subschema is applied to any positions within the
        // instance array, it produces an annotation result of boolean true, analogous
        // to the single schema behavior of "items". If any "additionalItems" keyword
        // from any subschema applied to the same instance location produces an
        // annotation value of true, then the combined result from these keywords is
        // also true.

        // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/88
        // Cangjie: cjlint generates misleading warning for the variable before lambda
        let additionalItemsKeyword = if (isMinV202012) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
            "items"
        } else {
            "additionalItems"
        }
        let additionalItems = ArrayList<JsonNodeAnnotation>()
        if (!instanceLocationAnnotations.isEmpty()) {
            for (a in instanceLocationAnnotations) {
                if (a.getKeyword() == additionalItemsKeyword && adjacentEvaluationPathFilter(a) &&
                    validEvaluationPathFilter(a)) {
                    additionalItems.add(a)
                }
            }
        }
        var valid = false
        if (!additionalItems.isEmpty()) {
            for (annotation in additionalItems) {
                match (annotation.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfBool(true) =>
                        // The annotation "additionalItems: true"
                        valid = true
                    case _ => ()
                }
            }
        }
        return valid
    }

    private func checkUnevaluatedItemsAnnotations(instanceLocationAnnotations: List<JsonNodeAnnotation>,
        validEvaluationPathFilter: (JsonNodeAnnotation) -> Bool,
        adjacentEvaluationPathFilter: (JsonNodeAnnotation) -> Bool): Bool {
        // Check if there are any "unevaluatedItems" annotations
        let unevaluatedItems = ArrayList<JsonNodeAnnotation>()
        if (!instanceLocationAnnotations.isEmpty()) {
            for (a in instanceLocationAnnotations) {
                if (a.getKeyword() == "unevaluatedItems" && adjacentEvaluationPathFilter(a) &&
                    validEvaluationPathFilter(a)) {
                    unevaluatedItems.add(a)
                }
            }
        }
        var valid = false
        if (!unevaluatedItems.isEmpty()) {
            for (annotation in unevaluatedItems) {
                match (annotation.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfBool(true) =>
                        // The annotation "unevaluatedItems: true"
                        valid = true
                    case _ => ()
                }
            }
        }
        return valid
    }

    private func getValidationMessages( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext, node: JsonValue,
        instanceLocation: JsonNodePath, validCount: Int64, containsEvaluated: HashSet<Int64>, containsEvaluatedAll: Bool): Bool {
        var evaluated = false
        if (!containsEvaluatedAll) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let nodeArray = node.asArray()
            // Start evaluating from the valid count
            for (x in validCount..nodeArray.size()) {
                // The schema is either "false" or an object schema
                if (!containsEvaluated.contains(x)) {
                    if (schemaNode.tryAsBool().getOrDefault({=> false})) {
                        // All fails as "unevaluatedItems: false"
                        executionContext
                            .getValidationErrors()
                            .add(
                                message()
                                    .setInstanceNode(node)
                                    .setInstanceLocation(instanceLocation)
                                    .setArguments([x.toString()])
                                    .setFailFast(executionContext.isFailFast())
                                    .build())
                    } else {
                        // Schema errors will be reported as is
                        if (let Some(arrayItem) <- nodeArray.get(x)) {
                            schema.validate(
                                executionContext,
                                arrayItem,
                                node,
                                instanceLocation.append(x)
                            )
                        }
                    }
                    evaluated = true
                }
            }
        }
        return evaluated
    }
}
