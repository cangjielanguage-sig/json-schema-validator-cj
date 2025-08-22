package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.base64.fromBase64String

public class ContentEncodingValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContentEncodingValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONTENT_ENCODING),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONTENT_ENCODING,
        NEW_INSTANCE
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
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)
        contentEncoding = schemaNode.tryAsString() ?? String.empty
    }

    private func matches(value: String): Bool {
        if (contentEncoding == "base64") {
            return fromBase64String(value).isSome()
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
                    .setValue(JsonNodeAnnotationValue.ValueOfString(contentEncoding))
            }
        }

        if (let Some(value) <- node.tryAsString()) {
            if (!matches(value)) {
                return HashSet<ValidationMessage>(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments([contentEncoding])
                        .build())
            }
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
