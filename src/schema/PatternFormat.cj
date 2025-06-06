package jsonschemavalidator.schema

import std.regex.Regex


/**
 * Format using a regex pattern.
 */
public class PatternFormat <: Format {
    private let name: String
    private let pattern: Regex
    private let messageKey: String
    private let errorMessageDescription: String

    /**
     * Constructor.
     * <p>
     * Use {@link #of(String, String, String)} instead.
     * 
     * @param name the name
     * @param regex the regex
     * @param errorMessageDescription the error message description
     */
    public PatternFormat(name: String, regex: String, errorMessageDescription: Option<String>) {
        this.name = name;
        this.errorMessageDescription = errorMessageDescription.getOrDefault({ => regex })
        this.pattern = Regex(regex)
        this.messageKey = "format"
    }
    
    init(name: String, regex: String, errorMessageDescription: Option<String>, messageKey: String) {
        this.name = name;
        this.errorMessageDescription = errorMessageDescription.getOrDefault({ => regex })
        this.pattern = Regex(regex)
        this.messageKey = messageKey;
    }

    /**
     * Creates a pattern format.
     * 
     * @param name the name
     * @param regex the regex pattern
     * @param messageKey the message key
     * @return the pattern format
     */
    static public func of(name: String, regex: String, messageKey: Option<String>): PatternFormat {
        return PatternFormat(name, regex, Option<String>.None, messageKey.getOrDefault({ => "format" }))
    }

    public func matches(executionContext: ExecutionContext, value: String): Bool {
        return this.pattern.matches(value)
    }

    public func getName(): String {
        return this.name
    }

    public func getMessageKey(): String {
        return this.messageKey
    }

    public func getErrorMessageDescription(): String {
        return this.errorMessageDescription;
    }
}
