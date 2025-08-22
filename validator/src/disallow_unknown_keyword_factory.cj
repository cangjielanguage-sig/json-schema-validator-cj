package jsonschemavalidator

import stdx.log.Logger
import stdx.log.getGlobalLogger

public class DisallowUnknownKeywordFactory <: KeywordFactory {
    private static let LOGGER: Logger = getGlobalLogger()

    // cjlint-ignore -start !G.ITF.04
    /**
     * @throws InvalidSchemaException when an unknown keyword is encountered
     */
    public func getKeyword(value: String, _: ValidationContext): Keyword {
        LOGGER.error("Keyword '${value}' is unknown and must be configured on the meta-schema or vocabulary")
        throw InvalidSchemaException(
            ValidationMessageBuilder()
                .setMessage("Keyword '${value}' is unknown and must be configured on the meta-schema or vocabulary")
                .setArguments(value)
                .build())
    }
    // cjlint-ignore -end !G.ITF.04
}
