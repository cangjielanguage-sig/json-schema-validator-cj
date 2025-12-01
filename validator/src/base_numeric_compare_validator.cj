package jsonschemavalidator

import stdx.encoding.json.JsonValue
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
        _: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (!JsonNodeUtil.isNumber(node, getValidationContext().getConfig())) {
            return LazyHashSet<ValidationMessage>()
        }

        let compareResult = thresholdComparator.compareThreshold(node, getValidationContext().getConfig().isTypeLoose())

        if (thresholdPredicate(compareResult)) {
            return HashSet<ValidationMessage>(
                [message()
                    .setInstanceLocation(instanceLocation)
                    .setInstanceNode(node)
                    .setSchemaNode(getSchemaNode())
                    .setArguments([thresholdComparator.thresholdValue()])
                    .build()])
        }
        return LazyHashSet<ValidationMessage>()
    }

    protected func thresholdPredicate(ordering: Ordering): Bool
}
