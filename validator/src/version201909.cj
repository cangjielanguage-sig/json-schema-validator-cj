package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import stdx.FCMPString
import stdx.StringCacheManager
/**
 * Draft 2019-09 dialect.
 */
public class Version201909 <: JsonSchemaVersion {
    private static const IRI: String = SchemaId.V201909
    private static const ID: String = "$id"
    private static let VOCABULARY: HashMap<FCMPString, Bool> = HashMap<FCMPString, Bool>()

    private static let INSTANCE: JsonMetaSchema

    static init() {
        // cjlint-ignore -start !G.OTH.03
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/core"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/applicator"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/validation"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/meta-data"), true)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/format"), false)
        VOCABULARY.add(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/content"), true)
        // cjlint-ignore -end

        INSTANCE = JsonMetaSchema
            .builder(IRI)
            .specification(SpecVersion.V201909)
            .idKeyword(ID)
            .formats(Formats.DEFAULT)
            .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V201909))
            // keywords that may validly exist, but have no validation aspect to them
            .keywords(ArrayList<Keyword>([NonValidationKeyword("definitions")]))
            .vocabularies(VOCABULARY)
            .build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}
