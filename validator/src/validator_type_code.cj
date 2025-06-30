package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.List
import stdx.encoding.json.JsonValue

// cjlint-ignore -start !G.ITF.04
// cjlint-ignore -start !G.ERR.01
public class ValidatorTypeCode <: Keyword & ErrorMessageType {
    public static let ADDITIONAL_PROPERTIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ADDITIONAL_PROPERTIES,
        "1001",
        AdditionalPropertiesValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let ALL_OF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ALL_OF,
        "1002",
        AllOfValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let ANY_OF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ANY_OF,
        "1003",
        AnyOfValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let CONST: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.CONST,
        "1042",
        ConstValidator.newInstance,
        VersionCode.MinV6MaxV7
    )
    public static let CONTAINS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.CONTAINS,
        "1043",
        ContainsValidator.newInstance,
        VersionCode.MinV6MaxV7
    )
    public static let CONTENT_ENCODING: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.CONTENT_ENCODING,
        "1052",
        ContentEncodingValidator.newInstance,
        VersionCode.V7
    )
    public static let CONTENT_MEDIA_TYPE: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.CONTENT_MEDIA_TYPE,
        "1053",
        ContentMediaTypeValidator.newInstance,
        VersionCode.V7
    )
    public static let DEPENDENCIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.DEPENDENCIES,
        "1007",
        DependenciesValidator.newInstance,
        VersionCode.AllVersions
    )
    public static let DEPENDENT_REQUIRED: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.DEPENDENT_REQUIRED,
        "1045",
        DependentRequiredValidator.newInstance,
        VersionCode.None
    )
    public static let DEPENDENT_SCHEMAS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.DEPENDENT_SCHEMAS,
        "1046",
        DependentSchemasValidator.newInstance,
        VersionCode.None
    )
    public static let DISCRIMINATOR: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.DISCRIMINATOR,
        "2001",
        DiscriminatorValidator.newInstance,
        VersionCode.None
    )
    public static let DYNAMIC_REF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.DYNAMIC_REF,
        "1051",
        DynamicRefValidator.newInstance,
        VersionCode.None
    )
    public static let ENUM: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ENUM,
        "1008",
        EnumValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let EXCLUSIVE_MAXIMUM: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.EXCLUSIVE_MAXIMUM,
        "1038",
        ExclusiveMaximumValidator.newInstance,
        VersionCode.MinV6MaxV7
    )
    public static let EXCLUSIVE_MINIMUM: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.EXCLUSIVE_MINIMUM,
        "1039",
        ExclusiveMinimumValidator.newInstance,
        VersionCode.MinV6MaxV7
    )
    public static let FALSE: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.FALSE,
        "1041",
        FalseValidator.newInstance,
        VersionCode.MinV6
    )
    public static let FORMAT: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.FORMAT,
        "1009",
        FormatValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let ID: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ID,
        "1036",
        Option<ValidatorFactory>.None,
        VersionCode.AllVersions
    )
    public static let IF_THEN_ELSE: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.IF,
        "1037",
        IfValidator.newInstance,
        VersionCode.V7
    )
    public static let ITEMS_202012: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ITEMS,
        "1010",
        Items202012Validator.newInstance,
        VersionCode.None
    )
    public static let ITEMS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ITEMS,
        "1010",
        ItemsValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MAX_CONTAINS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MAX_CONTAINS,
        "1006",
        MinMaxContainsValidator.newInstance,
        VersionCode.None
    )
    public static let MAX_ITEMS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MAX_ITEMS,
        "1012",
        MaxItemsValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MAX_LENGTH: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MAX_LENGTH,
        "1013",
        MaxLengthValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MAX_PROPERTIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MAX_PROPERTIES,
        "1014",
        MaxPropertiesValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MAXIMUM: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MAXIMUM,
        "1011",
        MaximumValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MIN_CONTAINS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MIN_CONTAINS,
        "1049",
        MinMaxContainsValidator.newInstance,
        VersionCode.None
    )
    public static let MIN_ITEMS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MIN_ITEMS,
        "1016",
        MinItemsValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MIN_LENGTH: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MIN_LENGTH,
        "1017",
        MinLengthValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MIN_PROPERTIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MIN_PROPERTIES,
        "1018",
        MinPropertiesValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MINIMUM: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MINIMUM,
        "1015",
        MinimumValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let MULTIPLE_OF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.MULTIPLE_OF,
        "1019",
        MultipleOfValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let NOT_ALLOWED: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.NOT_ALLOWED,
        "1033",
        NotAllowedValidator.newInstance,
        VersionCode.AllVersions
    )
    public static let NOT: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.NOT,
        "1020",
        NotValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let ONE_OF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.ONE_OF,
        "1022",
        OneOfValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let PATTERN_PROPERTIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.PATTERN_PROPERTIES,
        "1024",
        PatternPropertiesValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let PATTERN: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.PATTERN,
        "1023",
        PatternValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let PREFIX_ITEMS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.PREFIX_ITEMS,
        "1048",
        PrefixItemsValidator.newInstance,
        VersionCode.None
    )
    public static let PROPERTIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.PROPERTIES,
        "1025",
        PropertiesValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let PROPERTYNAMES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.PROPERTY_NAMES,
        "1044",
        PropertyNamesValidator.newInstance,
        VersionCode.MinV6MaxV7
    )
    public static let READ_ONLY: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.READ_ONLY,
        "1032",
        ReadOnlyValidator.newInstance,
        VersionCode.V7
    )
    public static let RECURSIVE_REF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.RECURSIVE_REF,
        "1050",
        RecursiveRefValidator.newInstance,
        VersionCode.None
    )
    public static let REF: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.REF,
        "1026",
        RefValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let REQUIRED: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.REQUIRED,
        "1028",
        RequiredValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let TRUE: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.TRUE,
        "1040",
        TrueValidator.newInstance,
        VersionCode.MinV6
    )
    public static let TYPE: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.TYPE,
        "1029",
        TypeValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let UNEVALUATED_ITEMS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.UNEVALUATED_ITEMS,
        "1021",
        UnevaluatedItemsValidator.newInstance,
        VersionCode.None
    )
    public static let UNEVALUATED_PROPERTIES: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.UNEVALUATED_PROPERTIES,
        "1047",
        UnevaluatedPropertiesValidator.newInstance,
        VersionCode.None
    )
    public static let UNION_TYPE: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.UNION_TYPE,
        "1030",
        UnionTypeValidator.newInstance,
        VersionCode.None
    )
    public static let UNIQUE_ITEMS: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.UNIQUE_ITEMS,
        "1031",
        UniqueItemsValidator.newInstance,
        VersionCode.MaxV7
    )
    public static let WRITE_ONLY: ValidatorTypeCode = ValidatorTypeCode(
        ValidatorTypeCodeValues.WRITE_ONLY,
        "1027",
        WriteOnlyValidator.newInstance,
        VersionCode.V7
    )

    private let value: String
    private let errorCode: String
    private let validatorFactory: ?ValidatorFactory
    private let versionCode: VersionCode

    private init(value: String, errorCode: String, validatorFactory: ?ValidatorFactory, versionCode: VersionCode) {
        this.value = value
        this.errorCode = errorCode
        this.validatorFactory = validatorFactory
        this.versionCode = versionCode
    }

    public func getValue(): String {
        return value
    }

    public func getErrorCode(): String {
        return errorCode
    }

    public func getVersionCode(): VersionCode {
        return versionCode
    }

    public func getErrorCodeValue(): String {
        return getValue()
    }

    public func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue,
        parentSchema: ?JsonSchema, validationContext: ValidationContext): JsonValidator {
        match (validatorFactory) {
            case Option<ValidatorFactory>.Some(factory) => return factory(this)(
                schemaLocation,
                evaluationPath,
                schemaNode,
                parentSchema,
                validationContext
            )
            case Option<ValidatorFactory>.None => throw UnsupportedException("No suitable validator for ${getValue()}")
        }
    }

    public func toString(): String {
        return getValue()
    }

    public func hashCode(): Int64 {
        return value.hashCode()
    }

    public operator func ==(other: ValidatorTypeCode): Bool {
        return value == other.value
    }

    private static func getAllValues(): Array<ValidatorTypeCode> {
        return [ADDITIONAL_PROPERTIES, ALL_OF, ANY_OF, CONST, CONTAINS, CONTENT_ENCODING, CONTENT_MEDIA_TYPE,
            DEPENDENCIES, DEPENDENT_REQUIRED, DEPENDENT_SCHEMAS, DISCRIMINATOR, DYNAMIC_REF, ENUM, EXCLUSIVE_MAXIMUM,
            EXCLUSIVE_MINIMUM, FALSE, FORMAT, ID, IF_THEN_ELSE, ITEMS_202012, ITEMS, MAX_CONTAINS, MAX_ITEMS, MAX_LENGTH,
            MAX_PROPERTIES, MAXIMUM, MIN_CONTAINS, MIN_ITEMS, MIN_LENGTH, MIN_PROPERTIES, MINIMUM, MULTIPLE_OF,
            NOT_ALLOWED, NOT, ONE_OF, PATTERN_PROPERTIES, PATTERN, PREFIX_ITEMS, PROPERTIES, PROPERTYNAMES, READ_ONLY,
            RECURSIVE_REF, REF, REQUIRED, TRUE, TYPE, UNEVALUATED_ITEMS, UNEVALUATED_PROPERTIES, UNION_TYPE,
            UNIQUE_ITEMS, WRITE_ONLY]
    }

    public static func getKeywords(versionFlag: VersionFlag): List<ValidatorTypeCode> {
        let result = ArrayList<ValidatorTypeCode>()
        let values = getAllValues()
        for (keyword in values) {
            if (keyword.getVersionCode().getVersions().contains(versionFlag)) {
                result.add(keyword)
            }
        }
        return result
    }

    public static func fromValue(value: String): ValidatorTypeCode {
        let values = getAllValues()
        for (constant in values) {
            if (constant.getValue() == value) {
                return constant
            }
        }
        throw IllegalArgumentException(value)
    }
}
// cjlint-ignore -end !G.ERR.01
// cjlint-ignore -end !G.ITF.04
