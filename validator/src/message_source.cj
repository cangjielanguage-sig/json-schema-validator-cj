package jsonschemavalidator

public open class MessageSource {
    /**
     * Creates a new message builder for constructing validation messages.
     */
    public open func newMessageBuilder(): MessageSourceValidationMessageBuilder {
        return MessageSourceValidationMessageBuilder()
    }
}

