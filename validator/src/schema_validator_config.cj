package jsonschemavalidator

import std.collection.HashMap

/**
 * Stub
 */
public class SchemaValidatorsConfig {
    private let errorMessageKeyword: String = "message"

    private let messageSource: ?MessageSource

    private let strictness: HashMap<String, Bool> = HashMap<String, Bool>()
    private let pathType: PathType = PathType.JSON_POINTER

    public init() {
        //TODO
        messageSource = Option.None
    }

    public init(messageSource: MessageSource) {
        this.messageSource = Option.Some(messageSource)
    }
    public func isJavaSemantics(): Bool {
        false
    }

    public func isLosslessNarrowing(): Bool {
        false
    }

    public func getErrorMessageKeyword(): String {
        errorMessageKeyword
    }

    public func getMessageSource(): MessageSource {
        if (let Some(messageSource) <- messageSource) {
            messageSource
        } else {
            DefaultMessageSource.getInstance()
        }
    }

    public func isStrict(keyword: String): Bool {
        isStrict(keyword, true)
    }

    public func isStrict(keyword: String, defaultValue: Bool): Bool {
        strictness.get(keyword).getOrDefault {defaultValue}
    }

    public func isFormatAssertionsEnabled(): Bool {
        true
    }

    public func getPathType(): PathType {
        pathType
    }

    public static func builder(): SchemaValidatorsConfigBuilder {
        SchemaValidatorsConfigBuilder()
    }
}

/*
 * Stub
 */
public class SchemaValidatorsConfigBuilder {
    func build(): SchemaValidatorsConfig {
        SchemaValidatorsConfig()
    }
}
