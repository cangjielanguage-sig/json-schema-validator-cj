package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.core.Ordering

abstract class BaseNumericCompareValidator <: BaseNumericValidator {

    // cjlint-ignore -start !G.FUN.02
    public init(
        errorMessageType: ErrorMessageType,
        keyword: Keyword,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext)
    }
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.ITF.04

    protected func thresholdPredicate(ordering: Ordering): Bool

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
                if (thresholdPredicate(compare)) {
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
                if (thresholdPredicate(compare)) {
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
            if (thresholdPredicate(compare)) {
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
