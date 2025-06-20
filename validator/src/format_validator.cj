package jsonschemavalidator

public abstract class FormatValidator <: BaseFormatJsonValidator & JsonValidator {
    private let format: Format

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonNode,
        parentSchema: JsonSchema,
        validationContext: ValidationContext,
        format: Format,
        errorMessageType: ErrorMessageType,
        keyword: Keyword
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext)
        this.format = format
    }
}
