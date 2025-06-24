package jsonschemavalidator

import jsonschemavalidator.exceptions.ValidationMessage

/**
 * !!! STUB 
 * TODO: Implement this
 */
public class MessageSourceValidationMessage {}

/**
 * !!! STUB
 * TODO: Implement this
 */
public class MessageSourceValidationMessageBuilder {
    var _arguments: Array<String> = []

    public func arguments(arguments: Array<String>): MessageSourceValidationMessageBuilder {
        _arguments = arguments
        this
    }


    public func build(): ValidationMessage {
        ValidationMessage("TODO")
    }
}
