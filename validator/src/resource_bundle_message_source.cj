package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap

public class ResourceBundleMessageSource <: MessageSource {
    private let resourceBundleMap = ConcurrentHashMap<String, String>()

    // cjlint-ignore -start !G.FUN.02
    public func getMessage(key: ?String, defaultMessage: ?() -> String, args: ?Array<Any>): String {
        // cjlint-ignore -end !G.FUN.02
        if (let Some(key) <- key) {
            return resourceBundleMap[key]
        }
        return defaultMessage?() ?? String.empty
    }

    public func getMessage(key: ?String, defaultMessage: String, args: ?Array<Any>): String {
        return getMessage(key, {=> defaultMessage}, args)
    }

    public func getMessage(key: ?String, args: ?Array<Any>): String {
        return getMessage(key, Option.None, args)
    }
}
