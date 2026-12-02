package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.List
import std.collection.filter
import std.collection.map
import std.collection.collectArrayList
import stdxlocal.encoding.json.JsonValue

// cjlint-ignore -start !G.ERR.01
public class ValidatorTypeCode {

    // private static func getAllValues(): Array<ValidatorTypeCode> {
    //     return [ADDITIONAL_PROPERTIES, ALL_OF, ANY_OF, CONST, CONTAINS, CONTENT_ENCODING, CONTENT_MEDIA_TYPE,
    //         DEPENDENCIES, DEPENDENT_REQUIRED, DEPENDENT_SCHEMAS, DISCRIMINATOR, DYNAMIC_REF, ENUM, EXCLUSIVE_MAXIMUM,
    //         EXCLUSIVE_MINIMUM, FALSE, FORMAT, ID, IF_THEN_ELSE, ITEMS_202012, ITEMS, MAX_CONTAINS, MAX_ITEMS, MAX_LENGTH,
    //         MAX_PROPERTIES, MAXIMUM, MIN_CONTAINS, MIN_ITEMS, MIN_LENGTH, MIN_PROPERTIES, MINIMUM, MULTIPLE_OF,
    //         NOT_ALLOWED, NOT, ONE_OF, PATTERN_PROPERTIES, PATTERN, PREFIX_ITEMS, PROPERTIES, PROPERTYNAMES, READ_ONLY,
    //         RECURSIVE_REF, REF, REQUIRED, TRUE, TYPE, UNEVALUATED_ITEMS, UNEVALUATED_PROPERTIES, UNION_TYPE,
    //         UNIQUE_ITEMS, WRITE_ONLY]
    // }

    private static let ALL_VALUES: Array<(VersionCode, Keyword)> = [
        (VersionCode.MaxV7, AdditionalPropertiesValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, AllOfValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, AnyOfValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6MaxV7, ConstValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6MaxV7, ContainsValidator.VALIDATOR_KEYWORD),
        (VersionCode.V7, ContentEncodingValidator.VALIDATOR_KEYWORD),
        (VersionCode.V7, ContentMediaTypeValidator.VALIDATOR_KEYWORD),
        (VersionCode.AllVersions, DependenciesValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, DependentRequired.VALIDATOR_KEYWORD),
        (VersionCode.None, DependentSchemas.VALIDATOR_KEYWORD),
        (VersionCode.None, DiscriminatorValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, DynamicRefValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, EnumValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6MaxV7, ExclusiveMaximumValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6MaxV7, ExclusiveMinimumValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6, FalseValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, NonValidationFormatKeyword.INSTANCE),
        (VersionCode.V7, IfValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, ItemsValidator202012.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, ItemsValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, MinMaxContainsValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MaxItemsValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MaxLengthValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MaxPropertiesValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MaximumValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, MinContainsValidator.VALIDATOR_KEYWORD_MIN_CONTAINS),
        (VersionCode.MaxV7, MinItemsValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MinLengthValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MinPropertiesValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MinimumValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, MultipleOfValidator.VALIDATOR_KEYWORD),
        (VersionCode.AllVersions, NotAllowedValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, NotValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, OneOfValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, PatternPropertiesValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, PatternValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, PrefixItemsValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, PropertiesValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6MaxV7, PropertyNamesValidator.VALIDATOR_KEYWORD),
        (VersionCode.V7, ReadOnlyValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, RecursiveRefValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, RefValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, RequiredValidator.VALIDATOR_KEYWORD),
        (VersionCode.MinV6, TrueValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, TypeValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, UnevaluatedItemsValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, UnevaluatedPropertiesValidator.VALIDATOR_KEYWORD),
        (VersionCode.None, UnionTypeValidator.VALIDATOR_KEYWORD),
        (VersionCode.MaxV7, UniqueItemsValidator.VALIDATOR_KEYWORD),
        (VersionCode.V7, WriteOnlyValidator.VALIDATOR_KEYWORD),
        (VersionCode.AllVersions, NonValidationKeyword(ValidatorTypeCodeValues.ID))
    ]

    public static func getKeywords(versionFlag: VersionFlag): List<Keyword> {
        let result = ArrayList<Keyword>()
        if (ALL_VALUES.isEmpty()) {
            return result
        }
        for (tuple in ALL_VALUES) {
            if (tuple[0].getVersions().contains(versionFlag)) {
                result.add(tuple[1])
            }
        }
        result
    }
}
// cjlint-ignore -end !G.ERR.01
