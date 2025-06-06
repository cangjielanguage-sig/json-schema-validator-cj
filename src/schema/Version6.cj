package jsonschemavalidator.schema

import std.collection.ArrayList

/**
 * Draft 6 dialect.
 */
public class Version6 <: JsonSchemaVersion {
    
    static private const IRI: String = SchemaId.V6

    // Draft 6 uses "$id"
    static private const ID: String = "$id"


    static private let INSTANCE: JsonMetaSchema

    static init() {
        INSTANCE = JsonMetaSchema.builder(IRI)
                    .specification(SpecVersion.V6)
                    .idKeyword(ID)
                    .formats(Formats.DEFAULT)
                    .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V6))
                    // keywords that may validly exist, but have no validation aspect to them
                    .keywords(ArrayList<Keyword>([
                        
                        /*  !!! STUB
                         *  TODO: Implement keywords
                         */
                            
                    ])).build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}