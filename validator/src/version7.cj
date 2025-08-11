package jsonschemavalidator

import std.collection.ArrayList

/**
 * Draft 7 dialect.
 */
public class Version7 <: JsonSchemaVersion {
    private static const IRI: String = SchemaId.V7
    private static const ID: String = "$id"

    private static let INSTANCE: JsonMetaSchema

    static init() {
        INSTANCE = JsonMetaSchema
            .builder(IRI)
            .specification(SpecVersion.V7)
            .idKeyword(ID)
            .formats(Formats.DEFAULT)
            .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V7))
            // keywords that may validly exist, but have no validation aspect to them
            .keywords(
                ArrayList<Keyword>(
                    [
                        NonValidationKeyword("$schema"),
                        NonValidationKeyword("$id"),
                        AnnotationKeyword("title"),
                        AnnotationKeyword("description"),
                        AnnotationKeyword("default"),
                        NonValidationKeyword("definitions"),
                        NonValidationKeyword("$comment"),
                        AnnotationKeyword("examples"),
                        NonValidationKeyword("then"),
                        NonValidationKeyword("else"),
                        NonValidationKeyword("additionalItems")
                    ]
                )
            )
            .build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}
