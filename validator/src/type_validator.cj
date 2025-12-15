package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet

public class TypeValidator <: BaseJsonValidator {
    public static var validateCounter: Int64 = 0
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => TypeValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.TYPE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.TYPE,
        NEW_INSTANCE
    )
    private let schemaType: JsonType
    private let unionTypeValidator: ?JsonValidator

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

        schemaType = TypeFactory.getSchemaNodeType(schemaNode)

        if (schemaType == JsonType.UNION) {
            unionTypeValidator = UnionTypeValidator.NEW_INSTANCE(schemaLocation, evaluationPath, schemaNode,
                parentSchema, validationContext)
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

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (schemaType == JsonType.UNION) {
            if (let Some(unionValidator) <- unionTypeValidator) {
                unionValidator.validate(executionContext, node, rootNode, instanceLocation)
                return
            }
        }

        if (!equalsToSchemaType(node)) {
            let nodeType = TypeFactory.getValueNodeType(node)
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments(nodeType.toString(), schemaType.toString())
                        .build())
        }
    }
}
