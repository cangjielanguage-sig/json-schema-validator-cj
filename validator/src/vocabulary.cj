package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet

// cjlint-ignore -start !G.OTH.03
public class Vocabulary <: Hashable & Equatable<Vocabulary> {
    
    public static let V201909_CORE: Vocabulary = Vocabulary("https://json-schema.org/draft/2019-09/vocab/core", [
        NonValidationKeyword("$id"),
        NonValidationKeyword("$schema"),
        NonValidationKeyword("$anchor"),
        ValidatorTypeCode.REF, 
        ValidatorTypeCode.RECURSIVE_REF,
        NonValidationKeyword("$recursiveAnchor"),
        NonValidationKeyword("$vocabulary"),
        NonValidationKeyword("$comment"),
        NonValidationKeyword("$defs")
    ])

    public static let V201909_APPLICATOR: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/applicator", [
        NonValidationKeyword("additionalItems"),
        ValidatorTypeCode.UNEVALUATED_ITEMS,
        ValidatorTypeCode.ITEMS,
        ValidatorTypeCode.CONTAINS,
        ValidatorTypeCode.ADDITIONAL_PROPERTIES,
        ValidatorTypeCode.UNEVALUATED_PROPERTIES,
        ValidatorTypeCode.PROPERTIES,
        ValidatorTypeCode.PATTERN_PROPERTIES,
        ValidatorTypeCode.DEPENDENT_SCHEMAS,
        ValidatorTypeCode.PROPERTYNAMES,
        ValidatorTypeCode.IF_THEN_ELSE,
        NonValidationKeyword("then"),
        NonValidationKeyword("else"),
        ValidatorTypeCode.ALL_OF,
        ValidatorTypeCode.ANY_OF,
        ValidatorTypeCode.ONE_OF,
        ValidatorTypeCode.NOT
    ])

    public static let V201909_VALIDATION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/validation", [
        ValidatorTypeCode.MULTIPLE_OF,
        ValidatorTypeCode.MAXIMUM,
        ValidatorTypeCode.EXCLUSIVE_MAXIMUM,
        ValidatorTypeCode.MINIMUM,
        ValidatorTypeCode.EXCLUSIVE_MINIMUM,
        ValidatorTypeCode.MAX_LENGTH,
        ValidatorTypeCode.MIN_LENGTH,
        ValidatorTypeCode.PATTERN,
        ValidatorTypeCode.MAX_ITEMS,
        ValidatorTypeCode.MIN_ITEMS,
        ValidatorTypeCode.UNIQUE_ITEMS,
        ValidatorTypeCode.MAX_CONTAINS,
        ValidatorTypeCode.MIN_CONTAINS,
        ValidatorTypeCode.MAX_PROPERTIES,
        ValidatorTypeCode.MIN_PROPERTIES,
        ValidatorTypeCode.REQUIRED,
        ValidatorTypeCode.DEPENDENT_REQUIRED,
        ValidatorTypeCode.CONST,
        ValidatorTypeCode.ENUM,
        ValidatorTypeCode.TYPE
    ])

    public static let V201909_META_DATA: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/meta-data", [
        AnnotationKeyword("title"),
        AnnotationKeyword("description"),
        AnnotationKeyword("default"),
        AnnotationKeyword("deprecated"),
        ValidatorTypeCode.READ_ONLY,
        ValidatorTypeCode.WRITE_ONLY,
        AnnotationKeyword("examples")
    ])

    public static let V201909_FORMAT: Vocabulary = Vocabulary("https://json-schema.org/draft/2019-09/vocab/format", [
        ValidatorTypeCode.FORMAT
    ])

    public static let V201909_CONTENT: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/content", [
        AnnotationKeyword("contentMediaType"),
        AnnotationKeyword("contentEncoding"),
        AnnotationKeyword("contentSchema")
    ])

    public static let V202012_CORE: Vocabulary = Vocabulary("https://json-schema.org/draft/2020-12/vocab/core", [
        NonValidationKeyword("$id"),
        NonValidationKeyword("$schema"),
        ValidatorTypeCode.REF,
        NonValidationKeyword("$anchor"),
        ValidatorTypeCode.DYNAMIC_REF,
        NonValidationKeyword("$dynamicAnchor"),
        NonValidationKeyword("$vocabulary"),
        NonValidationKeyword("$comment"),
        NonValidationKeyword("$defs")
    ])

    public static let V202012_APPLICATOR: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/applicator", [
        ValidatorTypeCode.PREFIX_ITEMS,
        ValidatorTypeCode.ITEMS_202012,
        ValidatorTypeCode.CONTAINS,
        ValidatorTypeCode.ADDITIONAL_PROPERTIES,
        ValidatorTypeCode.PROPERTIES,
        ValidatorTypeCode.PATTERN_PROPERTIES,
        ValidatorTypeCode.DEPENDENT_SCHEMAS,
        ValidatorTypeCode.PROPERTYNAMES,
        ValidatorTypeCode.IF_THEN_ELSE,
        NonValidationKeyword("then"),
        NonValidationKeyword("else"),
        ValidatorTypeCode.ALL_OF,
        ValidatorTypeCode.ANY_OF,
        ValidatorTypeCode.ONE_OF,
        ValidatorTypeCode.NOT
    ])

    public static let V202012_UNEVALUATED: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/unevaluated", [
        ValidatorTypeCode.UNEVALUATED_ITEMS,
        ValidatorTypeCode.UNEVALUATED_PROPERTIES
    ])

    public static let V202012_VALIDATION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/validation", [
        ValidatorTypeCode.TYPE,
        ValidatorTypeCode.CONST,
        ValidatorTypeCode.ENUM,
        ValidatorTypeCode.MULTIPLE_OF,
        ValidatorTypeCode.MAXIMUM,
        ValidatorTypeCode.EXCLUSIVE_MAXIMUM,
        ValidatorTypeCode.MINIMUM,
        ValidatorTypeCode.EXCLUSIVE_MINIMUM,
        ValidatorTypeCode.MAX_LENGTH,
        ValidatorTypeCode.MIN_LENGTH,
        ValidatorTypeCode.PATTERN,
        ValidatorTypeCode.MAX_ITEMS,
        ValidatorTypeCode.MIN_ITEMS,
        ValidatorTypeCode.UNIQUE_ITEMS,
        ValidatorTypeCode.MAX_CONTAINS,
        ValidatorTypeCode.MIN_CONTAINS,
        ValidatorTypeCode.MAX_PROPERTIES,
        ValidatorTypeCode.MIN_PROPERTIES,
        ValidatorTypeCode.REQUIRED,
        ValidatorTypeCode.DEPENDENT_REQUIRED
    ])

    public static let V202012_META_DATA: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/meta-data", [
        AnnotationKeyword("title"),
        AnnotationKeyword("description"),
        AnnotationKeyword("default"),
        AnnotationKeyword("deprecated"),
        ValidatorTypeCode.READ_ONLY,
        ValidatorTypeCode.WRITE_ONLY,
        AnnotationKeyword("examples")
    ])

    public static let V202012_FORMAT_ANNOTATION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/format-annotation", [
        ValidatorTypeCode.FORMAT
    ])

    public static let V202012_FORMAT_ASSERTION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/format-assertion", [
        ValidatorTypeCode.FORMAT
    ])

    public static let V202012_CONTENT: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/content", [
        AnnotationKeyword("contentEncoding"),
        AnnotationKeyword("contentMediaType"),
        AnnotationKeyword("contentSchema")
    ])

    public static let OPENAPI_3_1_BASE: Vocabulary = Vocabulary("https://spec.openapis.org/oas/3.1/vocab/base", [
        AnnotationKeyword("example"),
        ValidatorTypeCode.DISCRIMINATOR,
        AnnotationKeyword("externalDocs"),
        AnnotationKeyword("xml")
    ])

    private let iri: String
    private let keywords: Set<Keyword>

    // cjlint-ignore -start !G.ITF.04
    public init(iri: String, keywords: Array<Keyword>) {
        this.iri = iri
        this.keywords = HashSet<Keyword>()
        for (keyword in keywords) {
            this.keywords.add(keyword)
        }
    }
    // cjlint-ignore -end !G.ITF.04

    public func getIri(): String {
        return iri
    }

    // cjlint-ignore -start !G.ITF.04
    public func getKeywords(): Set<Keyword> {
        return keywords
    }
    // cjlint-ignore -end !G.ITF.04

    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: iri.hashCode())

        var keywordsHash: Int64 = 0
        for (keyword in keywords) {
            keywordsHash = keywordsHash ^ keyword.hashCode()
        }
        hasher.write(keywordsHash)
        return hasher.finish()
    }

    public operator func ==(other: Vocabulary): Bool {
        if (iri != other.iri) {
            return false
        }
        if (keywords.size != other.keywords.size) {
            return false
        }
        // Check if all keywords in this are in other
        for (keyword in keywords) {
            if (!other.keywords.contains(keyword)) {
                return false
            }
        }
        return true
    }

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("Vocabulary [iri=")
        sb.append(iri)
        sb.append(", keywords=[")
        var first = true
        for (keyword in keywords) {
            if (!first) {
                sb.append(", ")
            }
            sb.append(keyword.toString())
            first = false
        }
        sb.append("]]")
        return sb.toString()
    }
}
// cjlint-ignore -end !G.OTH.03
