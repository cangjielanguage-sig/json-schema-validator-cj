package jsonschemavalidator

import std.regex.Regex

/**
 * Format using a regex pattern.
 */
public class PatternFormat <: Format {
    private let name: String
    private let pattern: Regex
    private let messageKey: String
    private let errorMessageDescription: String

    public init(name: String, regex: String, errorMessageDescription: ?String) {
        this(name, regex, errorMessageDescription, "format")
    }

    private init(name: String, regex: String, errorMessageDescription: ?String, messageKey: String) {
        this.name = name
        this.errorMessageDescription = errorMessageDescription ?? regex
        this.messageKey = messageKey
        this.pattern = Regex(regex)
    }

    public static func of(name: String, regex: String, messageKey: ?String): PatternFormat {
        let key = messageKey ?? "format"
        return PatternFormat(name, regex, Option.None, key)
    }

    public func matches(_: ExecutionContext, value: ?String): Bool {
        if (let Some(v) <- value) {
            return this.pattern.matches(v)
        }
        return false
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
}
