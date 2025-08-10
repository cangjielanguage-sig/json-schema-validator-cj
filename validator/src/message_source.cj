package jsonschemavalidator

public interface MessageSource {
    func getMessage(key: ?String, defaultMessage: ?() -> String, args: ?Array<ToString>): String

    func getMessage(key: ?String, defaultMessage: String, args: ?Array<ToString>): String {
        return getMessage(key, {=> defaultMessage}, args)
    }

    func getMessage(key: ?String, args: ?Array<ToString>): String {
        return getMessage(key, Option.None, args)
    }

    func getMessage(pattern: String, args: ?Array<ToString>): String {
        String.empty
    }
}
