package jsonschemavalidator

import std.collection.ArrayList

/**
 * Draft 6 dialect.
 */
public class Version6 <: JsonSchemaVersion {
    private static const IRI: String = SchemaId.V6

    // Draft 6 uses "$id"
    private static const ID: String = "$id"

    private static let INSTANCE: JsonMetaSchema

    static init() {
        INSTANCE = JsonMetaSchema
            .builder(IRI)
            .specification(SpecVersion.V6)
            .idKeyword(ID)
            .formats(Formats.DEFAULT)
            .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V6))
            // keywords that may validly exist, but have no validation aspect to them
            .keywords(
                ArrayList<Keyword>(
                    [
                        NonValidationKeyword("$schema"),
                        NonValidationKeyword("$id"),
                        AnnotationKeyword("title"),
                        AnnotationKeyword("description"),
                        AnnotationKeyword("default"),
                        NonValidationKeyword("additionalItems"),
                        NonValidationKeyword("definitions"),
                        AnnotationKeyword("examples")
                    ]
                )
            )
            .build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}
