package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdx.FCMPString
import stdx.StringCacheManager

public class UnionTypeValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => UnionTypeValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.UNION_TYPE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.UNION_TYPE,
        NEW_INSTANCE
    )
    private let schemas: Array<JsonValidator>
    private let error: String

    /**
     * @throws JsonSchemaException when union type definition is invalid
     */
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

        let errorBuilder = StringBuilder()
        errorBuilder.append('[')

        if (!schemaNode.isJsArray()) {
            throw JsonSchemaException("Expected array for type property on Union Type Definition.")
        }

        let schemaArray = schemaNode.asArray()
        let localSchemas = ArrayList<JsonValidator>(schemaArray.size())
        // cjlint-ignore -start !G.VAR.02
        var sep = String.empty
        // cjlint-ignore -end !G.VAR.02

        for (i in 0..schemaArray.size()) {
            let node = schemaArray[i]
            let nodeType = TypeFactory.getSchemaNodeType(node)
            errorBuilder.append(sep)
            errorBuilder.append(nodeType.toString())
            sep = ", "

            localSchemas.add(if (node.isJsObject()) {
                validationContext.newSchema(
                    schemaLocation.append(ValidatorTypeCodeValues.TYPE_WRAPPER),
                    evaluationPath.append(ValidatorTypeCodeValues.TRUE_WRAPPER),
                    node,
                    parentSchema
                )
            } else {
                validationContext.newValidator(
                    schemaLocation.append(StringCacheManager.intern(i.toString())),
                    evaluationPath.append(StringCacheManager.intern(i.toString())),
                    ValidatorTypeCodeValues.TYPE,
                    node,
                    parentSchema
                ).getOrThrow() // This will never throw
            })
        }

        errorBuilder.append(']')

        this.error = errorBuilder.toString()
        this.schemas = localSchemas.toArray()

        // LOGGER.debug("Loaded UnionTypeValidator with ${localSchemas.size} schemas", [])
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        var valid = false

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            let schemasSize = schemas.size
            if (schemasSize > 0) {
                let newContext = executionContext.copy()
                for (i in 0..schemasSize) {
                    let schema = schemas[i]
                    schema.validate(newContext, node, rootNode, instanceLocation)
                    if (newContext.getValidationErrors().isEmpty()) {
                        valid = true
                        break
                    } else {
                        newContext.getValidationErrors().clear()
                    }
                }
                executionContext.restoreState(newContext)
            }
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)
        }

        if (!valid) {
            let nodeType = TypeFactory.getValueNodeType(node)
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setType("type")
                        .setFailFast(executionContext.isFailFast())
                        .setArguments([nodeType.toString(), error])
                        .build())
        }
    }

    public override func preloadJsonSchema(): Unit {
        for (validator in schemas) {
            validator.preloadJsonSchema()
        }
    }

    public override func getKeyword(): String {
        return "type"
    }
}
