package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

public class TypeValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => TypeValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.TYPE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.TYPE,
        newInstance
    )
    private let schemaType: JsonType
    private let unionTypeValidator: ?JsonValidator

    // cjlint-ignore -start !G.FUN.02
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, validatorKeyword,
            validationContext)

        schemaType = TypeFactory.getSchemaNodeType(schemaNode)

        if (schemaType == JsonType.UNION) {
            //TODO: Check if it is correct (validator creation through validationContext.newValidator).
            unionTypeValidator = validationContext.newValidator(
                schemaLocation,
                evaluationPath,
                ValidatorTypeCodeValues.UNION_TYPE,
                schemaNode,
                parentSchema
            )
        } else {
            unionTypeValidator = None
        }
    }

    public func getSchemaType(): JsonType {
        schemaType
    }

    public func equalsToSchemaType(node: JsonValue): Bool {
        JsonNodeUtil.equalsToSchemaType(node, schemaType, parentSchema, validationContext)
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        if (node == NULL_NODE) {
            return HashSet<ValidationMessage>()
        }
        if (schemaType == JsonType.UNION) {
            if (let Some(unionValidator) <- unionTypeValidator) {
                return unionValidator.validate(executionContext, node, rootNode, instanceLocation)
            }
        }

        if (!equalsToSchemaType(node)) {
            let nodeType = TypeFactory.getValueNodeType(node, validationContext.getConfig())
            let validationMessage = message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setFailFast(executionContext.isFailFast())
                .setArguments(nodeType.toString(), schemaType.toString())
                .build()
            return HashSet<ValidationMessage>(validationMessage)
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
