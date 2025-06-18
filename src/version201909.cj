package json_schema_validator

import std.collection.ArrayList
import std.collection.HashMap

// cjlint-ignore -start !G.OTH.03 http://domain.tld is public url, hard-coded in the program

/**
 * Draft 2019-09 dialect.
 */
public class Version201909 <: JsonSchemaVersion {
    
    static private const IRI: String = SchemaId.V201909
    static private const ID: String = "$id"
    static private let VOCABULARY: HashMap<String, Bool> = HashMap<String, Bool>()

    static private let INSTANCE: JsonMetaSchema

    static init() {
        VOCABULARY.add("https://json-schema.org/draft/2019-09/vocab/core", true)
        VOCABULARY.add("https://json-schema.org/draft/2019-09/vocab/applicator", true)
        VOCABULARY.add("https://json-schema.org/draft/2019-09/vocab/validation", true)
        VOCABULARY.add("https://json-schema.org/draft/2019-09/vocab/meta-data", true)
        VOCABULARY.add("https://json-schema.org/draft/2019-09/vocab/format", false)
        VOCABULARY.add("https://json-schema.org/draft/2019-09/vocab/content", true)

        INSTANCE = JsonMetaSchema.builder(IRI)
                    .specification(SpecVersion.V201909)
                    .idKeyword(ID)
                    .formats(Formats.DEFAULT)
                    .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V201909))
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
