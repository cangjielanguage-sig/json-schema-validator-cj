package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class ReadOnlyValidator <: BaseJsonValidator {
    public static var validateCounter: Int64 = 0
    private static let LOGGER: Logger = getGlobalLogger()

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ReadOnlyValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.READ_ONLY),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.READ_ONLY,
        NEW_INSTANCE
    )
    private let readOnly: Bool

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

        readOnly = validationContext.getConfig().isReadOnly()
        LOGGER.debug("Loaded ReadOnlyValidator for property ${parentSchema?.toString() ?? String.empty} as read mode",
            [])
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (readOnly) {
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .build())
        }
    }
}
