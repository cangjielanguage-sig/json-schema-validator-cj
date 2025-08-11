package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet

// cjlint-ignore -start !G.OTH.03
public class Vocabulary <: Hashable & Equatable<Vocabulary> {
    public static let V201909_CORE: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/core",
        [
            NonValidationKeyword("$id"),
            NonValidationKeyword("$schema"),
            NonValidationKeyword("$anchor"),
            RefValidator.validatorKeyword,
            RecursiveRefValidator.validatorKeyword,
            NonValidationKeyword("$recursiveAnchor"),
            NonValidationKeyword("$vocabulary"),
            NonValidationKeyword("$comment"),
            NonValidationKeyword("$defs")
        ]
    )

    public static let V201909_APPLICATOR: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/applicator",
        [
            NonValidationKeyword("additionalItems"),
            UnevaluatedItemsValidator.validatorKeyword,
            ItemsValidator.validatorKeyword,
            ContainsValidator.validatorKeyword,
            AdditionalPropertiesValidator.validatorKeyword,
            UnevaluatedPropertiesValidator.validatorKeyword,
            PropertiesValidator.validatorKeyword,
            PatternPropertiesValidator.validatorKeyword,
            DependentSchemas.validatorKeyword,
            PropertyNamesValidator.validatorKeyword,
            IfValidator.validatorKeyword,
            NonValidationKeyword("then"),
            NonValidationKeyword("else"),
            AllOfValidator.validatorKeyword,
            AnyOfValidator.validatorKeyword,
            OneOfValidator.validatorKeyword,
            NotValidator.validatorKeyword
        ]
    )

    public static let V201909_VALIDATION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/validation",
        [
            MultipleOfValidator.validatorKeyword,
            MaximumValidator.validatorKeyword,
            ExclusiveMaximumValidator.validatorKeyword,
            MinimumValidator.validatorKeyword,
            ExclusiveMinimumValidator.validatorKeyword,
            MaxLengthValidator.validatorKeyword,
            MinLengthValidator.validatorKeyword,
            PatternValidator.validatorKeyword,
            MaxItemsValidator.validatorKeyword,
            MinItemsValidator.validatorKeyword,
            UniqueItemsValidator.validatorKeyword,
            MinMaxContainsValidator.validatorKeyword,
            MinContainsValidator.validatorKeywordMinContains,
            MaxPropertiesValidator.validatorKeyword,
            MinPropertiesValidator.validatorKeyword,
            RequiredValidator.validatorKeyword,
            DependentRequired.validatorKeyword,
            ConstValidator.validatorKeyword,
            EnumValidator.validatorKeyword,
            TypeValidator.validatorKeyword
        ]
    )

    public static let V201909_META_DATA: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/meta-data",
        [
            AnnotationKeyword("title"),
            AnnotationKeyword("description"),
            AnnotationKeyword("default"),
            AnnotationKeyword("deprecated"),
            ReadOnlyValidator.validatorKeyword,
            WriteOnlyValidator.validatorKeyword,
            AnnotationKeyword("examples")
        ]
    )

    public static let V201909_FORMAT: Vocabulary = Vocabulary("https://json-schema.org/draft/2019-09/vocab/format",
        [NonValidationFormatKeyword.INSTANCE])

    public static let V201909_CONTENT: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2019-09/vocab/content",
        [
            AnnotationKeyword("contentMediaType"),
            AnnotationKeyword("contentEncoding"),
            AnnotationKeyword("contentSchema")
        ]
    )

    public static let V202012_CORE: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/core",
        [
            NonValidationKeyword("$id"),
            NonValidationKeyword("$schema"),
            RefValidator.validatorKeyword,
            NonValidationKeyword("$anchor"),
            DynamicRefValidator.validatorKeyword,
            NonValidationKeyword("$dynamicAnchor"),
            NonValidationKeyword("$vocabulary"),
            NonValidationKeyword("$comment"),
            NonValidationKeyword("$defs")
        ]
    )

    public static let V202012_APPLICATOR: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/applicator",
        [
            PrefixItemsValidator.validatorKeyword,
            ItemsValidator202012.validatorKeyword,
            ContainsValidator.validatorKeyword,
            AdditionalPropertiesValidator.validatorKeyword,
            PropertiesValidator.validatorKeyword,
            PatternPropertiesValidator.validatorKeyword,
            DependentSchemas.validatorKeyword,
            PropertyNamesValidator.validatorKeyword,
            IfValidator.validatorKeyword,
            NonValidationKeyword("then"),
            NonValidationKeyword("else"),
            AllOfValidator.validatorKeyword,
            AnyOfValidator.validatorKeyword,
            OneOfValidator.validatorKeyword,
            NotValidator.validatorKeyword
        ]
    )

    public static let V202012_UNEVALUATED: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/unevaluated",
        [
            UnevaluatedItemsValidator.validatorKeyword,
            UnevaluatedPropertiesValidator.validatorKeyword
        ]
    )

    public static let V202012_VALIDATION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/validation",
        [
            TypeValidator.validatorKeyword,
            ConstValidator.validatorKeyword,
            EnumValidator.validatorKeyword,
            MultipleOfValidator.validatorKeyword,
            MaximumValidator.validatorKeyword,
            ExclusiveMaximumValidator.validatorKeyword,
            MinimumValidator.validatorKeyword,
            ExclusiveMinimumValidator.validatorKeyword,
            MaxLengthValidator.validatorKeyword,
            MinLengthValidator.validatorKeyword,
            PatternValidator.validatorKeyword,
            MaxItemsValidator.validatorKeyword,
            MinItemsValidator.validatorKeyword,
            UniqueItemsValidator.validatorKeyword,
            MinMaxContainsValidator.validatorKeyword,
            MinContainsValidator.validatorKeywordMinContains,
            MaxPropertiesValidator.validatorKeyword,
            MinPropertiesValidator.validatorKeyword,
            RequiredValidator.validatorKeyword,
            DependentRequired.validatorKeyword
        ]
    )

    public static let V202012_META_DATA: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/meta-data",
        [
            AnnotationKeyword("title"),
            AnnotationKeyword("description"),
            AnnotationKeyword("default"),
            AnnotationKeyword("deprecated"),
            ReadOnlyValidator.validatorKeyword,
            WriteOnlyValidator.validatorKeyword,
            AnnotationKeyword("examples")
        ]
    )

    public static let V202012_FORMAT_ANNOTATION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/format-annotation", [NonValidationFormatKeyword.INSTANCE])

    public static let V202012_FORMAT_ASSERTION: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/format-assertion", [NonValidationFormatKeyword.INSTANCE])

    public static let V202012_CONTENT: Vocabulary = Vocabulary(
        "https://json-schema.org/draft/2020-12/vocab/content",
        [
            AnnotationKeyword("contentEncoding"),
            AnnotationKeyword("contentMediaType"),
            AnnotationKeyword("contentSchema")
        ]
    )

    public static let OPENAPI_3_1_BASE: Vocabulary = Vocabulary(
        "https://spec.openapis.org/oas/3.1/vocab/base",
        [
            AnnotationKeyword("example"),
            DiscriminatorValidator.validatorKeyword,
            AnnotationKeyword("externalDocs"),
            AnnotationKeyword("xml")
        ]
    )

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
