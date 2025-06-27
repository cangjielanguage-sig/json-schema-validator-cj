package jsonschemavalidator

import stdx.encoding.json.JsonValue

public class FormatValidator <: BaseFormatJsonValidator & JsonValidator {
    public static let newInstance: ValidatorFactory = {
        typeCode => {
            schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => throw UnsupportedException(
                "Use FormatKeyword instead")
        }
    }

    private let format: ?Format

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: JsonSchema,
        validationContext: ValidationContext,
        format: ?Format,
        errorMessageType: ErrorMessageType,
        keyword: Keyword
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext);
        this.format = format
    }
}
