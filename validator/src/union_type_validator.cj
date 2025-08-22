package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import stdx.log.Logger
import stdx.log.getGlobalLogger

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

    // cjlint-ignore -start !G.FUN.02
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
        let localSchemas = ArrayList<JsonValidator>()
        // cjlint-ignore -start !G.VAR.02
        var sep = ""
        // cjlint-ignore -end !G.VAR.02

        for (i in 0..schemaArray.size()) {
            let node = schemaArray[i]
            let nodeType = TypeFactory.getSchemaNodeType(node)
            errorBuilder.append(sep)
            errorBuilder.append(nodeType.toString())
            sep = ", "

            localSchemas.add(
                if (node.isJsObject()) {
                    validationContext.newSchema(
                        schemaLocation.append(ValidatorTypeCodeValues.TYPE),
                        evaluationPath.append(ValidatorTypeCodeValues.TRUE),
                        node,
                        parentSchema
                    )
                } else {
                    validationContext
                        .newValidator(
                            schemaLocation.append(i.toString()),
                            evaluationPath.append(i.toString()),
                            ValidatorTypeCodeValues.TYPE,
                            node,
                            parentSchema
                        )
                        .getOrThrow() // This will never throw..
                })
        }

        errorBuilder.append(']')

        this.error = errorBuilder.toString()
        this.schemas = localSchemas.toArray()

        LOGGER.debug("Loaded UnionTypeValidator with ${localSchemas.size} schemas", [])
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        let nodeType = TypeFactory.getValueNodeType(node, validationContext.getConfig())
        var valid = false

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            for (schema in schemas) {
                let errors = schema.validate(executionContext, node, rootNode, instanceLocation)
                if (errors.isEmpty()) {
                    valid = true
                    break
                }
            }
        } finally {
            // Restore flag
            executionContext.setFailFast(failFast)
        }

        if (!valid) {
            let validationMessage = message()
                .setInstanceNode(node)
                .setInstanceLocation(instanceLocation)
                .setType("type")
                .setFailFast(executionContext.isFailFast())
                .setArguments([nodeType.toString(), error])
                .build()

            return HashSet<ValidationMessage>(validationMessage)
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04

    public override func preloadJsonSchema(): Unit {
        for (validator in schemas) {
            validator.preloadJsonSchema()
        }
    }

    public override func getKeyword(): String {
        return "type"
    }
    // cjlint-ignore -end !G.FUN.02
}
