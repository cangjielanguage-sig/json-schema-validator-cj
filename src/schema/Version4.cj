package jsonschemavalidator.schema

import std.collection.ArrayList

/**
 * Draft 4 dialect.
 */
public class Version4 <: JsonSchemaVersion {
    
    static private const IRI: String = SchemaId.V4
    static private const ID: String = "id"


    static private let INSTANCE: JsonMetaSchema

    static init() {
        INSTANCE = JsonMetaSchema.builder(IRI)
                    .specification(SpecVersion.V4)
                    .idKeyword(ID)
                    .formats(Formats.DEFAULT)
                    .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V4))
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