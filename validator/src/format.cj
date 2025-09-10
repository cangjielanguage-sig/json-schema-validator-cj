package jsonschemavalidator

import std.collection.HashSet
import std.collection.Set
import stdx.encoding.json.JsonValue

/**
 * Used to implement the various formats for the format keyword.
 */
public interface Format {
    /**
     * Gets the format name.
     *
     * @return the format name as referred to in a json schema format node.
     */
    func getName(): String

    /**
     * Gets the message key to use for the message.
     */
    func getMessageKey(): String {
        return "format"
    }

    /**
     * Gets the error message description.
     */
    func getErrorMessageDescription(): String {
        return ""
    }

    /**
     * Determines if the value matches the format.
     */
    func matches(_: ExecutionContext, _: ?String): Bool {
        return true
    }

    /**
     * Determines if the value matches the format.
     */
    func matches(executionContext: ExecutionContext, _: ValidationContext, value: ?String): Bool {
        return matches(executionContext, value)
    }

    /**
     * Determines if the value matches the format.
     */
    func matches(executionContext: ExecutionContext, validationContext: ValidationContext, value: JsonValue): Bool {
        let nodeType = TypeFactory.getValueNodeType(value, validationContext.getConfig())
        if (nodeType != JsonType.STRING) {
            return true
        }
        return matches(executionContext, validationContext, value.tryAsString())
    }

    /**
     * Determines if the value matches the format.
     */
    func matches( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        validationContext: ValidationContext,
        node: JsonValue,
        _: JsonValue,
        _: JsonNodePath,
        _: Bool,
        _: FormatValidator
    ): Bool {
        return matches(executionContext, validationContext, node)
    }

    /**
     * Validates the format.
     */
    // 
    func validate( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        executionContext: ExecutionContext,
        validationContext: ValidationContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        assertionsEnabled: Bool,
        formatValidator: FormatValidator,
        messageBuilder: () -> MessageSourceValidationMessageBuilder
    ): HashSet<ValidationMessage> {
        if (assertionsEnabled) {
            if (!matches(
                executionContext,
                validationContext,
                node,
                rootNode,
                instanceLocation,
                assertionsEnabled,
                formatValidator
            )) {
                return HashSet<ValidationMessage>(
                    messageBuilder().setArguments(
                        getName(),
                        getErrorMessageDescription(),
                        node.tryAsString()
                    ).build())
            }
        }
        return HashSet<ValidationMessage>()
    }
}
