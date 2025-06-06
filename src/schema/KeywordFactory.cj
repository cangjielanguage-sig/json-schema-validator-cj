package jsonschemavalidator.schema


public interface KeywordFactory {
    /**
     * Gets the keyword given the keyword value.
     * 
     * @param value the keyword value
     * @param validationContext the validationContext
     * @return the keyword
     */
    func getKeyword(value: String, validationContext: ValidationContext): Keyword
}