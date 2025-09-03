package jsonschemavalidator

import std.collection.HashMap

public class ValidatorTypeCodeValues {
    public static const ADDITIONAL_PROPERTIES = "additionalProperties"
    public static const ALL_OF = "allOf"
    public static const ANY_OF = "anyOf"
    public static const CONST = "const"
    public static const CONTAINS = "contains"
    public static const CONTENT_ENCODING = "contentEncoding"
    public static const CONTENT_MEDIA_TYPE = "contentMediaType"
    public static const DEPENDENCIES = "dependencies"
    public static const DEPENDENT_REQUIRED = "dependentRequired"
    public static const DEPENDENT_SCHEMAS = "dependentSchemas"
    public static const DISCRIMINATOR = "discriminator"
    public static const DYNAMIC_REF = "$dynamicRef"
    public static const ENUM = "enum"
    public static const EXCLUSIVE_MAXIMUM = "exclusiveMaximum"
    public static const EXCLUSIVE_MINIMUM = "exclusiveMinimum"
    public static const FALSE = "false"
    public static const FORMAT = "format"
    public static const ID = "id"
    public static const IF = "if"
    public static const THEN = "then"
    public static const ELSE = "else"
    public static const ITEMS = "items"
    public static const ITEMS_202012 = "items"
    public static const MAX_CONTAINS = "maxContains"
    public static const MAX_ITEMS = "maxItems"
    public static const MAX_LENGTH = "maxLength"
    public static const MAX_PROPERTIES = "maxProperties"
    public static const MAXIMUM = "maximum"
    public static const MIN_CONTAINS = "minContains"
    public static const MIN_ITEMS = "minItems"
    public static const MIN_LENGTH = "minLength"
    public static const MIN_PROPERTIES = "minProperties"
    public static const MINIMUM = "minimum"
    public static const MULTIPLE_OF = "multipleOf"
    public static const NOT_ALLOWED = "notAllowed"
    public static const NOT = "not"
    public static const ONE_OF = "oneOf"
    public static const PATTERN_PROPERTIES = "patternProperties"
    public static const PATTERN = "pattern"
    public static const PREFIX_ITEMS = "prefixItems"
    public static const PROPERTIES = "properties"
    public static const PROPERTY_NAMES = "propertyNames"
    public static const READ_ONLY = "readOnly"
    public static const RECURSIVE_REF = "$recursiveRef"
    public static const REF = "$ref"
    public static const REQUIRED = "required"
    public static const TRUE = "true"
    public static const TYPE = "type"
    public static const UNEVALUATED_ITEMS = "unevaluatedItems"
    public static const UNEVALUATED_PROPERTIES = "unevaluatedProperties"
    public static const UNION_TYPE = "unionType"
    public static const UNIQUE_ITEMS = "uniqueItems"
    public static const WRITE_ONLY = "writeOnly"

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
