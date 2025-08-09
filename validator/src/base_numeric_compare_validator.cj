package jsonschemavalidator

import stdx.encoding.json.JsonValue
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
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        if (!JsonNodeUtil.isNumber(node, getValidationContext().getConfig())) {
            return HashSet<ValidationMessage>()
        }

        let compareResult = thresholdComparator.compareThreshold(node, getValidationContext().getConfig().isTypeLoose())

        if (thresholdPredicate(compareResult)) {
            return HashSet<ValidationMessage>([
                    message()
                    .setInstanceLocation(instanceLocation)
                    .setInstanceNode(node)
                    .setSchemaNode(getSchemaNode())
                    .setArguments([ thresholdComparator.thresholdValue() ])
                    .build() ])
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.01`

    protected func thresholdPredicate(ordering: Ordering): Bool
}
