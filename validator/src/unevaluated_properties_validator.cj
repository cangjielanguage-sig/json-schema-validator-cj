package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList
import std.collection.List
import std.collection.filter

public class UnevaluatedPropertiesValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => UnevaluatedPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.UNEVALUATED_PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.UNEVALUATED_PROPERTIES,
        NEW_INSTANCE
    )

    private let schema: JsonSchema

    /**
     * @throws IllegalArgumentException when 'unevaluatedProperties' is not a valid JSON Schema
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

        if (schemaNode.isJsObject() || schemaNode.isJsBool()) {
            schema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
        } else {
            throw IllegalArgumentException("The value of 'unevaluatedProperties' MUST be a valid JSON Schema.")
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (!node.isJsObject()) {
            return LazyHashSet<ValidationMessage>()
        }

        logDebug(executionContext, node, rootNode, instanceLocation)

        // Get all the valid adjacent annotations
        let validEvaluationPathFilter = {
            a: JsonNodeAnnotation => executionContext.getResults().isValid(instanceLocation, a.getEvaluationPath())
        }

        let adjacentEvaluationPathFilter = {
            a: JsonNodeAnnotation => a.getEvaluationPath().startsWith(evaluationPath.parent())
        }

        let instanceLocationAnnotations = executionContext.getAnnotations().asMap().get(instanceLocation) ??
            ArrayList<JsonNodeAnnotation>() // cjlint-ignore !G.EXP.03 Right operand include side effect

        var evaluatedProperties = HashSet<String>() // The properties that unevaluatedProperties schema
        var existingEvaluatedProperties = getExistingEvaluatedProperties(instanceLocationAnnotations,
            validEvaluationPathFilter, adjacentEvaluationPathFilter)
        var messages = getValidationMessages(executionContext, node, instanceLocation, evaluatedProperties,
            existingEvaluatedProperties)
        executionContext
            .getAnnotations()
            .add(
                JsonNodeAnnotationBuilder()
                    .setInstanceLocation(instanceLocation)
                    .setEvaluationPath(evaluationPath)
                    .setSchemaLocation(schemaLocation)
                    .setKeyword(getKeyword())
                    .setValue(JsonNodeAnnotationValue.ValueOfSet(evaluatedProperties))
                    .build())

        return messages
    }

    private func getExistingEvaluatedProperties(instanceLocationAnnotations: List<JsonNodeAnnotation>,
        validEvaluationPathFilter: (JsonNodeAnnotation) -> Bool,
        adjacentEvaluationPathFilter: (JsonNodeAnnotation) -> Bool): HashSet<String> {
        var existingEvaluatedProperties = HashSet<String>()

        // Get all the "properties" for the instanceLocation
        let properties = ArrayList<JsonNodeAnnotation>()
        if (!instanceLocationAnnotations.isEmpty()) {
            for (i in 0..instanceLocationAnnotations.size) {
                let a = instanceLocationAnnotations[i]
                if (a.getKeyword() == "properties" && adjacentEvaluationPathFilter(a) && validEvaluationPathFilter(a)) {
                    properties.add(a)
                }
            }
        }
        if (!properties.isEmpty()) {
            for (i in 0..properties.size) {
                let annotation = properties[i]
                match (annotation.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                    case _ => ()
                }
            }
        }

        // Get all the "patternProperties" for the instanceLocation
        let patternProperties = ArrayList<JsonNodeAnnotation>()
        if (!instanceLocationAnnotations.isEmpty()) {
            for (i in 0..instanceLocationAnnotations.size) {
                let a = instanceLocationAnnotations[i]
                if (a.getKeyword() == "patternProperties" && adjacentEvaluationPathFilter(a) &&
                    validEvaluationPathFilter(a)) {
                    patternProperties.add(a)
                }
            }
        }
        if (!patternProperties.isEmpty()) {
            for (i in 0..patternProperties.size) {
                let annotation = patternProperties[i]
                match (annotation.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                    case _ => ()
                }
            }
        }

        // Get all the "additionalProperties" for the instanceLocation
        let additionalProperties = ArrayList<JsonNodeAnnotation>()
        if (!instanceLocationAnnotations.isEmpty()) {
            for (i in 0..instanceLocationAnnotations.size) {
                let a = instanceLocationAnnotations[i]
                if (a.getKeyword() == "additionalProperties" && adjacentEvaluationPathFilter(a) &&
                    validEvaluationPathFilter(a)) {
                    additionalProperties.add(a)
                }
            }
        }
        if (!additionalProperties.isEmpty()) {
            for (i in 0..additionalProperties.size) {
                let annotation = additionalProperties[i]
                match (annotation.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                    case _ => ()
                }
            }
        }

        // Get all the "unevaluatedProperties" for the instanceLocation
        let unevaluatedProperties = ArrayList<JsonNodeAnnotation>()
        if (!instanceLocationAnnotations.isEmpty()) {
            for (i in 0..instanceLocationAnnotations.size) {
                let a = instanceLocationAnnotations[i]
                if (a.getKeyword() == "unevaluatedProperties" && adjacentEvaluationPathFilter(a) &&
                    validEvaluationPathFilter(a)) {
                    unevaluatedProperties.add(a)
                }
            }
        }
        if (!unevaluatedProperties.isEmpty()) {
            for (i in 0..unevaluatedProperties.size) {
                let annotation = unevaluatedProperties[i]
                match (annotation.getValue()) {
                    case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                    case _ => ()
                }
            }
        }

        return existingEvaluatedProperties
    }

    private func getValidationMessages(executionContext: ExecutionContext, node: JsonValue,
        instanceLocation: JsonNodePath, evaluatedProperties: HashSet<String>,
        existingEvaluatedProperties: HashSet<String>): Set<ValidationMessage> {
        let messages = LazyHashSet<ValidationMessage>()
        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/86
        // Cangjie: cjlint generates misleading warning for the variable before the try block
        let failFast = executionContext.isFailFast() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
        try {
            executionContext.setFailFast(false)
            let fields = node.asObject().getFields()
            if (!fields.isEmpty()) {
                for ((fieldName, _) in fields) {
                    if (!existingEvaluatedProperties.contains(fieldName)) {
                        evaluatedProperties.add(fieldName)
                        if (schemaNode.isJsBool() && schemaNode.tryAsBool() == false) {
                            // All fails as "unevaluatedProperties: false"
                            messages.add(
                                message()
                                    .setInstanceNode(node)
                                    .setInstanceLocation(instanceLocation)
                                    .setProperty(fieldName)
                                    .setArguments([fieldName])
                                    .setFailFast(executionContext.isFailFast())
                                    .build())
                        } else {
                            // Schema errors will be reported as is
                            if (let Some(fieldValue) <- node.tryNestedField(fieldName)) {
                                messages.add(
                                    all: schema.validate(executionContext, fieldValue, node,
                                        instanceLocation.append(fieldName)))
                            }
                        }
                    }
                }
            }
        } finally {
            executionContext.setFailFast(failFast) // restore flag
        }
        return messages
    }
}
