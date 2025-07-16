package jsonschemavalidator

import std.collection.HashMap

public class ValidatorTypeCodeValues {
    public static let ADDITIONAL_PROPERTIES: String = "additionalProperties"
    public static let ALL_OF: String = "allOf"
    public static let ANY_OF: String = "anyOf"
    public static let CONST: String = "const"
    public static let CONTAINS: String = "contains"
    public static let CONTENT_ENCODING: String = "contentEncoding"
    public static let CONTENT_MEDIA_TYPE: String = "contentMediaType"
    public static let DEPENDENCIES: String = "dependencies"
    public static let DEPENDENT_REQUIRED: String = "dependentRequired"
    public static let DEPENDENT_SCHEMAS: String = "dependentSchemas"
    public static let DISCRIMINATOR: String = "discriminator"
    public static let DYNAMIC_REF: String = "$dynamicRef"
    public static let ENUM: String = "enum"
    public static let EXCLUSIVE_MAXIMUM: String = "exclusiveMaximum"
    public static let EXCLUSIVE_MINIMUM: String = "exclusiveMinimum"
    public static let FALSE: String = "false"
    public static let FORMAT: String = "format"
    public static let ID: String = "id"
    public static let IF: String = "if"
    public static let THEN: String = "then"
    public static let ELSE: String = "else"
    public static let ITEMS: String = "items"
    public static let ITEMS_202012: String = "items"
    public static let MAX_CONTAINS: String = "maxContains"
    public static let MAX_ITEMS: String = "maxItems"
    public static let MAX_LENGTH: String = "maxLength"
    public static let MAX_PROPERTIES: String = "maxProperties"
    public static let MAXIMUM: String = "maximum"
    public static let MIN_CONTAINS: String = "minContains"
    public static let MIN_ITEMS: String = "minItems"
    public static let MIN_LENGTH: String = "minLength"
    public static let MIN_PROPERTIES: String = "minProperties"
    public static let MINIMUM: String = "minimum"
    public static let MULTIPLE_OF: String = "multipleOf"
    public static let NOT_ALLOWED: String = "notAllowed"
    public static let NOT: String = "not"
    public static let ONE_OF: String = "oneOf"
    public static let PATTERN_PROPERTIES: String = "patternProperties"
    public static let PATTERN: String = "pattern"
    public static let PREFIX_ITEMS: String = "prefixItems"
    public static let PROPERTIES: String = "properties"
    public static let PROPERTY_NAMES: String = "propertyNames"
    public static let READ_ONLY: String = "readOnly"
    public static let RECURSIVE_REF: String = "$recursiveRef"
    public static let REF: String = "$ref"
    public static let REQUIRED: String = "required"
    public static let TRUE: String = "true"
    public static let TYPE: String = "type"
    public static let UNEVALUATED_ITEMS: String = "unevaluatedItems"
    public static let UNEVALUATED_PROPERTIES: String = "unevaluatedProperties"
    public static let UNION_TYPE: String = "unionType"
    public static let UNIQUE_ITEMS: String = "uniqueItems"
    public static let WRITE_ONLY: String = "writeOnly"

    public static let NAME_TO_ERROR_CODE_MAP: HashMap<String, ErrorMessageType> = HashMap<String, ErrorMessageType>(
        [
            (ADDITIONAL_PROPERTIES, DefaultErrorMessageType.of("1001", ADDITIONAL_PROPERTIES)),
            (ALL_OF, DefaultErrorMessageType.of("1002", ALL_OF)),
            (ANY_OF, DefaultErrorMessageType.of("1003", ANY_OF)),
            (CONST, DefaultErrorMessageType.of("1042", CONST)),
            (CONTAINS, DefaultErrorMessageType.of("1043", CONTAINS)),
            (CONTENT_ENCODING, DefaultErrorMessageType.of("1052", CONTENT_ENCODING)),
            (CONTENT_MEDIA_TYPE, DefaultErrorMessageType.of("1053", CONTENT_MEDIA_TYPE)),
            (DEPENDENCIES, DefaultErrorMessageType.of("1007", DEPENDENCIES)),
            (DEPENDENT_REQUIRED, DefaultErrorMessageType.of("1045", DEPENDENT_REQUIRED)),
            (DEPENDENT_SCHEMAS, DefaultErrorMessageType.of("1046", DEPENDENT_SCHEMAS)),
            (DISCRIMINATOR, DefaultErrorMessageType.of("2001", DISCRIMINATOR)),
            (DYNAMIC_REF, DefaultErrorMessageType.of("1051", DYNAMIC_REF)),
            (ENUM, DefaultErrorMessageType.of("1008", ENUM)),
            (EXCLUSIVE_MAXIMUM, DefaultErrorMessageType.of("1038", EXCLUSIVE_MAXIMUM)),
            (EXCLUSIVE_MINIMUM, DefaultErrorMessageType.of("1039", EXCLUSIVE_MINIMUM)),
            (FALSE, DefaultErrorMessageType.of("1041", FALSE)),
            (FORMAT, DefaultErrorMessageType.of("1009", FORMAT)),
            (ID, DefaultErrorMessageType.of("1036", ID)),
            (IF, DefaultErrorMessageType.of("1037", IF)),
            (ITEMS, DefaultErrorMessageType.of("1010", ITEMS)),
            (MAX_CONTAINS, DefaultErrorMessageType.of("1006", MAX_CONTAINS)),
            (MAX_ITEMS, DefaultErrorMessageType.of("1012", MAX_ITEMS)),
            (MAX_LENGTH, DefaultErrorMessageType.of("1013", MAX_LENGTH)),
            (MAX_PROPERTIES, DefaultErrorMessageType.of("1014", MAX_PROPERTIES)),
            (MAXIMUM, DefaultErrorMessageType.of("1011", MAXIMUM)),
            (MIN_CONTAINS, DefaultErrorMessageType.of("1049", MIN_CONTAINS)),
            (MIN_ITEMS, DefaultErrorMessageType.of("1016", MIN_ITEMS)),
            (MIN_LENGTH, DefaultErrorMessageType.of("1017", MIN_LENGTH)),
            (MIN_PROPERTIES, DefaultErrorMessageType.of("1018", MIN_PROPERTIES)),
            (MINIMUM, DefaultErrorMessageType.of("1015", MINIMUM)),
            (MULTIPLE_OF, DefaultErrorMessageType.of("1019", MULTIPLE_OF)),
            (NOT_ALLOWED, DefaultErrorMessageType.of("1033", NOT_ALLOWED)),
            (NOT, DefaultErrorMessageType.of("1020", NOT)),
            (ONE_OF, DefaultErrorMessageType.of("1022", ONE_OF)),
            (PATTERN_PROPERTIES, DefaultErrorMessageType.of("1024", PATTERN_PROPERTIES)),
            (PATTERN, DefaultErrorMessageType.of("1023", PATTERN)),
            (PREFIX_ITEMS, DefaultErrorMessageType.of("1048", PREFIX_ITEMS)),
            (PROPERTIES, DefaultErrorMessageType.of("1025", PROPERTIES)),
            (PROPERTY_NAMES, DefaultErrorMessageType.of("1044", PROPERTY_NAMES)),
            (READ_ONLY, DefaultErrorMessageType.of("1032", READ_ONLY)),
            (RECURSIVE_REF, DefaultErrorMessageType.of("1050", RECURSIVE_REF)),
            (REF, DefaultErrorMessageType.of("1026", REF)),
            (REQUIRED, DefaultErrorMessageType.of("1028", REQUIRED)),
            (TRUE, DefaultErrorMessageType.of("1040", TRUE)),
            (TYPE, DefaultErrorMessageType.of("1029", TYPE)),
            (UNEVALUATED_ITEMS, DefaultErrorMessageType.of("1021", UNEVALUATED_ITEMS)),
            (UNEVALUATED_PROPERTIES, DefaultErrorMessageType.of("1047", UNEVALUATED_PROPERTIES)),
            (UNION_TYPE, DefaultErrorMessageType.of("1030", UNION_TYPE)),
            (UNIQUE_ITEMS, DefaultErrorMessageType.of("1031", UNIQUE_ITEMS)),
            (WRITE_ONLY, DefaultErrorMessageType.of("1027", WRITE_ONLY))
        ]
    )

    public static func getErrorMessageType(name: String): ErrorMessageType {
        return NAME_TO_ERROR_CODE_MAP[name]
    }
}
