package jsonschemavalidator

import std.collection.HashSet

/**
 * Represents an error when processing the JsonSchema.
 */
public open class JsonSchemaException <: Exception {
    private let validationMessage: Option<ValidationMessage>

    public init(validationMessage: ValidationMessage) {
        // 对齐上游 getMessage()=validationMessage.getMessage()：
        // 仓颉 Exception.message 为构造期只读，须在 init 时渲染传入（RC9，此前为空导致 EXCEPTION[]）
        super(validationMessage.getMessage())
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
