package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.core.Ordering

abstract class BaseNumericCompareValidator <: BaseNumericValidator {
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

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        if (!JsonNodeUtil.isNumber(node, getValidationContext().getConfig())) {
            return
        }

        let compareResult = thresholdComparator.compareThreshold(node, getValidationContext().getConfig().isTypeLoose())

        if (thresholdPredicate(compareResult)) {
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceLocation(instanceLocation)
                        .setInstanceNode(node)
                        .setSchemaNode(getSchemaNode())
                        .setFailFast(executionContext.isFailFast())
                        .setArguments([thresholdComparator.thresholdValue()])
                        .build())
        }
    }

    protected func thresholdPredicate(ordering: Ordering): Bool
}
