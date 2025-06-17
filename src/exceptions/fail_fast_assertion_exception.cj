package json_schema_validator.exceptions

import std.collection.HashSet

/**
 * Thrown when an assertion happens and the evaluation can fail fast.
 * <p>
 * This doesn't extend off JsonSchemaException as it is used for flow control
 * and is intended to be caught in a specific place.
 * <p>
 * This will be caught in the JsonSchema validate method to be passed to the
 * output formatter.
 */
public class FailFastAssertionException <: Exception {
    private let validationMessage: ValidationMessage

    /**
     * Constructor.
     *
     * @param validationMessage the validation message
     */
    public init(validationMessage: ValidationMessage) {
        this.validationMessage = validationMessage
    }

    /**
     * Gets the validation message.
     *
     * @return the validation message
     */
    public func getValidationMessage(): ValidationMessage {
        return this.validationMessage
    }

    /**
     * Gets the validation message.
     *
     * @return the validation message
     */
    public func getValidationMessages(): HashSet<ValidationMessage> {
        return HashSet<ValidationMessage>(this.validationMessage)
    }
}
