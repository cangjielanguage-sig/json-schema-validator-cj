package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.core.Ordering

public class ExclusiveMaximumValidator <: BaseNumericValidator {
    public static let newInstance: ValidatorFactory = {
        typeCode => {
            schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ExclusiveMaximumValidator(
                typeCode,
                schemaLocation,
                evaluationPath,
                schemaNode,
                parentSchema,
                validationContext
            )
        }
    }

    // cjlint-ignore -start !G.FUN.02
    public init(
        typeCode: ValidatorTypeCode,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, typeCode, validationContext)
        if (!schemaNode.isJsNumber()) {
            throw JsonSchemaException("exclusiveMaximum value is not a number")
        }
    }
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.ITF.04

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (!JsonNodeUtil.isNumber(node, getValidationContext().getConfig())) {
            return HashSet<ValidationMessage>()
        }
        if (node.isJsNumber()) {
            if (node.isJsInt()) {
                let (compare, nodeIntValue) = compareIntThreshold(node)
                if (compare == Ordering.EQ || compare == Ordering.GT) {
                    return HashSet<ValidationMessage>(
                        [message()
                            .setInstanceLocation(instanceLocation)
                            .setInstanceNode(node)
                            .setSchemaNode(getSchemaNode())
                            .setArguments([nodeIntValue.toString(), schemaThresholdInt.toString()])
                            .build()])
                }
            }
            if (node.isJsFloat()) {
                let (compare, nodeFloatValue) = compareFloatThreshold(node)
                if (compare == Ordering.EQ || compare == Ordering.GT) {
                    return HashSet<ValidationMessage>(
                        [message()
                            .setInstanceLocation(instanceLocation)
                            .setInstanceNode(node)
                            .setSchemaNode(getSchemaNode())
                            .setArguments([nodeFloatValue.toString(), schemaThresholdFloat.toString()])
                            .build()])
                }
            }
        }
        if (node.isJsString()) {
            let (compare, nodeFloatValue) = compareStringThreshold(node)
            if (compare == Ordering.EQ || compare == Ordering.GT) {
                return HashSet<ValidationMessage>(
                    [message()
                        .setInstanceLocation(instanceLocation)
                        .setInstanceNode(node)
                        .setSchemaNode(getSchemaNode())
                        .setArguments([this.schemaThresholdFloat.toString(), nodeFloatValue.toString()])
                        .build()])
            }
        }
        return HashSet<ValidationMessage>()
    }

    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.01`
}
