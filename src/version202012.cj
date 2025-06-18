package json_schema_validator

import std.collection.ArrayList
import std.collection.HashMap

// cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

/**
 * Draft 2020-12 dialect.
 */
public class Version202012 <: JsonSchemaVersion {
    
    static private const IRI: String = SchemaId.V202012
    static private const ID: String = "$id"
    static private let VOCABULARY: HashMap<String, Bool> = HashMap<String, Bool>()

    static private let INSTANCE: JsonMetaSchema

    static init() {
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/core", true)
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/applicator", true)
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/unevaluated", true)
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/validation", true)
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/meta-data", true)
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/format-annotation", true)
        VOCABULARY.add("https://json-schema.org/draft/2020-12/vocab/content", true)

        INSTANCE = JsonMetaSchema.builder(IRI)
                    .specification(SpecVersion.V202012)
                    .idKeyword(ID)
                    .formats(Formats.DEFAULT)
                    .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V202012))
                    // keywords that may validly exist, but have no validation aspect to them
                    .keywords(ArrayList<Keyword>([
                        
                        /*  !!! STUB
                         *  TODO: Implement Keywords
                         */
                            
                    ]))
                    .vocabularies(VOCABULARY)
                    .build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}

// cjlint-ignore -end
