package jsonschemavalidator

import std.regex.Regex
import std.regex.RegexFlag

/**
 * Format for duration.
 */
public class DurationFormat <: Format {

    // Strict pattern for ISO 8601 duration format
    private static const STRICT_PATTERN = "^(?:P\\d+W)|(?:P(?:\\d+Y)?(?:\\d+M)?(?:\\d+D)?(?:T(?:\\d+H)?(?:\\d+M)?(?:\\d+S)?)?)$"

    // Lax pattern allowing more flexible duration format
    private static const LAX_PATTERN = "^(?:[-+]?)P(?:[-+]?[0-9]+Y)?(?:[-+]?[0-9]+M)?(?:[-+]?[0-9]+W)?(?:[-+]?[0-9]+D)?(?:T(?:[-+]?[0-9]+H)?(?:[-+]?[0-9]+M)?(?:[-+]?[0-9]+(?:[.,][0-9]{0,9})?S)?)?$"

    private static let STRICT_REGEX: Regex = Regex(STRICT_PATTERN, RegexFlag.IgnoreCase)
    private static let LAX_REGEX: Regex = Regex(LAX_PATTERN, RegexFlag.IgnoreCase)

    public override func matches(
        _: ExecutionContext,
        validationContext: ValidationContext,
        value: ?String
    ): Bool {
        if (let Some(duration) <- value) {
            if (duration.endsWith("P") || duration.endsWith("T")) {
                return false
            }

            if (isStrictValidation(validationContext)) {
                STRICT_REGEX
            } else {
                LAX_REGEX
            }.matches(duration)
        } else {
            true
        }
    }

    protected func isStrictValidation(validationContext: ValidationContext): Bool {
        validationContext.getConfig().isStrict("duration")
    }

    public override func getName(): String {
        "duration"
    }

    public override func getMessageKey(): String {
        "format.duration"
    }
}
