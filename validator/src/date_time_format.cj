package jsonschemavalidator

import std.time.DateTime
import stdx.log.Logger
import stdx.log.LogLevel
import stdx.log.getGlobalLogger

/**
 * Format for date-time.
 */
public class DateTimeFormat <: Format {
    private static let LOGGER: Logger = getGlobalLogger()

    public override func getName(): String {
        "date-time"
    }

    public override func getMessageKey(): String {
        "format.date-time"
    }

    public override func matches(_: ExecutionContext, value: ?String): Bool {
        isValid(value)
    }

    private static func isValid(value: ?String): Bool {
        try {
            if (let Some(dateTime) <- value) {
                DateTime.parse(dateTime)
                true
            } else {
                false
            }
        } catch (e: Exception) {
            LOGGER.log(LogLevel.ERROR, "Invalid date-time: ${e.toString()}")
            false
        }
    }
}
