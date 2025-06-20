package jsonschemavalidator

import std.time.DateTime
import std.time.DateTimeFormat as dtf
import std.time.TimeParseException

public class TimeFormat <: Format {
    private static let MAX_OFFSET_MIN: Int64 = 24 * 60 - 1

    private static let MIN_OFFSET_MIN: Int64 = -MAX_OFFSET_MIN

    // cjlint-ignore -start !G.FUN.02
    public override func matches(_: ExecutionContext, value: ?String): Bool {
        // cjlint-ignore -end !G.FUN.02
        if (let Some(v) <- value) {
            if (let Some(pos) <- v.indexOf('Z') && pos != v.size - 1) {
                return false
            }
            try {
                let time = DateTime.parse("1970-01-01 ${v}", "yyyy-MM-dd HH:mm:ssSSS OO")
                let offset = time.zoneOffset.toSeconds() / 60
                if (MAX_OFFSET_MIN < offset || MIN_OFFSET_MIN > offset) {
                    return false
                }
                var hour = time.hour - offset / 60
                var min = time.minute - offset % 60
                var sec = time.second

                if (min < 0) {
                    hour -= 1
                    min += 60
                }
                if (hour < 0) {
                    hour += 24
                }

                var isStandardTimeRange = (sec <= 59 && min <= 59 && hour <= 23)
                var isSpecialCaseEndOfDay = (sec == 60 && min == 59 && hour == 23)

                return isStandardTimeRange || isSpecialCaseEndOfDay
            } catch (e: TimeParseException) {
                return false
            }
        }
        return false
    }

    public override func getName(): String {
        return "time"
    }

    public override func getMessageKey(): String {
        return "format.time"
    }
}
