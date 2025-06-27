package jsonschemavalidator

import std.collection.HashMap
import std.collection.Map

public class Vocabularies {
    private static let VALUES: Map<String, Vocabulary>

    static init() {
        let mapping = HashMap<String, Vocabulary>()

        // Draft 2019-09 vocabularies
        mapping.add(Vocabulary.V201909_CORE.getIri(), Vocabulary.V201909_CORE)
        mapping.add(Vocabulary.V201909_APPLICATOR.getIri(), Vocabulary.V201909_APPLICATOR)
        mapping.add(Vocabulary.V201909_VALIDATION.getIri(), Vocabulary.V201909_VALIDATION)
        mapping.add(Vocabulary.V201909_META_DATA.getIri(), Vocabulary.V201909_META_DATA)
        mapping.add(Vocabulary.V201909_FORMAT.getIri(), Vocabulary.V201909_FORMAT)
        mapping.add(Vocabulary.V201909_CONTENT.getIri(), Vocabulary.V201909_CONTENT)

        // Draft 2020-12 vocabularies
        mapping.add(Vocabulary.V202012_CORE.getIri(), Vocabulary.V202012_CORE)
        mapping.add(Vocabulary.V202012_APPLICATOR.getIri(), Vocabulary.V202012_APPLICATOR)
        mapping.add(Vocabulary.V202012_UNEVALUATED.getIri(), Vocabulary.V202012_UNEVALUATED)
        mapping.add(Vocabulary.V202012_VALIDATION.getIri(), Vocabulary.V202012_VALIDATION)
        mapping.add(Vocabulary.V202012_META_DATA.getIri(), Vocabulary.V202012_META_DATA)
        mapping.add(Vocabulary.V202012_FORMAT_ANNOTATION.getIri(), Vocabulary.V202012_FORMAT_ANNOTATION)
        mapping.add(Vocabulary.V202012_FORMAT_ASSERTION.getIri(), Vocabulary.V202012_FORMAT_ASSERTION)
        mapping.add(Vocabulary.V202012_CONTENT.getIri(), Vocabulary.V202012_CONTENT)

        // OpenAPI 3.1 vocabularies
        mapping.add(Vocabulary.OPENAPI_3_1_BASE.getIri(), Vocabulary.OPENAPI_3_1_BASE)

        VALUES = mapping
    }

    public static func getVocabulary(uri: String): Option<Vocabulary> {
        return VALUES.get(uri)
    }

    // cjlint-ignore -start !G.ITF.04
    public static func getAllVocabularies(): Collection<Vocabulary> {
        return VALUES.values()
    }

    public static func getAllIris(): Collection<String> {
        return VALUES.keys()
    }
    // cjlint-ignore -end !G.ITF.04

    public static func hasVocabulary(uri: String): Bool {
        return VALUES.contains(uri)
    }
}
