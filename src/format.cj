package json_schema_validator

import std.collection.Set
import std.collection.HashSet
import json_schema_validator.exceptions.ValidationMessage


/**
 * !!! STUB 
 * TODO: Implement this
 *
 * Used to implement the various formats for the format keyword.
 * <p>
 * Simple implementations need only override {@link #matches(ExecutionContext, String)}.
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
     * <p>
     * See jsv-messages.properties.
     * <p>
     * The following are the arguments.<br>
     * {0} The instance location<br>
     * {1} The format name<br>
     * {2} The error message description<br>
     * {3} The input value
     * 
     * @return the message key
     */
    func getMessageKey(): String {
        return "format"
    }
    
    /**
     * Gets the error message description.
     * <p>
     * Deprecated. Override getMessageKey() and set the localized message in the
     * resource bundle or message source.
     *
     * @return the error message description.
     */
    func getErrorMessageDescription(): String {
        return "";
    }


    /**
     * Determines if the value matches the format.
     * <p>
     * This should be implemented for string node types.
     *
     * @param executionContext the execution context
     * @param value            to match
     * @return true if matches
     */
    func matches(executionContext: ExecutionContext, value: String): Bool {
        return true;
    }

    /**
     * Determines if the value matches the format.
     *
     * @param executionContext  the execution context
     * @param validationContext the validation context
     * @param value             to match
     * @return true if matches
     */
    func matches(executionContext: ExecutionContext, validationContext: ValidationContext, value: String): Bool {
        return matches(executionContext, value)
    }
    
    /**
     * !!! STUB 
     * TODO: Implement this
     *
     * Determines if the value matches the format.
     * 
     * @param executionContext  the execution context
     * @param validationContext the validation context
     * @param value             to match
     * @return true if matches
     */
    func matches(executionContext: ExecutionContext, validationContext: ValidationContext, value: JsonNode): Bool {
        return true
    }

    /**
     * Determines if the value matches the format.
     * <p>
     * This can be implemented for non-string node types.
     *
     * @param executionContext the execution context
     * @param validationContext the validation context
     * @param node the node
     * @param rootNode the root node
     * @param instanceLocation the instance location
     * @param assertionsEnabled if assertions are enabled
     * @param formatValidator the format validator
     * @return true if matches
     */
    func matches(executionContext: ExecutionContext, validationContext: ValidationContext, node: JsonNode,
            rootNode: JsonNode, instanceLocation: JsonNodePath, assertionsEnabled: Bool, formatValidator: FormatValidator): Bool {
        return matches(executionContext, validationContext, node)
    }

    /**
     * !!! STUB 
     * TODO: Implement this
     *
     * Validates the format.
     * <p>
     * This is the most flexible method to implement.
     *
     * @param executionContext the execution context
     * @param validationContext the validation context
     * @param node the node
     * @param rootNode the root node
     * @param instanceLocation the instance locaiton
     * @param assertionsEnabled if assertions are enabled
     * @param message the message builder
     * @param formatValidator the format validator
     * @return the messages
     */
    func validate(executionContext: ExecutionContext, validationContext: ValidationContext, node: JsonNode,
            rootNode: JsonNode, instanceLocation: JsonNodePath, assertionsEnabled: Bool,
            
            message: Supplier<MessageSourceValidationMessageBuilder>, formatValidator: FormatValidator): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
}