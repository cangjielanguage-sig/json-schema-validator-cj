package jsonschemavalidator

import std.collection.Map
import std.core.UnsupportedException
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.FCMPString
import stdx.StringCacheManager

public class FormatKeyword <: Keyword {
    private let value: String

    private let errorMessageType: ErrorMessageType

    private let formats: Map<FCMPString, Format>

    public init(formats: Map<FCMPString, Format>) {
        this(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.FORMAT), formats)
    }

    public init(errorMessageType: ErrorMessageType, formats: Map<FCMPString, Format>) {
        this(errorMessageType.getErrorCodeValue(), errorMessageType, formats)
    }

    public init(value: String, errorMessageType: ErrorMessageType, formats: Map<FCMPString, Format>) {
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
            case JsonKind.JsString => formats.get(StringCacheManager.intern(schemaNode.asString().getValue()))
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
