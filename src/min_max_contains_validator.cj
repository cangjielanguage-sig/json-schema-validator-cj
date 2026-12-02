package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import std.collection.map
import std.collection.collectHashSet
import stdxlocal.StringCacheManager

type Analysis = (String, JsonValue)

public open class MinMaxContainsValidator <: BaseJsonValidator {
    private var minContains: Int = 1
    private var maxContains: Int = Int.Max
    private let analysis = ArrayList<Analysis>(3)

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinMaxContainsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_CONTAINS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MAX_CONTAINS,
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
        this(errorMessageType, VALIDATOR_KEYWORD, schemaLocation, evaluationPath, schemaNode, parentSchema,
            validationContext)
    }

    public init(
        errorMessageType: ErrorMessageType,
        keyword: Keyword,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext)

        if (let Some(parentSchema) <- parentSchema) {
            if (parentSchema.getSchemaNode().isJsObject()) {
                let minContains = parentSchema
                    .getSchemaNode()
                    .tryCastNumericAsIntField(ValidatorTypeCodeValues.MIN_CONTAINS_WRAPPER)
                if (let Some(minContains) <- minContains) {
                    if (minContains < 0 ||
                        !parentSchema
                        .getSchemaNode()
                        .tryNestedField(ValidatorTypeCodeValues.MIN_CONTAINS_WRAPPER)
                        .isNumericIntValue()) {
                        this.analysis.add(("minContains", parentSchema.getSchemaNode()))
                    } else {
                        this.minContains = minContains
                    }
                } else if (parentSchema
                    .getSchemaNode()
                    .tryNestedField(ValidatorTypeCodeValues.MIN_CONTAINS_WRAPPER)
                    .isSome()) {
                    this.analysis.add(("minContains", parentSchema.getSchemaNode()))
                }
                let maxContains = parentSchema
                    .getSchemaNode()
                    .tryCastNumericAsIntField(ValidatorTypeCodeValues.MAX_CONTAINS_WRAPPER)
                if (let Some(maxContains) <- maxContains) {
                    if (maxContains < 0 ||
                        !parentSchema
                        .getSchemaNode()
                        .tryNestedField(ValidatorTypeCodeValues.MAX_CONTAINS_WRAPPER)
                        .isNumericIntValue()) {
                        this.analysis.add(("maxContains", parentSchema.getSchemaNode()))
                    } else {
                        this.maxContains = maxContains
                    }
                } else if (parentSchema
                    .getSchemaNode()
                    .tryNestedField(ValidatorTypeCodeValues.MAX_CONTAINS_WRAPPER)
                    .isSome()) {
                    this.analysis.add(("maxContains", parentSchema.getSchemaNode()))
                }
                if (this.minContains > this.maxContains) {
                    this.analysis.add(("minContainsVsMaxContains", parentSchema.getSchemaNode()))
                }
            }
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)
        if (analysis.isEmpty()) {
            return
        }
        for (i in 0..analysis.size) {
            let (msg, _) = analysis[i]
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceLocation(instanceLocation)
                        .setInstanceNode(node)
                        .setFailFast(executionContext.isFailFast())
                        .setMessageKey(msg)
                        .setType(msg)
                        .setArguments([parentSchema?.getSchemaNode().toJsonString() ?? String.empty])
                        .build())
        }
    }
}
