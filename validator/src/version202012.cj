package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import stdx.FCMPString
import stdx.StringCacheManager
/**
 * Draft 2020-12 dialect.
 */
public class Version202012 <: JsonSchemaVersion {
    private static const IRI: String = SchemaId.V202012
    private static const ID: String = "$id"
    private static let VOCABULARY: HashMap<FCMPString, Bool> = HashMap<FCMPString, Bool>()

    private static let INSTANCE: JsonMetaSchema

    static init() {
        // cjlint-ignore -start !G.OTH.03
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/core"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/applicator"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/unevaluated"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/validation"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/meta-data"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/format-annotation"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/content"), true)
        // cjlint-ignore -end

        INSTANCE = JsonMetaSchema
            .builder(IRI)
            .specification(SpecVersion.V202012)
            .idKeyword(ID)
            .formats(Formats.DEFAULT)
            .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V202012))
            // keywords that may validly exist, but have no validation aspect to them
            .keywords(ArrayList<Keyword>([NonValidationKeyword("definitions")]))
            .vocabularies(VOCABULARY)
            .build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}
