package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.base64.fromBase64String

public class ContentEncodingValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContentEncodingValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONTENT_ENCODING),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let validatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONTENT_ENCODING,
        newInstance
    )

    private let contentEncoding: String

    /**
     * Constructor.
     *
     * @param schemaLocation    the schema location
     * @param evaluationPath    the evaluation path
     * @param schemaNode        the schema node
     * @param parentSchema      the parent schema
     * @param validationContext the validation context
     */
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
        //TODO: Handle the case where the schemaNode is not a string
        contentEncoding = schemaNode.tryAsString().getOrThrow()
    }

    private func matches(value: String): Bool {
        if (contentEncoding == "base64") {
            try {
                fromBase64String(value)
                return true
            } catch (e: IllegalArgumentException) {
                return false
            }
        } else {
            return true
        }
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        // Ignore non-strings
        let nodeType = TypeFactory.getValueNodeType(node, validationContext.getConfig())
        if (nodeType != JsonType.STRING) {
            return HashSet<ValidationMessage>()
        }

        if (collectAnnotations(executionContext)) {
            putAnnotation(executionContext) {
                annotationBuilder => annotationBuilder
                    .setInstanceLocation(instanceLocation)
                    .setValue(JsonNodeAnnotationValue.StringValue(contentEncoding))
            }
        }

        if (let Some(value) <- node.tryAsString() && !matches(value)) {
            return HashSet<ValidationMessage>(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setFailFast(executionContext.isFailFast())
                    .setArguments([contentEncoding])
                    .build())
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
