package jsonschemavalidator

import std.unicode.UnicodeStringExtension
import std.collection.Map
import std.collection.HashMap
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonKind
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdxlocal.StringCacheManager
import stdxlocal.FCMPString

// cjlint-ignore -start !G.ERR.01
public class JsonMetaSchema <: ToString {
    private static let LOGGER: Logger = getGlobalLogger()
    public static let ANCHOR_WRAPPER: FCMPString = StringCacheManager.intern("$anchor")
    public static let DYNAMIC_ANCHOR_WRAPPER: FCMPString = StringCacheManager.intern("$dynamicAnchor")
    private let iri: String
    private let idKeyword: String
    private let idKeywordWrapper: FCMPString
    private let keywords: HashMap<String, Keyword>
    private let vocabularies: HashMap<String, Bool>
    private let specification: ?VersionFlag

    private let _builder: JsonMetaSchemaBuilder

    /**
     * @throws IllegalArgumentException
     */
    JsonMetaSchema(iri: String, idKeyword: String, keywords: HashMap<String, Keyword>,
        vocabularies: HashMap<String, Bool>, specification: ?VersionFlag, builder: JsonMetaSchemaBuilder) {
        if (iri.isBlank()) {
            throw IllegalArgumentException("iri must not be null or blank")
        }
        if (idKeyword.isBlank()) {
            throw IllegalArgumentException("idKeyword must not be null or blank")
        }

        this.iri = iri
        this.idKeyword = idKeyword
        this.idKeywordWrapper = StringCacheManager.intern(idKeyword)
        this.keywords = keywords
        this.specification = specification
        this.vocabularies = vocabularies
        this._builder = builder
    }

    public static func getV4(): JsonMetaSchema {
        return Version4().getInstance()
    }

    public static func getV6(): JsonMetaSchema {
        return Version6().getInstance()
    }

    public static func getV7(): JsonMetaSchema {
        return Version7().getInstance()
    }

    public static func getV201909(): JsonMetaSchema {
        return Version201909().getInstance()
    }

    public static func getV202012(): JsonMetaSchema {
        return Version202012().getInstance()
    }

    /**
     * Create a builder without keywords or formats.
     * <p>
     * Use {@link #getV4()} for the Draft 4 Metaschema, or if you need a builder based on Draft4, use
     *
     * <code>
     * JsonMetaSchema.builder("http://your-metaschema-iri", JsonMetaSchema.getV4()).build()
     * </code>
     *
     * @param iri the IRI of the metaschema that will be defined via this builder.
     * @return a builder instance without any keywords or formats - usually not what one needs.
     */
    public static func builder(iri: String): JsonMetaSchemaBuilder {
        return JsonMetaSchemaBuilder(iri)
    }

    /**
     * Create a builder.
     *
     * @param iri       the IRI of your new JsonMetaSchema that will be defined via
     *                  this builder.
     * @param blueprint the JsonMetaSchema to base your custom JsonMetaSchema on.
     * @return a builder instance preconfigured to be the same as blueprint, but
     *         with a different uri.
     */
    public static func builder(iri: String, blueprint: JsonMetaSchema): JsonMetaSchemaBuilder {
        let builder: JsonMetaSchemaBuilder = builder(blueprint)
        builder.iri = iri
        return builder
    }

    /**
     * Create a builder.
     *
     * @param blueprint the JsonMetaSchema to base your custom JsonMetaSchema on.
     * @return a builder instance preconfigured to be the same as blueprint
     */
    public static func builder(blueprint: JsonMetaSchema): JsonMetaSchemaBuilder {
        let vocabularies = HashMap<String, Bool>(blueprint.getVocabularies())
        return builder(blueprint.getIri())
            .idKeyword(blueprint.idKeyword)
            .keywords(blueprint._builder._keywords.values())
            .formats(blueprint._builder._formats.values())
            .specification(blueprint.getSpecification())
            .vocabularies(vocabularies)
            .vocabularyFactory(blueprint._builder._vocabularyFactory)
            .formatKeywordFactory(blueprint._builder._formatKeywordFactory)
            .unknownKeywordFactory(blueprint._builder._unknownKeywordFactory)
    }

    public func getIdKeyword(): String {
        idKeyword
    }

    public func getIdKeywordWrapper(): FCMPString {
        idKeywordWrapper
    }

    public func readId(schemaNode: JsonValue): Option<String> {
        return readText(schemaNode, idKeywordWrapper)
    }

    public func readAnchor(schemaNode: JsonValue): Option<String> {
        let supportsAnchor: Bool = keywords.contains("$anchor")
        if (supportsAnchor) {
            return readText(schemaNode, ANCHOR_WRAPPER)
        }
        return Option<String>.None
    }

    public func readDynamicAnchor(schemaNode: JsonValue): Option<String> {
        let supportsDynamicAnchor: Bool = keywords.contains("$dynamicAnchor")
        if (supportsDynamicAnchor) {
            return readText(schemaNode, DYNAMIC_ANCHOR_WRAPPER)
        }
        return Option<String>.None
    }

    private static func readText(value: JsonValue, field: FCMPString): Option<String> {
        value.tryStringField(field)
    }

    public func getIri(): String {
        iri
    }

    public func getKeywords(): HashMap<String, Keyword> {
        keywords
    }

    public func getVocabularies(): HashMap<String, Bool> {
        vocabularies
    }

    public func getSpecification(): ?VersionFlag {
        specification
    }

    /**
     * Creates a new validator of the keyword.
     *
     * @param validationContext the validation context
     * @param schemaLocation the schema location
     * @param evaluationPath the evaluation path
     * @param keyword the keyword
     * @param schemaNode the schema node
     * @param parentSchema the parent schema
     * @return the validator
     */
    public func newValidator( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 5 parameters.
        validationContext: ValidationContext, schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath, keywordStr: String, schemaNode: JsonValue, parentSchema: ?JsonSchema): ?JsonValidator {
        try {
            var keyword = keywords.get(keywordStr)

            if (keyword.isNone()) {
                if (let Some(errorMessageKeyword) <- validationContext.getConfig().getErrorMessageKeyword()) {
                    if (keywordStr == errorMessageKeyword) {
                        return Option<JsonValidator>.None
                    }
                }
                if (validationContext.getConfig().isNullableKeywordEnabled() && keywordStr == "nullable") {
                    return Option<JsonValidator>.None
                }
                if (ValidatorTypeCodeValues.DISCRIMINATOR == keywordStr &&
                    validationContext.getConfig().isDiscriminatorKeywordEnabled()) {
                    return DiscriminatorValidator.NEW_INSTANCE(
                        schemaLocation,
                        evaluationPath,
                        schemaNode,
                        parentSchema,
                        validationContext
                    )
                }

                keyword = if (let Some(factory) <- _builder._unknownKeywordFactory) {
                    factory.getKeyword(keywordStr, validationContext)
                } else {
                    UnknownKeywordFactory.INSTANCE.getKeyword(keywordStr, validationContext)
                }

                if (keyword.isNone()) {
                    return Option<JsonValidator>.None
                }
            }

            if (let Some(kw) <- keyword) {
                return kw.newValidator(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext)
            }
            return Option<JsonValidator>.None
        } catch (e: Exception) {
            if (e is JsonSchemaException) {
                throw e
            } else {
                LOGGER.warn("Could not load validator ${keywordStr}")
                throw JsonSchemaException(e.message)
            }
        }
    }

    public func toString(): String {
        iri
    }

    public func hashCode(): Int64 {
        return iri.hashCode()
    }

    public operator func ==(another: JsonMetaSchema): Bool {
        iri == another.iri
    }
}

public class JsonMetaSchemaBuilder {
    var iri: String
    private var _idKeyword: String = "$id"

    var _specification: ?VersionFlag = Option<VersionFlag>.None
    var _keywords: HashMap<String, Keyword> = HashMap<String, Keyword>()
    var _formats: HashMap<String, Format> = HashMap<String, Format>()
    var _vocabularies: HashMap<String, Bool> = HashMap<String, Bool>()
    var _formatKeywordFactory: ?FormatKeywordFactory = Option<FormatKeywordFactory>.None
    var _vocabularyFactory: ?VocabularyFactory = Option<VocabularyFactory>.None
    var _unknownKeywordFactory: ?KeywordFactory = Option<KeywordFactory>.None

    public init(iri: String) {
        this.iri = iri
    }

    private func createKeywordsMap(keywords: HashMap<String, Keyword>, formats: HashMap<String, Format>): HashMap<String,
        Keyword> {
        var formatKeywordPresent = false
        let map = HashMap<String, Keyword>()

        // cjlint-ignore -start !G.VAR.02
        for ((keywordName, keyword) in keywords) {
            // cjlint-ignore -end !G.VAR.02
            if (keywordName == ValidatorTypeCodeValues.FORMAT) {
                // Indicate that the format keyword needs to be created
                formatKeywordPresent = true
            } else {
                map.add(keyword.getValue(), keyword)
            }
        }

        if (formatKeywordPresent) {
            let formatKeyword = if (let Some(factory) <- _formatKeywordFactory) {
                factory.newInstance(formats)
            } else {
                FormatKeyword(formats)
            }
            map.add(formatKeyword.getValue(), formatKeyword)
        }

        return map
    }

    /**
     * Sets the format keyword factory.
     *
     * @param formatKeywordFactory the format keyword factory
     * @return the builder
     */
    public func formatKeywordFactory(aformatKeywordFactory: ?FormatKeywordFactory): JsonMetaSchemaBuilder {
        _formatKeywordFactory = aformatKeywordFactory
        this
    }

    /**
     * Sets the vocabulary factory for handling custom vocabularies.
     *
     * @param vocabularyFactory the factory
     * @return the builder
     */
    public func vocabularyFactory(avocabularyFactory: ?VocabularyFactory): JsonMetaSchemaBuilder {
        _vocabularyFactory = avocabularyFactory
        this
    }

    /**
     * Sets the keyword factory for handling unknown keywords.
     *
     * @param unknownKeywordFactory the factory
     * @return the builder
     */
    public func unknownKeywordFactory(aunknownKeywordFactory: ?KeywordFactory): JsonMetaSchemaBuilder {
        _unknownKeywordFactory = aunknownKeywordFactory
        this
    }

    /**
     * Customize the formats.
     *
     * @param customizer the customizer
     * @return the builder
     */
    public func formats(customizer: (Map<String, Format>) -> Unit): JsonMetaSchemaBuilder {
        customizer(_formats)
        this
    }

    /**
     * Customize the keywords.
     *
     * @param customizer the customizer
     * @return the builder
     */
    public func keywords(customizer: (Map<String, Keyword>) -> Unit): JsonMetaSchemaBuilder {
        customizer(_keywords)
        this
    }

    /**
     * Adds the keyword.
     *
     * @param keyword the keyword
     * @return the builder
     */
    public func keyword(akeyword: Keyword): JsonMetaSchemaBuilder {
        _keywords.add(akeyword.getValue(), akeyword)
        this
    }

    /**
     * Adds the keywords.
     *
     * @param keywords the keywords
     * @return the builder
     */
    public func keywords<K>(akeywords: Collection<K>): JsonMetaSchemaBuilder where K <: Keyword {
        for (k in akeywords) {
            _keywords.add(k.getValue(), k)
        }
        this
    }

    /**
     * Adds the format.
     *
     * @param format the format
     * @return the builder
     */
    public func format(aformat: Format): JsonMetaSchemaBuilder {
        _formats.add(aformat.getName(), aformat)
        this
    }

    /**
     * Adds the formats.
     *
     * @param formats the formats
     * @return the builder
     */
    public func formats<T>(aformats: Collection<T>): JsonMetaSchemaBuilder where T <: Format {
        for (f in aformats) {
            format(f)
        }
        this
    }

    /**
     * Adds a required vocabulary.
     * <p>
     * Note that an error will be raised if this vocabulary is unknown.
     *
     * @param vocabulary the vocabulary IRI
     * @return the builder
     */
    public func vocabulary(avocabulary: String): JsonMetaSchemaBuilder {
        return vocabulary(avocabulary, true)
    }

    /**
     * Adds a vocabulary.
     *
     * @param vocabulary the vocabulary IRI
     * @param required   true indicates if the vocabulary is not recognized
     *                   processing should stop
     * @return the builder
     */
    public func vocabulary(vocabulary: String, required: Bool): JsonMetaSchemaBuilder {
        _vocabularies.add(vocabulary, required)
        this
    }

    /**
     * Adds the vocabularies.
     *
     * @param vocabularies the vocabularies to add
     * @return the builder
     */
    public func vocabularies(vocabularies: Map<String, Bool>): JsonMetaSchemaBuilder {
        _vocabularies.add(all: vocabularies)
        this
    }

    /**
     * Customize the vocabularies.
     *
     * @param customizer the customizer
     * @return the builder
     */
    public func vocabularies(acustomizer: (Map<String, Bool>) -> Unit): JsonMetaSchemaBuilder {
        acustomizer(_vocabularies)
        this
    }

    /**
     * Sets the specification.
     *
     * @param specification the specification
     * @return the builder
     */
    public func specification(aspecification: ?VersionFlag): JsonMetaSchemaBuilder {
        _specification = aspecification
        this
    }

    /**
     * Sets the id keyword.
     *
     * @param idKeyword the id keyword
     * @return the builder
     */
    public func idKeyword(aidKeyword: String): JsonMetaSchemaBuilder {
        _idKeyword = aidKeyword
        this
    }

    public func build(): JsonMetaSchema {
        // create builtin keywords with (custom) formats.
        var keywords: HashMap<String, Keyword> = _keywords

        if (let Some(specification) <- _specification) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            if (specification.getVersionFlagValue() >= SpecVersion.V201909.getVersionFlagValue()) {
                keywords = HashMap<String, Keyword>(_keywords)
                for ((id, required) in _vocabularies) {
                    var vocabulary: ?Vocabulary = Option.None
                    if (let Some(vocabularyFactory) <- _vocabularyFactory) {
                        vocabulary = vocabularyFactory.getVocabulary(id)
                    }
                    if (vocabulary.isNone()) {
                        vocabulary = Vocabularies.getVocabulary(id)
                    }
                    if (let Some(vocab) <- vocabulary) {
                        for (keyword in vocab.getKeywords()) {
                            keywords.add(keyword.getValue(), keyword)
                        }
                    } else if (required) {
                        let validationMessage = ValidationMessageBuilder()
                            .setMessage("Meta-schema '{1}' has unknown required vocabulary '{2}'")
                            .setArguments([iri, id])
                            .build()
                        throw InvalidSchemaException(validationMessage)
                    }
                }
            }
        }

        let result: HashMap<String, Keyword> = createKeywordsMap(keywords, _formats)
        return JsonMetaSchema(iri, _idKeyword, result, _vocabularies, _specification, this)
    }

    public func addKeyword(akeyword: Keyword): JsonMetaSchemaBuilder {
        return keyword(akeyword)
    }

    public func addKeywords<T>(akeywords: Collection<T>): JsonMetaSchemaBuilder where T <: Keyword {
        return keywords(akeywords)
    }

    public func addFormat(aformat: Format): JsonMetaSchemaBuilder {
        return format(aformat)
    }

    public func addFormats<T>(aformats: Collection<T>): JsonMetaSchemaBuilder where T <: Format {
        return formats(aformats)
    }
}
// cjlint-ignore -end !G.ERR.01
