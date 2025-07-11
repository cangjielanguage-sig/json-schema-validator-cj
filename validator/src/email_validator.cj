package jsonschemavalidator

import std.regex.MatchData
import std.regex.Regex

/**
 * TODO: Implement STUB
 */
public open class EmailValidator {
    public init(allowLocal: Bool, allowTld: Bool) {
    }

    public func isValid(email: Option<String>): Bool {
        return true
    }

    public open func isValidDomain(domain: String): Bool {
        return true
    }
}
