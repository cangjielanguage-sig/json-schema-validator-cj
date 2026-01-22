package jsonschemavalidator

import stdx.FCMPString

public interface KeywordFactory {
    /**
     * Gets the keyword given the keyword value.
     *
     * @param value the keyword value
     * @param validationContext the validationContext
     * @return the keyword
     */
    func getKeyword(value: FCMPString, validationContext: ValidationContext): Keyword
}
