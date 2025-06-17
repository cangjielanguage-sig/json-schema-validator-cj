package json_schema_validator

public interface VocabularyFactory {
    /**
     * Gets the vocabulary given the vocabulary iri.
     * 
     * @param iri the vocabulary iri
     * @return the vocabulary
     */
    func getVocabulary(iri: String): Vocabulary
}