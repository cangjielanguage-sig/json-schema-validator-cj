package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

public class MaxPropertiesValidator <: BaseJsonValidator {
    private let maxProperties: Int

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MaxPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_PROPERTIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MAX_PROPERTIES,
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
        maxProperties = schemaNode.castNumericAsInt() ?? Int.Max
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        if (node.isJsObject()) {
            let object = node.asObject()
            if (object.size() > this.maxProperties) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceLocation(instanceLocation)
                            .setInstanceNode(node)
                            .setSchemaNode(getSchemaNode())
                            .setFailFast(executionContext.isFailFast())
                            .setArguments([this.maxProperties])
                            .build())
            }
        }
    }
}
