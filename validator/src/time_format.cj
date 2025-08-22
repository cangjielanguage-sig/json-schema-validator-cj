package jsonschemavalidator

import std.time.DateTime
import std.time.DateTimeFormat as dtf
import std.time.TimeParseException
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class TimeFormat <: Format {
    private static let LOGGER: Logger = getGlobalLogger()
    private static let DATE_PREFIX = "1970-12-01T"

    public override func matches(_: ExecutionContext, value: ?String): Bool {
        isValid(value)
    }

    private static func isValid(value: ?String): Bool {
        try {
            // cjlint-ignore -start !G.VAR.02
            if (let Some(time) <- value) {
                // cjlint-ignore -end !G.VAR.02
                DateTime.parse("${DATE_PREFIX}${time}")
                true
            } else {
                false
            }
        } catch (e: Exception) {
            LOGGER.error("Invalid time ${value}: ${e.toString()}")
            false
        }
    }

    public override func getName(): String {
        return "time"
    }

    public override func getMessageKey(): String {
        return "format.time"
    }
}
