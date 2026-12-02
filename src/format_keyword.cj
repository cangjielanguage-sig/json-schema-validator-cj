package jsonschemavalidator

import std.collection.Map
import std.core.UnsupportedException
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind

public class FormatKeyword <: Keyword {
    private let value: String

    private let errorMessageType: ErrorMessageType

    private let formats: Map<String, Format>

    public init(formats: Map<String, Format>) {
        this(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.FORMAT), formats)
    }

    public init(errorMessageType: ErrorMessageType, formats: Map<String, Format>) {
        this(errorMessageType.getErrorCodeValue(), errorMessageType, formats)
    }

    public init(value: String, errorMessageType: ErrorMessageType, formats: Map<String, Format>) {
        this.value = value
        this.errorMessageType = errorMessageType
        this.formats = formats
    }

    public func getValue(): String {
        return value
    }

    public func getFormats(): Collection<Format> {
        return formats.values()
    }

    /**
     * @throws IllegalArgumentException if parent schema is absent for format validation
     */
    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext): ?JsonValidator {
        let format = match (schemaNode.kind()) {
            case JsonKind.JsString => formats.get(schemaNode.asString().getValue())
            case _ => Option<Format>.None
        }
        return FormatValidator(
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema.getOrThrow(),
            validationContext,
            format,
            errorMessageType,
            this
        )
    }
}

public class NonValidationFormatKeyword <: Keyword {
    public static let INSTANCE: Keyword = NonValidationFormatKeyword()

    public func getValue(): String {
        return ValidatorTypeCodeValues.FORMAT
    }

    /**
     * @throws UnsupportedException always – this keyword is non-validation
     */
    public func newValidator(_: SchemaLocation, _: JsonNodePath, _: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        throw UnsupportedException("Use FormatKeyword instead")
    }
}
