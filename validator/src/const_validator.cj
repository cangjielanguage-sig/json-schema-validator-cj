package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

public class ConstValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        typeCode => {
            schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ConstValidator(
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

        if (schemaNode.tryAsInt() != node.tryAsInt()) {
            result.add(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setFailFast(executionContext.isFailFast())
                    .setArguments(schemaNode.tryAsString(), node.tryAsString())
                    .build())
        } else if (schemaNode.toString() != node.toString()) {
            result.add(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setArguments(schemaNode.tryAsString(), node.tryAsString())
                    .build())
        }
        return result
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
