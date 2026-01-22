package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.collectString
import std.collection.map
import stdx.FCMPString
import stdx.StringCacheManager

// cjlint-ignore -start !G.OTH.03
public class Vocabulary <: Hashable & Equatable<Vocabulary> {
    public static let V201909_CORE: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/core"),
        [
            NonValidationKeyword("$id"),
            NonValidationKeyword("$schema"),
            NonValidationKeyword("$anchor"),
            RefValidator.VALIDATOR_KEYWORD,
            RecursiveRefValidator.VALIDATOR_KEYWORD,
            NonValidationKeyword("$recursiveAnchor"),
            NonValidationKeyword("$vocabulary"),
            NonValidationKeyword("$comment"),
            NonValidationKeyword("$defs")
        ]
    )

    public static let V201909_APPLICATOR: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/applicator"),
        [
            NonValidationKeyword("additionalItems"),
            UnevaluatedItemsValidator.VALIDATOR_KEYWORD,
            ItemsValidator.VALIDATOR_KEYWORD,
            ContainsValidator.VALIDATOR_KEYWORD,
            AdditionalPropertiesValidator.VALIDATOR_KEYWORD,
            UnevaluatedPropertiesValidator.VALIDATOR_KEYWORD,
            PropertiesValidator.VALIDATOR_KEYWORD,
            PatternPropertiesValidator.VALIDATOR_KEYWORD,
            DependentSchemas.VALIDATOR_KEYWORD,
            PropertyNamesValidator.VALIDATOR_KEYWORD,
            IfValidator.VALIDATOR_KEYWORD,
            NonValidationKeyword("then"),
            NonValidationKeyword("else"),
            AllOfValidator.VALIDATOR_KEYWORD,
            AnyOfValidator.VALIDATOR_KEYWORD,
            OneOfValidator.VALIDATOR_KEYWORD,
            NotValidator.VALIDATOR_KEYWORD
        ]
    )

    public static let V201909_VALIDATION: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/validation"),
        [
            MultipleOfValidator.VALIDATOR_KEYWORD,
            MaximumValidator.VALIDATOR_KEYWORD,
            ExclusiveMaximumValidator.VALIDATOR_KEYWORD,
            MinimumValidator.VALIDATOR_KEYWORD,
            ExclusiveMinimumValidator.VALIDATOR_KEYWORD,
            MaxLengthValidator.VALIDATOR_KEYWORD,
            MinLengthValidator.VALIDATOR_KEYWORD,
            PatternValidator.VALIDATOR_KEYWORD,
            MaxItemsValidator.VALIDATOR_KEYWORD,
            MinItemsValidator.VALIDATOR_KEYWORD,
            UniqueItemsValidator.VALIDATOR_KEYWORD,
            MinMaxContainsValidator.VALIDATOR_KEYWORD,
            MinContainsValidator.VALIDATOR_KEYWORD_MIN_CONTAINS,
            MaxPropertiesValidator.VALIDATOR_KEYWORD,
            MinPropertiesValidator.VALIDATOR_KEYWORD,
            RequiredValidator.VALIDATOR_KEYWORD,
            DependentRequired.VALIDATOR_KEYWORD,
            ConstValidator.VALIDATOR_KEYWORD,
            EnumValidator.VALIDATOR_KEYWORD,
            TypeValidator.VALIDATOR_KEYWORD
        ]
    )

    public static let V201909_META_DATA: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/meta-data"),
        [
            AnnotationKeyword("title"),
            AnnotationKeyword("description"),
            AnnotationKeyword("default"),
            AnnotationKeyword("deprecated"),
            ReadOnlyValidator.VALIDATOR_KEYWORD,
            WriteOnlyValidator.VALIDATOR_KEYWORD,
            AnnotationKeyword("examples")
        ]
    )

    public static let V201909_FORMAT: Vocabulary = Vocabulary(StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/format"),
        [NonValidationFormatKeyword.INSTANCE])

    public static let V201909_CONTENT: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/content"),
        [
            AnnotationKeyword("contentMediaType"),
            AnnotationKeyword("contentEncoding"),
            AnnotationKeyword("contentSchema")
        ]
    )

    public static let V202012_CORE: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/core"),
        [
            NonValidationKeyword("$id"),
            NonValidationKeyword("$schema"),
            RefValidator.VALIDATOR_KEYWORD,
            NonValidationKeyword("$anchor"),
            DynamicRefValidator.VALIDATOR_KEYWORD,
            NonValidationKeyword("$dynamicAnchor"),
            NonValidationKeyword("$vocabulary"),
            NonValidationKeyword("$comment"),
            NonValidationKeyword("$defs")
        ]
    )

    public static let V202012_APPLICATOR: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/applicator"),
        [
            PrefixItemsValidator.VALIDATOR_KEYWORD,
            ItemsValidator202012.VALIDATOR_KEYWORD,
            ContainsValidator.VALIDATOR_KEYWORD,
            AdditionalPropertiesValidator.VALIDATOR_KEYWORD,
            PropertiesValidator.VALIDATOR_KEYWORD,
            PatternPropertiesValidator.VALIDATOR_KEYWORD,
            DependentSchemas.VALIDATOR_KEYWORD,
            PropertyNamesValidator.VALIDATOR_KEYWORD,
            IfValidator.VALIDATOR_KEYWORD,
            NonValidationKeyword("then"),
            NonValidationKeyword("else"),
            AllOfValidator.VALIDATOR_KEYWORD,
            AnyOfValidator.VALIDATOR_KEYWORD,
            OneOfValidator.VALIDATOR_KEYWORD,
            NotValidator.VALIDATOR_KEYWORD
        ]
    )

    public static let V202012_UNEVALUATED: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/unevaluated"),
        [
            UnevaluatedItemsValidator.VALIDATOR_KEYWORD,
            UnevaluatedPropertiesValidator.VALIDATOR_KEYWORD
        ]
    )

    public static let V202012_VALIDATION: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/validation"),
        [
            TypeValidator.VALIDATOR_KEYWORD,
            ConstValidator.VALIDATOR_KEYWORD,
            EnumValidator.VALIDATOR_KEYWORD,
            MultipleOfValidator.VALIDATOR_KEYWORD,
            MaximumValidator.VALIDATOR_KEYWORD,
            ExclusiveMaximumValidator.VALIDATOR_KEYWORD,
            MinimumValidator.VALIDATOR_KEYWORD,
            ExclusiveMinimumValidator.VALIDATOR_KEYWORD,
            MaxLengthValidator.VALIDATOR_KEYWORD,
            MinLengthValidator.VALIDATOR_KEYWORD,
            PatternValidator.VALIDATOR_KEYWORD,
            MaxItemsValidator.VALIDATOR_KEYWORD,
            MinItemsValidator.VALIDATOR_KEYWORD,
            UniqueItemsValidator.VALIDATOR_KEYWORD,
            MinMaxContainsValidator.VALIDATOR_KEYWORD,
            MinContainsValidator.VALIDATOR_KEYWORD_MIN_CONTAINS,
            MaxPropertiesValidator.VALIDATOR_KEYWORD,
            MinPropertiesValidator.VALIDATOR_KEYWORD,
            RequiredValidator.VALIDATOR_KEYWORD,
            DependentRequired.VALIDATOR_KEYWORD
        ]
    )

    public static let V202012_META_DATA: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/meta-data"),
        [
            AnnotationKeyword("title"),
            AnnotationKeyword("description"),
            AnnotationKeyword("default"),
            AnnotationKeyword("deprecated"),
            ReadOnlyValidator.VALIDATOR_KEYWORD,
            WriteOnlyValidator.VALIDATOR_KEYWORD,
            AnnotationKeyword("examples")
        ]
    )

    public static let V202012_FORMAT_ANNOTATION: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/format-annotation"), [NonValidationFormatKeyword.INSTANCE])

    public static let V202012_FORMAT_ASSERTION: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/format-assertion"), [NonValidationFormatKeyword.INSTANCE])

    public static let V202012_CONTENT: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/content"),
        [
            AnnotationKeyword("contentEncoding"),
            AnnotationKeyword("contentMediaType"),
            AnnotationKeyword("contentSchema")
        ]
    )

    public static let OPENAPI_3_1_BASE: Vocabulary = Vocabulary(
        StringCacheManager.intern("https://spec.openapis.org/oas/3.1/vocab/base"),
        [
            AnnotationKeyword("example"),
            DiscriminatorValidator.VALIDATOR_KEYWORD,
            AnnotationKeyword("externalDocs"),
            AnnotationKeyword("xml")
        ]
    )

    private let iri: FCMPString
    private let keywords: Set<Keyword>

    public init(iri: FCMPString, keywords: Array<Keyword>) {
        this.iri = iri
        this.keywords = HashSet<Keyword>()
        if (keywords.isEmpty()) {
            return
        }
        for (i in 0..keywords.size) {
            this.keywords.add(keywords[i])
        }
    }

    public func getIri(): FCMPString {
        return iri
    }

    public func getKeywords(): Set<Keyword> {
        return keywords
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: iri.hashCode())

        var keywordsHash: Int64 = 0
        if (!keywords.isEmpty()) {
            for (keyword in keywords) {
                keywordsHash = keywordsHash ^ keyword.hashCode()
            }
        }
        hasher.write(keywordsHash)
        return hasher.finish()
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(other: Vocabulary): Bool {
        if (iri != other.iri) {
            return false
        }
        if (keywords.size != other.keywords.size) {
            return false
        }
        // Check if all keywords in this are in other
        if (!keywords.isEmpty()) {
            for (keyword in keywords) {
                if (!other.keywords.contains(keyword)) {
                    return false
                }
            }
        }
        return true
    }
    // cjlint-ignore -end !G.OPR.01

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("Vocabulary [iri=")
        sb.append(iri.value)
        sb.append(", keywords=[")
        if (keywords.size > 0) {
            var first = true
            for (keyword in keywords) {
                if (!first) {
                    sb.append(", ")
                }
                sb.append(keyword.toString())
                first = false
            }
        }
        sb.append("]]")
        sb.toString()
    }
}
// cjlint-ignore -end !G.OTH.03
