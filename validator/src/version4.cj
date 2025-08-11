package jsonschemavalidator

import std.collection.ArrayList

/**
 * Draft 4 dialect.
 */
public class Version4 <: JsonSchemaVersion {
    private static const IRI: String = SchemaId.V4
    private static const ID: String = "id"

    private static let INSTANCE: JsonMetaSchema

    static init() {
        INSTANCE = JsonMetaSchema
            .builder(IRI)
            .specification(SpecVersion.V4)
            .idKeyword(ID)
            .formats(Formats.DEFAULT)
            .keywords(ValidatorTypeCode.getKeywords(SpecVersion.V4))
            // keywords that may validly exist, but have no validation aspect to them
            .keywords(
                ArrayList<Keyword>(
                    [
                        NonValidationKeyword("$schema"),
                        NonValidationKeyword("id"),
                        AnnotationKeyword("title"),
                        AnnotationKeyword("description"),
                        AnnotationKeyword("default"),
                        NonValidationKeyword("definitions"),
                        NonValidationKeyword("additionalItems"),
                        AnnotationKeyword("exampleSetFlag"),
                        NonValidationKeyword("exclusiveMinimum"), // exclusiveMinimum boolean handled by minimum validator
                        NonValidationKeyword("exclusiveMaximum") // exclusiveMaximum boolean handled by maximum validator    
                    ]
                )
            )
            .build()
    }

    public func getInstance(): JsonMetaSchema {
        return INSTANCE
    }
}
