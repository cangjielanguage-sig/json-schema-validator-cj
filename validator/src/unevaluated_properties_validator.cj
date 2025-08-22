package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.List
import std.collection.ArrayList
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

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.01
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (!node.isJsObject()) {
            return HashSet<ValidationMessage>()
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
            ArrayList<JsonNodeAnnotation>()

        var evaluatedProperties = HashSet<String>() // The properties that unevaluatedProperties schema
        var existingEvaluatedProperties = HashSet<String>()

        // Get all the "properties" for the instanceLocation
        let properties = instanceLocationAnnotations |>
            filter {
            a => a.getKeyword() == "properties" && adjacentEvaluationPathFilter(a) && validEvaluationPathFilter(a)
        }
        for (annotation in properties) {
            match (annotation.getValue()) {
                case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                case _ => ()
            }
        }

        // Get all the "patternProperties" for the instanceLocation
        let patternProperties = instanceLocationAnnotations |>
            filter {
            a => a.getKeyword() == "patternProperties" && adjacentEvaluationPathFilter(a) && validEvaluationPathFilter(
                a)
        }
        for (annotation in patternProperties) {
            match (annotation.getValue()) {
                case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                case _ => ()
            }
        }

        // Get all the "additionalProperties" for the instanceLocation
        let additionalProperties = instanceLocationAnnotations |>
            filter {
            a => a.getKeyword() == "additionalProperties" && adjacentEvaluationPathFilter(a) &&
                validEvaluationPathFilter(a)
        }
        for (annotation in additionalProperties) {
            match (annotation.getValue()) {
                case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                case _ => ()
            }
        }

        // Get all the "unevaluatedProperties" for the instanceLocation
        let unevaluatedProperties = instanceLocationAnnotations |>
            filter {
            a => a.getKeyword() == "unevaluatedProperties" && adjacentEvaluationPathFilter(a) &&
                validEvaluationPathFilter(a)
        }
        for (annotation in unevaluatedProperties) {
            match (annotation.getValue()) {
                case JsonNodeAnnotationValue.ValueOfSet(value) => existingEvaluatedProperties.add(all: value)
                case _ => ()
            }
        }

        var messages = HashSet<ValidationMessage>()
        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            for ((fieldName, _) in node.asObject().getFields()) {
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
        } finally {
            executionContext.setFailFast(failFast) // restore flag
        }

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

        return if (messages.isEmpty()) {
            HashSet<ValidationMessage>()
        } else {
            messages
        }
    }
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.ITF.04
}
