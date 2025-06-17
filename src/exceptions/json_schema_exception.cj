package json_schema_validator.exceptions

import std.collection.HashSet

/**
 * Represents an error when processing the JsonSchema.
 */
public open class JsonSchemaException <: Exception {
    private let validationMessage: Option<ValidationMessage>

    public init(validationMessage: ValidationMessage) {
        this.validationMessage = validationMessage
    }

    public init(message: String) {
        super(message)
        this.validationMessage = Option.None
    }

    public func getValidationMessage(): Option<ValidationMessage> {
        return this.validationMessage
    }

    public func getValidationMessages(): HashSet<ValidationMessage> {
        return match (this.validationMessage) {
            case Option.Some(msg) => HashSet<ValidationMessage>(msg)
            case _ => HashSet<ValidationMessage>()
        }
    }
}
