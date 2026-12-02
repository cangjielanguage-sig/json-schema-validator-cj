package jsonschemavalidator

import std.collection.ArrayList

/**
 * Formats.
 */
public class Formats {
    static func pattern(name: String, regex: String, messageKey: Option<String>): PatternFormat {
        return PatternFormat.of(name, regex, messageKey)
    }

    static func pattern(name: String, regex: String): PatternFormat {
        return pattern(name, regex, Option<String>.None)
    }

    public static let DEFAULT: ArrayList<Format> = ArrayList<Format>()

    static init() {
        DEFAULT.add(
            pattern("hostname",
                "^([a-zA-Z0-9]|[a-zA-Z0-9][a-zA-Z0-9\\-]{0,61}[a-zA-Z0-9])(\\.([a-zA-Z0-9]|[a-zA-Z0-9][a-zA-Z0-9\\-]{0,61}[a-zA-Z0-9]))*$",
                "format.hostname"))
        DEFAULT.add(
            pattern("ipv4",
                "^(([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\\.){3}([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])$",
                "format.ipv4"))
        DEFAULT.add(pattern("json-pointer", "^(/([^/#~]|[~](?=[01]))*)*$", "format.json-pointer"))
        DEFAULT.add(
            pattern("relative-json-pointer", "^(0|([1-9]\\d*))(#|(/([^/#~]|[~](?=[01]))*)*)$",
                "format.relative-json-pointer"))
        DEFAULT.add(
            pattern("uri-template",
                "^([^\\x00-\\x1F\\x7F\"'%<>\\^`\\{|\\}]|%[[:xdigit:]]{2}|\\{[+#./;?&=,!@|]?((\\w|%[[:xdigit:]]{2})(\\.?(\\w|%[[:xdigit:]]{2}))*(:[1-9]\\d{0,3}|\\*)?)(,((\\w|%[[:xdigit:]]{2})(\\.?(\\w|%[[:xdigit:]]{2}))*(:[1-9]\\d{0,3}|\\*)?))*\\})*$",
                "format.uri-template"))
        DEFAULT.add(
            pattern("uuid", "^[[:xdigit:]]{8}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{12}$",
                "format.uuid"))

        // Add format instances
        DEFAULT.add(DateFormat())
        DEFAULT.add(DateTimeFormat())
        DEFAULT.add(EmailFormat())
        DEFAULT.add(IdnEmailFormat())
        DEFAULT.add(IdnHostnameFormat())
        DEFAULT.add(IriFormat())
        DEFAULT.add(IriReferenceFormat())
        DEFAULT.add(IPv6Format())
        DEFAULT.add(RegexFormat())
        DEFAULT.add(TimeFormat())
        DEFAULT.add(UriFormat())
        DEFAULT.add(UriReferenceFormat())
        DEFAULT.add(DurationFormat())

        // The following formats do not appear in any draft
        DEFAULT.add(pattern("alpha", "^[a-zA-Z]+$"))
        DEFAULT.add(pattern("alphanumeric", "^[a-zA-Z0-9]+$"))
        DEFAULT.add(
            pattern("color",
                "(#?([0-9A-Fa-f]{3,6})\\b)|(aqua)|(black)|(blue)|(fuchsia)|(gray)|(green)|(lime)|(maroon)|(navy)|(olive)|(orange)|(purple)|(red)|(silver)|(teal)|(white)|(yellow)|(rgb\\(\\s*\\b([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\\b\\s*,\\s*\\b([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\\b\\s*,\\s*\\b([0-9]|[1-9][0-9]|1[0-9][0-9]|2[0-4][0-9]|25[0-5])\\b\\s*\\))|(rgb\\(\\s*(\\d?\\d%|100%)+\\s*,\\s*(\\d?\\d%|100%)+\\s*,\\s*(\\d?\\d%|100%)+\\s*\\))"))
        DEFAULT.add(
            pattern("ip-address",
                "^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$"))
        DEFAULT.add(pattern("phone", "^\\+(?:[0-9] ?){6,14}[0-9]$"))
        DEFAULT.add(pattern("style", "\\s*(.+?):\\s*([^;]+);?"))
        DEFAULT.add(pattern("utc-millisec", "^[0-9]+(\\.?[0-9]+)?$"))
    }
}
