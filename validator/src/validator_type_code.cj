package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.List
import std.collection.filter
import std.collection.map
import std.collection.collectArrayList
import stdx.encoding.json.JsonValue

// cjlint-ignore -start !G.ITF.04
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
        (VersionCode.MaxV7, AdditionalPropertiesValidator.validatorKeyword),
        (VersionCode.MaxV7, AllOfValidator.validatorKeyword),
        (VersionCode.MaxV7, AnyOfValidator.validatorKeyword),
        (VersionCode.MinV6MaxV7, ConstValidator.validatorKeyword),
        (VersionCode.MinV6MaxV7, ContainsValidator.validatorKeyword),
        (VersionCode.V7, ContentEncodingValidator.validatorKeyword),
        (VersionCode.V7, ContentMediaTypeValidator.validatorKeyword),
        (VersionCode.AllVersions, DependenciesValidator.validatorKeyword),
        (VersionCode.None, DependentRequired.validatorKeyword),
        (VersionCode.None, DependentSchemas.validatorKeyword),
        (VersionCode.None, DiscriminatorValidator.validatorKeyword),
        (VersionCode.None, DynamicRefValidator.validatorKeyword),
        (VersionCode.MaxV7, EnumValidator.validatorKeyword),
        (VersionCode.MinV6MaxV7, ExclusiveMaximumValidator.validatorKeyword),
        (VersionCode.MinV6MaxV7, ExclusiveMinimumValidator.validatorKeyword),
        (VersionCode.MinV6, FalseValidator.validatorKeyword),
        (VersionCode.MaxV7, NonValidationFormatKeyword.INSTANCE),
        (VersionCode.V7, IfValidator.validatorKeyword),
        (VersionCode.None, ItemsValidator202012.validatorKeyword),
        (VersionCode.MaxV7, ItemsValidator.validatorKeyword),
        (VersionCode.None, MinMaxContainsValidator.validatorKeyword),
        (VersionCode.MaxV7, MaxItemsValidator.validatorKeyword),
        (VersionCode.MaxV7, MaxLengthValidator.validatorKeyword),
        (VersionCode.MaxV7, MaxPropertiesValidator.validatorKeyword),
        (VersionCode.MaxV7, MaximumValidator.validatorKeyword),
        (VersionCode.None, MinContainsValidator.validatorKeywordMinContains),
        (VersionCode.MaxV7, MinItemsValidator.validatorKeyword),
        (VersionCode.MaxV7, MinLengthValidator.validatorKeyword),
        (VersionCode.MaxV7, MinPropertiesValidator.validatorKeyword),
        (VersionCode.MaxV7, MinimumValidator.validatorKeyword),
        (VersionCode.MaxV7, MultipleOfValidator.validatorKeyword),
        (VersionCode.AllVersions, NotAllowedValidator.validatorKeyword),
        (VersionCode.MaxV7, NotValidator.validatorKeyword),
        (VersionCode.MaxV7, OneOfValidator.validatorKeyword),
        (VersionCode.MaxV7, PatternPropertiesValidator.validatorKeyword),
        (VersionCode.MaxV7, PatternValidator.validatorKeyword),
        (VersionCode.None, PrefixItemsValidator.validatorKeyword),
        (VersionCode.MaxV7, PropertiesValidator.validatorKeyword),
        (VersionCode.MinV6MaxV7, PropertyNamesValidator.validatorKeyword),
        (VersionCode.V7, ReadOnlyValidator.validatorKeyword),
        (VersionCode.None, RecursiveRefValidator.validatorKeyword),
        (VersionCode.MaxV7, RefValidator.validatorKeyword),
        (VersionCode.MaxV7, RequiredValidator.validatorKeyword),
        (VersionCode.MinV6, TrueValidator.validatorKeyword),
        (VersionCode.MaxV7, TypeValidator.validatorKeyword),
        (VersionCode.None, UnevaluatedItemsValidator.validatorKeyword),
        (VersionCode.None, UnevaluatedPropertiesValidator.validatorKeyword),
        (VersionCode.None, UnionTypeValidator.validatorKeyword),
        (VersionCode.MaxV7, UniqueItemsValidator.validatorKeyword),
        (VersionCode.V7, WriteOnlyValidator.validatorKeyword),    
        (VersionCode.AllVersions, NonValidationKeyword(ValidatorTypeCodeValues.ID))    
    ]

    public static func getKeywords(versionFlag: VersionFlag): List<Keyword> {
        return ALL_VALUES |> filter {x => x[0].getVersions().contains(versionFlag)} |> map{tuple => tuple[1]} |> collectArrayList       
    }
}
// cjlint-ignore -end !G.ERR.01
// cjlint-ignore -end !G.ITF.04
