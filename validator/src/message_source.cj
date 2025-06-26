package jsonschemavalidator

public interface MessageSource {
    func getMessage(key: ?String, defaultMessage: ?() -> String, args: ?Array<Any>): String

    func getMessage(key: ?String, defaultMessage: String, args: ?Array<Any>): String {
        return getMessage(key, {=> defaultMessage}, args)
    }

    func getMessage(key: ?String, args: ?Array<Any>): String {
        return getMessage(key, Option.None, args)
    }
}
