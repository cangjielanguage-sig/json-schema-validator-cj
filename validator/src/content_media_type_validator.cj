package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import std.collection.Set
import std.collection.HashSet
import stdx.encoding.base64.fromBase64String
import std.regex.Regex

public class ContentMediaTypeValidator <: BaseJsonValidator {
    private static let PATTERN_STRING = "(application|audio|font|example|image|message|model|multipart|text|video|x-(?:[0-9A-Za-z!#$%&'*+.^_`|~-]+))/([0-9A-Za-z!#$%&'*+.^_`|~-]+)((?:[ \t]*;[ \t]*[0-9A-Za-z!#$%&'*+.^_`|~-]+=(?:[0-9A-Za-z!#$%&'*+.^_`|~-]+|\"(?:[^\"\\\\]|\\.)*\"))*)"
    private static let PATTERN = Regex(PATTERN_STRING)

    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => ContentMediaTypeValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONTENT_MEDIA_TYPE),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.CONTENT_MEDIA_TYPE,
        newInstance
    )

    private let contentMediaType: String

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
        contentMediaType = schemaNode.tryAsString().getOrThrow()
    }

    private func matches(value: String): Bool {
        if (contentMediaType == "application/json") {
            // Validate content
            let encoding = if (let Some(parentSchemaNode) <- parentSchema?.getSchemaNode()) {
                parentSchemaNode.tryStringField("contentEncoding")
            } else {
                Option<String>.None
            }

            var data: ?String = value
            if (encoding == "base64") {
                if (let Some(decoded) <- fromBase64String(value)) {
                    data = String.fromUtf8(decoded)
                }
            }

            // Validate the json
            try {
                if (let Some(d) <- data) {
                    JsonValue.fromStr(d)
                }
            } catch (e: Exception) {
                return false
            }
            return true
        } else if (!PATTERN.matches(contentMediaType)) {
            return false
        }
        return true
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
                    .setValue(JsonNodeAnnotationValue.StringValue(contentMediaType))
            }
        }

        if (let Some(value) <- node.tryAsString() && !matches(value)) {
            return HashSet<ValidationMessage>(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setFailFast(executionContext.isFailFast())
                    .setArguments([contentMediaType])
                    .build())
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
