package jsonschemavalidator.schema

import std.collection.Set
import std.collection.HashSet

/**
 * Format implementation for input validation.
 * This class provides a way to validate input values against a specific format.
 */
public class InputFormat <: Format {
    private let name: String
    private let messageKey: String
    private let errorMessageDescription: String
    private let validator: (String) -> Bool

    /**
     * Constructor for InputFormat.
     *
     * @param name the format name
     * @param validator the validation function that takes a string and returns a boolean
     * @param messageKey the message key for error messages
     * @param errorMessageDescription the error message description
     */
    public init(name: String, validator: (String) -> Bool, messageKey!: String = "format",
        errorMessageDescription!: String = "") {
        this.name = name
        this.validator = validator
        this.messageKey = messageKey
        this.errorMessageDescription = errorMessageDescription
    }

    public func getName(): String {
        return this.name
    }

    public func getMessageKey(): String {
        return this.messageKey
    }

    public func getErrorMessageDescription(): String {
        return this.errorMessageDescription
    }

    public func matches(executionContext: ExecutionContext, value: String): Bool {
        return this.validator(value)
    }

    public func matches(executionContext: ExecutionContext, validationContext: ValidationContext, value: JsonNode): Bool {
        // Assume JsonNode has a textValue() method
        return matches(executionContext, value.textValue())
    }

    public func matches(executionContext: ExecutionContext, validationContext: ValidationContext, node: JsonNode,
        rootNode: JsonNode, instanceLocation: JsonNodePath, assertionsEnabled: Bool, formatValidator: FormatValidator): Bool {
        return matches(executionContext, validationContext, node)
    }

    // public func validate(executionContext: ExecutionContext, validationContext: ValidationContext, node: JsonNode,
    //         rootNode: JsonNode, instanceLocation: JsonNodePath, assertionsEnabled: Bool,
    //         message: Supplier<MessageSourceValidationMessageBuilder>, formatValidator: FormatValidator): Set<ValidationMessage> {
    //     let messages = HashSet<ValidationMessage>()
    //     let value = node.textValue()
    //     if (!matches(executionContext, value)) {
    //         let builder = message.get()
    //         builder.instanceLocation(instanceLocation)
    //             .formatName(this.name)
    //             .errorMessageDescription(this.errorMessageDescription)
    //             .inputValue(value)
    //         messages.add(builder.build())
    //     }
    //     return messages
    // }
}
