package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap
import std.collection.forEach

public class ResourceBundleMessageSource <: MessageSource {
    private let resourceBundleMap = ConcurrentHashMap<String, String>(
        [
            (ValidatorTypeCode.EXCLUSIVE_MAXIMUM.getValue(), "{0}: must have an exclusive maximum value of {1}"),
            (ValidatorTypeCode.EXCLUSIVE_MINIMUM.getValue(), "{0}: must have an exclusive minimum value of {1}"),
            (ValidatorTypeCode.MAXIMUM.getValue(), "{0}: must have a maximum value of {1}"),
            (ValidatorTypeCode.MINIMUM.getValue(), "{0}: must have a minimum value of {1}"),
            (ValidatorTypeCode.MIN_ITEMS.getValue(), "{0}: must have at least {1} items but found {2}"),
            (ValidatorTypeCode.MIN_CONTAINS.getValue(), "{0}: must be a non-negative integer in {1}"),
            (ValidatorTypeCode.MAX_CONTAINS.getValue(), "{0}: must be a non-negative integer in {1}"),
            ("minContainsVsMaxContains", "{0}: minContains must less than or equal to maxContains in {1}"),
            (ValidatorTypeCode.MAX_PROPERTIES.getValue(), "{0}: must have at most {1} properties"),
            (ValidatorTypeCode.MIN_PROPERTIES.getValue(), "{0}: must have at least {1} properties")
        ]
    )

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
