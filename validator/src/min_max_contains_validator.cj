package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.ArrayList
import std.collection.map
import std.collection.collectHashSet

type Analysis = (String, JsonValue)

public open class MinMaxContainsValidator <: BaseJsonValidator {
    private var minContains: Int = 1
    private var maxContains: Int = Int.Max
    private let analysis = ArrayList<Analysis>(3)

    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MinMaxContainsValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MAX_CONTAINS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MAX_CONTAINS,
        newInstance
    )

    // cjlint-ignore -start !G.FUN.02
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        this(errorMessageType, validatorKeyword, schemaLocation, evaluationPath, schemaNode, parentSchema,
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
                let minContains = parentSchema.getSchemaNode().tryCastNumericAsIntField("minContains")
                if (let Some(minContains) <- minContains) {
                    if (minContains < 0 ||
                        !parentSchema.getSchemaNode().tryNestedField("minContains").isNumericIntValue()) {
                        this.analysis.add(("minContains", parentSchema.getSchemaNode()))
                    } else {
                        this.minContains = minContains
                    }
                } else if (parentSchema.getSchemaNode().tryNestedField("minContains").isSome()) {
                    this.analysis.add(("minContains", parentSchema.getSchemaNode()))
                }
                let maxContains = parentSchema.getSchemaNode().tryCastNumericAsIntField("maxContains")
                if (let Some(maxContains) <- maxContains) {
                    if (maxContains < 0 ||
                        !parentSchema.getSchemaNode().tryNestedField("maxContains").isNumericIntValue()) {
                        this.analysis.add(("maxContains", parentSchema.getSchemaNode()))
                    } else {
                        this.maxContains = maxContains
                    }
                } else if (parentSchema.getSchemaNode().tryNestedField("maxContains").isSome()) {
                    this.analysis.add(("maxContains", parentSchema.getSchemaNode()))
                }
                if (this.minContains > this.maxContains) {
                    this.analysis.add(("minContainsVsMaxContains", parentSchema.getSchemaNode()))
                }
            }
        }
    }
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        analysis |>
            map {
            analysis: Analysis =>
            let (msg, schemaNode) = analysis
            message()
                .setInstanceLocation(instanceLocation)
                .setInstanceNode(node)
                .setMessageKey(msg)
                .setType(msg)
                .setArguments([parentSchema?.getSchemaNode().toJsonString() ?? ""])
                .build()
        } |> collectHashSet
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
