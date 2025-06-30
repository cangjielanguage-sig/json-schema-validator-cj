package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap
import std.collection.forEach

public class ResourceBundleMessageSource <: MessageSource {
    private let resourceBundleMap = ConcurrentHashMap<String, String>(
        [(ValidatorTypeCode.EXCLUSIVE_MAXIMUM.getValue(), "{0}: must have an exclusive maximum value of {1}")])

    // cjlint-ignore -start !G.FUN.02
    public func getMessage(key: ?String, defaultMessage: ?() -> String, args: ?Array<ToString>): String {
        // cjlint-ignore -end !G.FUN.02

        if (let Some(key) <- key) {
            var message = resourceBundleMap[key]
            var idx = 0
            for (arg in args ?? Array<ToString>()) {
                message = message.replace("{${idx}}", arg.toString())
                idx++
            }
            return message
        }
        return defaultMessage?() ?? String.empty
    }
}
