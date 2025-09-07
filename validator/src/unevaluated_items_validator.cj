package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList
import std.collection.filter
import std.collection.forEach
import std.collection.collectArray

/**
 * JsonValidator for unevaluatedItems.
 */
public class UnevaluatedItemsValidator <: BaseJsonValidator {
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
    ): Set<ValidationMessage> {
        if (!node.isJsArray()) {
            return HashSet<ValidationMessage>()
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

        let valid: Box<Bool> = Box<Bool>(false)
        let validCount: Box<Int64> = Box<Int64>(0) // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

        // This indicates whether the "unevaluatedItems" subschema was used for
        // evaluated for setting the annotation
        let evaluated: Box<Bool> = Box<Bool>(false)

        // If schema is "unevaluatedItems: true" this is valid
        if (getSchemaNode().tryAsBool().getOrDefault({=> false})) {
            valid.value = true
            // No need to actually evaluate since the schema is true but if there are any
            // items the annotation needs to be set
            if (node.asArray().size() != 0) {
                evaluated.value = true
            }
        } else {
            // Get all the "items" for the instanceLocation
            let items = instanceLocationAnnotations |> filter {a: JsonNodeAnnotation => a.getKeyword() == itemsKeyword} |>
                filter(adjacentEvaluationPathFilter) |> filter(validEvaluationPathFilter) |> collectArray
            if (items.isEmpty()) {
                // The "items" wasn't applied meaning it is unevaluated if there is content
                valid.value = false
            } else {
                // Annotation results for "items" keywords from multiple schemas applied to the
                // same instance location are combined by setting the combined result to true if
                // any of the values are true, and otherwise retaining the largest numerical
                // value.
                items |>
                    forEach {
                    annotation: JsonNodeAnnotation => match (annotation.getValue()) {
                        case JsonNodeAnnotationValue.ValueOfInt(value) =>
                            if (validCount.value < value) {
                                validCount.value = value
                            }
                        case JsonNodeAnnotationValue.ValueOfBool(true) =>
                            // The annotation "items: true"
                            valid.value = true
                        case _ => ()
                    }
                }
            }

            if (!valid.value) {
                checkAdditionalItemsAnnotations(instanceLocationAnnotations, validEvaluationPathFilter,
                    adjacentEvaluationPathFilter, valid)
            }

            if (!valid.value) {
                checkUnevaluatedItemsAnnotations(instanceLocationAnnotations, validEvaluationPathFilter,
                    adjacentEvaluationPathFilter, valid)
            }
        }

        var messages: ?Set<ValidationMessage> = None
        if (!valid.value) {
            // Get all the "contains" for the instanceLocation
            let contains = instanceLocationAnnotations |> filter {a: JsonNodeAnnotation => a.getKeyword() == "contains"} |>
                filter(adjacentEvaluationPathFilter) |> filter(validEvaluationPathFilter)

            let containsEvaluated = HashSet<Int64>() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
            let containsEvaluatedAll: Box<Bool> = Box<Bool>(false) // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

            contains |>
                forEach {
                a: JsonNodeAnnotation => match (a.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfArrayListOfInt(values) => values |>
                        forEach {v => containsEvaluated.add(v)}
                    case JsonNodeAnnotationValue.ValueOfBool(true) => containsEvaluatedAll.value = true
                    case _ => ()
                }
            }

            messages = getValidationMessages(executionContext, node, instanceLocation, validCount, containsEvaluated,
                containsEvaluatedAll, {=> evaluated.value = true})
            // cjlint-ignore -start !G.VAR.02
            if (messages?.isEmpty() == true) {
                valid.value = true
            }
            // cjlint-ignore -end !G.VAR.02
        }

        // If the "unevaluatedItems" subschema is applied to any positions within the
        // instance array, it produces an annotation result of boolean true, analogous
        // to the single schema behavior of "items". If any "unevaluatedItems" keyword
        // from any subschema applied to the same instance location produces an
        // annotation value of true, then the combined result from these keywords is
        // also true.
        if (evaluated.value) {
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

        if (let Some(m) <- messages) {
            return m
        } else {
            return HashSet<ValidationMessage>()
        }
    }

    public override func preloadJsonSchema(): Unit {
        schema.initializeValidators()
    }

    private func checkAdditionalItemsAnnotations(instanceLocationAnnotations: List<JsonNodeAnnotation>,
        validEvaluationPathFilter: (JsonNodeAnnotation) -> Bool,
        adjacentEvaluationPathFilter: (JsonNodeAnnotation) -> Bool, valid: Box<Bool>): Unit {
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
        let additionalItems = instanceLocationAnnotations |>
            filter {a: JsonNodeAnnotation => a.getKeyword() == additionalItemsKeyword} |> filter(
            adjacentEvaluationPathFilter) |> filter(validEvaluationPathFilter)

        additionalItems |>
            forEach {
            annotation: JsonNodeAnnotation => match (annotation.getValue()) {
                case JsonNodeAnnotationValue.ValueOfBool(true) =>
                    // The annotation "additionalItems: true"
                    valid.value = true
                case _ => ()
            }
        }
    }

    private func checkUnevaluatedItemsAnnotations(instanceLocationAnnotations: List<JsonNodeAnnotation>,
        validEvaluationPathFilter: (JsonNodeAnnotation) -> Bool,
        adjacentEvaluationPathFilter: (JsonNodeAnnotation) -> Bool, valid: Box<Bool>): Unit {
        // Check if there are any "unevaluatedItems" annotations
        let unevaluatedItems = instanceLocationAnnotations |>
            filter {a: JsonNodeAnnotation => a.getKeyword() == "unevaluatedItems"} |> filter(
            adjacentEvaluationPathFilter) |> filter(validEvaluationPathFilter)

        unevaluatedItems |>
            forEach {
            annotation: JsonNodeAnnotation => match (annotation.getValue()) {
                case JsonNodeAnnotationValue.ValueOfBool(true) =>
                    // The annotation "unevaluatedItems: true"
                    valid.value = true
                case _ => ()
            }
        }
    }

    private func getValidationMessages( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext, node: JsonValue,
        instanceLocation: JsonNodePath, validCount: Box<Int64>, containsEvaluated: HashSet<Int64>,
        containsEvaluatedAll: Box<Bool>, changeEvaluated: () -> Unit): HashSet<ValidationMessage> {
        let messages = HashSet<ValidationMessage>()
        if (!containsEvaluatedAll.value) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let nodeArray = node.asArray()
            // Start evaluating from the valid count
            for (x in validCount.value..nodeArray.size()) {
                // The schema is either "false" or an object schema
                if (!containsEvaluated.contains(x)) {
                    if (schemaNode.tryAsBool().getOrDefault({=> false})) {
                        // All fails as "unevaluatedItems: false"
                        messages.add(
                            message()
                                .setInstanceNode(node)
                                .setInstanceLocation(instanceLocation)
                                .setArguments([x.toString()])
                                .setFailFast(executionContext.isFailFast())
                                .build())
                    } else {
                        // Schema errors will be reported as is
                        if (let Some(arrayItem) <- nodeArray.get(x)) {
                            messages.add(
                                all: schema.validate(
                                    executionContext,
                                    arrayItem,
                                    node,
                                    instanceLocation.append(x)
                                )
                            )
                        }
                    }
                    changeEvaluated()
                }
            }
        }
        return messages
    }
}
