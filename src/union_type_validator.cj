package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.ArrayList
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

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
    private let simpleTypes: ?Array<JsonType>
    private var branchContext: ?ExecutionContext = None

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
        let typesList = ArrayList<JsonType>(schemaArray.size())
        // cjlint-ignore -start !G.VAR.02
        var sep = String.empty
        var allSimpleTypes = true
        // cjlint-ignore -end !G.VAR.02

        for (i in 0..schemaArray.size()) {
            let node = schemaArray[i]
            let nodeType = TypeFactory.getSchemaNodeType(node)
            errorBuilder.append(sep)
            errorBuilder.append(nodeType.toString())
            sep = ", "

            if (node.isJsObject()) {
                allSimpleTypes = false
                localSchemas.add(
                    validationContext.newSchema(
                        schemaLocation.append(ValidatorTypeCodeValues.TYPE_WRAPPER),
                        evaluationPath.append(ValidatorTypeCodeValues.TRUE_WRAPPER),
                        node,
                        parentSchema
                    )
                )
            } else {
                typesList.add(nodeType)
                localSchemas.add(validationContext.newValidator(
                    schemaLocation.append(StringCacheManager.intern(i.toString())),
                    evaluationPath.append(StringCacheManager.intern(i.toString())),
                    ValidatorTypeCodeValues.TYPE,
                    node,
                    parentSchema
                ).getOrThrow()) // This will never throw
            }
        }

        errorBuilder.append(']')

        this.error = errorBuilder.toString()
        this.schemas = localSchemas.toArray()
        this.simpleTypes = if (allSimpleTypes && typesList.size > 0) {
            typesList.toArray()
        } else {
            Option<Array<JsonType>>.None
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (let Some(types) <- simpleTypes) {
            validateSimpleTypes(executionContext, node, instanceLocation, types)
            return
        }
        validateFull(executionContext, node, rootNode, instanceLocation)
    }

    private func validateSimpleTypes(
        executionContext: ExecutionContext,
        node: JsonValue,
        instanceLocation: JsonNodePath,
        types: Array<JsonType>
    ): Unit {
        let nodeType = TypeFactory.getValueNodeType(node)
        let typesSize = types.size

        // Fast path: direct type match (no virtual calls, no getConfig)
        for (i in 0..typesSize) {
            if (nodeType == types[i]) {
                return
            }
        }

        // Handle integer/number coercion inline
        if (nodeType == JsonType.INTEGER) {
            for (i in 0..typesSize) {
                if (types[i] == JsonType.NUMBER) {
                    return
                }
            }
        } else if (nodeType == JsonType.NUMBER && node.isNumericIntValue()) {
            for (i in 0..typesSize) {
                if (types[i] == JsonType.INTEGER) {
                    return
                }
            }
        }

        // Slow path: full check for edge cases (null-compat, enum-schema, loose typing)
        for (i in 0..typesSize) {
            if (JsonNodeUtil.equalsToSchemaType(node, types[i], parentSchema, validationContext)) {
                return
            }
        }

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

    private func validateFull(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        var valid = false

        // Save flag as nested schema evaluation shouldn't trigger fail fast
        // cjlint-ignore -start !G.VAR.02
        let failFast = executionContext.isFailFast()
        // cjlint-ignore -end !G.VAR.02
        try {
            executionContext.setFailFast(false)
            let schemasSize = schemas.size
            if (schemasSize > 0) {
                let newContext = getOrCreateBranchContext(executionContext)
                for (i in 0..schemasSize) {
                    let schema = schemas[i]
                    schema.validate(newContext, node, rootNode, instanceLocation)
                    if (newContext.hasNoErrors()) {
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

    private func getOrCreateBranchContext(source: ExecutionContext): ExecutionContext {
        if (let Some(ctx) <- branchContext) {
            ctx.resetFrom(source)
            return ctx
        }
        let ctx = source.copy()
        branchContext = ctx
        return ctx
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
