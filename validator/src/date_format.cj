package jsonschemavalidator

import std.time.DateTime

/**
 * Format for date.
 */
public class DateFormat <: Format {
    public override func matches(_: ExecutionContext, value: ?String): Bool {
        try {
            if (let Some(date) <- value) {
                let datetime = DateTime.parse(date, "yyyy-MM-dd")
                let year = datetime.year
                0 <= year && year <= 9999
            } else {
                false
            }
        } catch (_: Exception) {
            false
        }
    }

    public override func getName(): String {
        "date"
    }

    public override func getMessageKey(): String {
        "format.date"
    }
}
