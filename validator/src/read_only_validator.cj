package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class ReadOnlyValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    public static let newInstance: ValidatorFactory = {
        typeCode => {
            schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ReadOnlyValidator(
                typeCode,
                schemaLocation,
                evaluationPath,
                schemaNode,
                parentSchema,
                validationContext
            )
        }
    }

    private let readOnly: Bool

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

        readOnly = validationContext.getConfig().isReadOnly()
        LOGGER.debug("Loaded ReadOnlyValidator for property ${parentSchema?.toString() ?? ""} as read mode", [])
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        let result = HashSet<ValidationMessage>()

        if (readOnly) {
            result.add(message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .build())
        }

        return result
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
