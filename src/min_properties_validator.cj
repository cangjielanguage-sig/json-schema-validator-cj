package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

public class MinPropertiesValidator <: BaseJsonValidator {
    private let minProperties: Int

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MIN_PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MIN_PROPERTIES,
        NEW_INSTANCE
    )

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
        minProperties = schemaNode.castNumericAsInt() ?? 0
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        if (node.isJsObject()) {
            let object = node.asObject()
            if (object.size() < this.minProperties) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceLocation(instanceLocation)
                            .setInstanceNode(node)
                            .setSchemaNode(getSchemaNode())
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([this.minProperties])
                            .build())
            }
        }
    }
}
