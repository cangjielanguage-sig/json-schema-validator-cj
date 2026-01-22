package jsonschemavalidator

import std.collection.HashMap
import stdx.encoding.json.JsonValue
import stdx.FCMPString
import stdx.StringCacheManager

public abstract class BaseFormatJsonValidator <: BaseJsonValidator {
    protected let assertionsEnabled: Bool

    private static let FORMAT_ASSERTION_VOCABULARY = StringCacheManager.intern("https://json-schema.org/draft/2020-12/vocab/format-assertion")
    private static let FORMAT_VOCABULARY = StringCacheManager.intern("https://json-schema.org/draft/2019-09/vocab/format")

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: ?Keyword,
        validationContext: ValidationContext
    ) {
        super(
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            errorMessageType,
            keyword,
            validationContext,
            false
        )

        let dialect = this.validationContext.getMetaSchema().getSpecification()
        assertionsEnabled = if (let Some(d) <- dialect) {
            if (d.getVersionFlagValue() < VersionFlag.V201909.getVersionFlagValue()) {
                true
            } else {
                isAssertionVocabularyEnabled(
                    dialect,
                    validationContext.getMetaSchema().getVocabularies()
                )
            }
        } else {
            true
        }
    }

    protected func isFormatAssertionVocabularyEnabled(): Bool {
        isAssertionVocabularyEnabled(
            validationContext.getMetaSchema().getSpecification(),
            validationContext.getMetaSchema().getVocabularies()
        )
    }

    private static func isAssertionVocabularyEnabled(
        specification: ?VersionFlag,
        vocabularies: HashMap<FCMPString, Bool>
    ): Bool {
        // cjlint-ignore -start !G.OTH.03
        if (let Some(specification) <- specification) {
            if (specification == VersionFlag.V202012) {
                return vocabularies.contains(FORMAT_ASSERTION_VOCABULARY)
            } else if (specification == VersionFlag.V201909) {
                return vocabularies.get(FORMAT_VOCABULARY) ?? false
            }
        }
        // cjlint-ignore -end !G.OTH.03
        return false
    }

    protected func isAssertionsEnabled(executionContext: ExecutionContext): Bool {
        return executionContext.getExecutionConfig().getFormatAssertionsEnabled() ?? assertionsEnabled
    }
}
