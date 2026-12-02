package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class WriteOnlyValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => WriteOnlyValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.WRITE_ONLY),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.WRITE_ONLY,
        NEW_INSTANCE
    )

    private let writeOnly: Bool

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

        writeOnly = validationContext.getConfig().isWriteOnly()
        // LOGGER.debug("Loaded WriteOnlyValidator for property ${parentSchema?.toString() ?? String.empty} as write mode",
        //     [])
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (writeOnly) {
            let validationMessage = message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .build()
            executionContext.getValidationErrors().add(validationMessage)
        }
    }
}
