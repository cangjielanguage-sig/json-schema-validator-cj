package jsonschemavalidator

import std.collection.Map
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind

public abstract class FormatKeyword <: Keyword {

    private let value: String

    private let errorMessageType: ErrorMessageType

    private let formats: Map<String, Format>

    public init(value: String, errorMessageType: ErrorMessageType, formats: Map<String, Format>) {
        this.value = value
        this.errorMessageType = errorMessageType
        this.formats = formats
    }

    public func getFormats(): Collection<Format> {
        return formats.values()
    }

    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: JsonSchema, validationContext: ValidationContext): JsonValidator {
        var format = Option<Format>.None
        match (schemaNode.kind()) {
            case JsonKind.JsString =>
                format = formats[schemaNode.asString().getValue()]
            case _ =>
                format = Option<Format>.None
        }
        return FormatValidator(
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext,
            format,
            errorMessageType,
            this
        )
    }
}
