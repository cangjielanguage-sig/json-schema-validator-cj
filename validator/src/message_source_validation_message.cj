package jsonschemavalidator

import std.collection.ArrayList
import stdx.encoding.json.JsonValue
import std.collection.Map
import std.collection.HashMap
import std.collection.forEach

public class MessageSourceValidationMessage {
    public static func builder(
        messageSource: MessageSource,
        errorMessage: ?Map<String, String>,
        observer: (ValidationMessage, Bool) -> Unit
    ): MessageSourceValidationMessageBuilder {
        return MessageSourceValidationMessageBuilder(
            messageSource,
            errorMessage,
            observer
        )
    }
}

public class MessageSourceValidationMessageBuilder <: MessageSourceValidationMessageBuilderSupport<MessageSourceValidationMessageBuilder> {
    public init(
        messageSource: MessageSource,
        errorMessage: ?Map<String, String>,
        observer: ?(ValidationMessage, Bool) -> Unit
    ) {
        super(messageSource, errorMessage, observer)
    }

    public func self(): MessageSourceValidationMessageBuilder {
        this
    }
}

/**
 * Builder for creating validation messages with various properties.
 */
public abstract class MessageSourceValidationMessageBuilderSupport<T> <: ValidationMessageBuilderSupport<T> {
    private let messageSource: MessageSource
    private let errorMessage: ?Map<String, String>
    private let observer: ?(ValidationMessage, Bool) -> Unit
    private var failFast: Bool = false

    public init(
        messageSource: MessageSource,
        errorMessage: ?Map<String, String>,
        observer: ?(ValidationMessage, Bool) -> Unit
    ) {
        this.messageSource = messageSource
        this.errorMessage = errorMessage
        this.observer = observer
    }

    public func setFailFast(failFast: Bool): T {
        this.failFast = failFast
        self()
    }

    public override func build(): ValidationMessage {
        // cjlint-ignore -start !G.VAR.02
        var messagePattern = Option<String>.None
        // cjlint-ignore -end !G.VAR.02
        if (let Some(em) <- this.errorMessage && !em.isEmpty()) {
            messagePattern = em[String.empty]
            if (let Some(p) <- this.property && em.contains(p)) {
                messagePattern = em[p]
            }
            if (let Some(mp) <- messagePattern && !mp.isEmpty()) {
                this.message = mp
            }
            if (this.message.isNone() && this.messageSupplier.isNone() && this.messageFormatter.isNone()) {
                this.messageFormatter = {_ => messageSource.getMessage(this.messageKey, getMessageArguments())}
            }
            let validationMessage = super.build()

            this.observer?(validationMessage, this.failFast)

            return validationMessage
        }
        ValidationMessage(
            mType,
            code,
            evaluationPath,
            schemaLocation,
            instanceLocation,
            property,
            arguments,
            messageKey,
            {
                => if (let Some(key) <- messageKey && key.isEmpty()) {
                    if (let Some(msg) <- message) {
                        var (idx, message) = (0, msg)
                        let args = getMessageArguments()
                        for (i in 0..args.size) {
                            let arg = args[i]
                            message = message.replace("{${idx}}", arg.toString())
                            idx++
                        }
                        message
                    } else {
                        "Can not generate message"
                    }
                } else {
                    messageSource.getMessage(messageKey, getMessageArguments())
                }
            },
            instanceNode,
            schemaNode
        )
    }
}
