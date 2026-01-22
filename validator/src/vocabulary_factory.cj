package jsonschemavalidator

import stdx.FCMPString

public interface VocabularyFactory {
    /**
     * Gets the vocabulary given the vocabulary iri.
     *
     * @param iri the vocabulary iri
     * @return the vocabulary
     */
    func getVocabulary(iri: FCMPString): Vocabulary
}
