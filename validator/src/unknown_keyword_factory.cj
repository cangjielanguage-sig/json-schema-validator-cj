package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdx.FCMPString

public class UnknownKeywordFactory <: KeywordFactory {
    private static let LOGGER: Logger = getGlobalLogger()
    public static let INSTANCE: UnknownKeywordFactory = UnknownKeywordFactory()

    private let keywords = ConcurrentHashMap<FCMPString, Keyword>()

    public func getKeyword(value: FCMPString, _: ValidationContext): Keyword {
        if (keywords.get(value).isNone()) {
            LOGGER.warn(
                "Unknown keyword ${value.value} - you should define your own Meta Schema. If the keyword is irrelevant for validation, just use a NonValidationKeyword or if it should generate annotations AnnotationKeyword")
        }
        keywords.addIfAbsent(value, AnnotationKeyword(value.value))
        return keywords[value]
    }
}
