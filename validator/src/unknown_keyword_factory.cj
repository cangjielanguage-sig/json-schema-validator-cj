package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class UnknownKeywordFactory <: KeywordFactory {
    private static let LOGGER: Logger = getGlobalLogger()
    public static let INSTANCE: UnknownKeywordFactory = UnknownKeywordFactory()

    private let keywords = ConcurrentHashMap<String, Keyword>()

    // cjlint-ignore -start !G.ITF.04
    public func getKeyword(value: String, validationContext: ValidationContext): Keyword {
        if (keywords.get(value).isNone()) {
            LOGGER.warn(
                "Unknown keyword ${value} - you should define your own Meta Schema. If the keyword is irrelevant for validation, just use a NonValidationKeyword or if it should generate annotations AnnotationKeyword")
        }
        keywords.addIfAbsent(value, AnnotationKeyword(value))
        return keywords.get(value).getOrThrow()
    }
    // cjlint-ignore -end !G.ITF.04
}
