package jsonschemavalidator

import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdx.FCMPString

public class DisallowUnknownKeywordFactory <: KeywordFactory {
    private static let LOGGER: Logger = getGlobalLogger()

    /**
     * @throws InvalidSchemaException when an unknown keyword is encountered
     */
    public func getKeyword(value: FCMPString, _: ValidationContext): Keyword {
        LOGGER.error("Keyword '${value.value}' is unknown and must be configured on the meta-schema or vocabulary")
        throw InvalidSchemaException(
            ValidationMessageBuilder()
                .setMessage("Keyword '${value.value}' is unknown and must be configured on the meta-schema or vocabulary")
                .setArguments(value.value)
                .build())
    }
}
