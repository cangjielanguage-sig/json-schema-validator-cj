package jsonschemavalidator

import std.regex.Regex
import std.regex.RegexOption

/**
 * Format for duration.
 */
public class DurationFormat <: Format {
    private static let DURATION: String = "duration"

    // Strict pattern for ISO 8601 duration format
    private static let STRICT_PATTERN: String = "^(?:P\\d+W)|(?:P(?:\\d+Y)?(?:\\d+M)?(?:\\d+D)?(?:T(?:\\d+H)?(?:\\d+M)?(?:\\d+S)?)?)$"

    // Lax pattern allowing more flexible duration format
    private static let LAX_PATTERN: String = "^(?:[-+]?)P(?:[-+]?[0-9]+Y)?(?:[-+]?[0-9]+M)?(?:[-+]?[0-9]+W)?(?:[-+]?[0-9]+D)?(?:T(?:[-+]?[0-9]+H)?(?:[-+]?[0-9]+M)?(?:[-+]?[0-9]+(?:[.,][0-9]{0,9})?S)?)?$"

    private static let STRICT_REGEX: Regex = Regex(STRICT_PATTERN, RegexOption().ignoreCase())
    private static let LAX_REGEX: Regex = Regex(LAX_PATTERN, RegexOption().ignoreCase())

    public override func matches(
        _: ExecutionContext,
        validationContext: ValidationContext,
        value: ?String
    ): Bool {
        if (let Some(duration) <- value) {
            if (duration.endsWith("P") || duration.endsWith("T")) {
                false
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
        if (let Some(config) <- validationContext.getConfig()) {
            config.isStrict("duration")
        } else {
            true
        }
    }

    public override func getName(): String {
        "duration"
    }

    public override func getMessageKey(): String {
        "format.duration"
    }
}
