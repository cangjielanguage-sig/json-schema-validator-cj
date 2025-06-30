package jsonschemavalidator

import std.collection.ArrayList
import stdx.encoding.json.JsonValue
import std.collection.Map
import std.collection.HashMap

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

/**
 * Builder for creating validation messages with various properties.
 */
public class MessageSourceValidationMessageBuilder <: ValidationMessageBuilder {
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

    public override func build(): ValidationMessage {
        var messagePattern = Option<String>.None
        if (let Some(em) <- this.errorMessage) {
            messagePattern = em[""]
            if (let Some(p) <- this.property) {
                if (em.contains(p)) {
                    messagePattern = em[p]
                }
            }
            if (let Some(mp) <- messagePattern && !mp.isEmpty()) {
                this.message = mp
            }
            if (this.message.isNone() && this.messageSupplier.isNone() && this.messageFormatter.isNone()) {
                this.messageFormatter = {
                    _ => messageSource.getMessage(
                        this.messageKey,
                        this.arguments
                    )
                }
            }
            let validationMessage = super.build()

            this.observer?(validationMessage, this.failFast)

            return validationMessage
        }
        ValidationMessage(
            this.mType,
            this.code,
            JsonNodePath(ArrayList<String>(), PathType.JSON_PATH),
            SchemaLocation(AbsoluteIri.of("iri"), JsonNodePath(ArrayList<String>(), PathType.JSON_PATH)),
            JsonNodePath(ArrayList<String>(), PathType.JSON_PATH),
            "property",
            Array<ToString>(),
            "messageKey",
            {=> messageSource.getMessage(this.messageKey, this.arguments)},
            HashMap<String, Any>(),
            this.instanceNode,
            this.schemaNode
        )
    }
}
