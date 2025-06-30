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
    // cjlint-ignore -start !G.FUN.02
    func matches(executionContext: ExecutionContext, value: ?String): Bool {
        return true
    }
    // cjlint-ignore -end !G.FUN.02

    /**
     * Determines if the value matches the format.
     */
    // cjlint-ignore -start !G.FUN.02
    func matches(executionContext: ExecutionContext, validationContext: ValidationContext, value: ?String): Bool {
        return matches(executionContext, value)
    }
    // cjlint-ignore -end !G.FUN.02

    /**
     * Determines if the value matches the format.
     */
    // cjlint-ignore -start !G.FUN.02
    func matches(executionContext: ExecutionContext, validationContext: ValidationContext, value: JsonValue): Bool {
        let nodeType = TypeFactory.getValueNodeType(value, validationContext.getConfig())
        if (nodeType != JsonType.STRING) {
            return true
        }
        return matches(executionContext, validationContext, value.tryAsString())
    }
    // cjlint-ignore -end !G.FUN.02

    /**
     * Determines if the value matches the format.
     */
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.FUN.02
    func matches(
        executionContext: ExecutionContext,
        validationContext: ValidationContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        assertionsEnabled: Bool,
        formatValidator: FormatValidator
    ): Bool {
        return matches(executionContext, validationContext, node)
    }
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.FUN.02

    /**
     * Validates the format.
     */
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.FUN.02
    func validate(
        executionContext: ExecutionContext,
        validationContext: ValidationContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        assertionsEnabled: Bool,
        messageBuilder: () -> MessageSourceValidationMessageBuilder,
        formatValidator: FormatValidator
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
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.FUN.02
}
