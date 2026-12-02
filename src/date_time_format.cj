package jsonschemavalidator

import std.time.DateTime
import stdx.log.Logger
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
            // Instance data must not be logged verbatim (it can be large or
            // sensitive); only its length and the exception are recorded.
            let length = match (value) {
                case Some(v) => v.toRuneArray().size
                case None => 0
            }
            LOGGER.error("Invalid date-time instance (length=${length}): ${e.toString()}")
            false
        }
    }
}
