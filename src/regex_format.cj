package jsonschemavalidator

import std.regex.Regex

/**
 * Format for regex.
 */
public class RegexFormat <: Format {
    public func matches(_: ExecutionContext, _: ValidationContext, value: ?String): Bool {
        // cjlint-ignore -start !G.VAR.02
        if (let Some(v) <- value) {
            // cjlint-ignore -end !G.VAR.02
            try {
                Regex(v)
                return true
            } catch (_: Exception) {
                return false
            }
        }
        return false
    }

    public func getName(): String {
        return "regex"
    }

    public func getMessageKey(): String {
        return "format.regex"
    }
}
