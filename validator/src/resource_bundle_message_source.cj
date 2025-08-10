package jsonschemavalidator

import std.collection.concurrent.ConcurrentHashMap
import std.collection.forEach

public class ResourceBundleMessageSource <: MessageSource {
    private let resourceBundleMap = ConcurrentHashMap<String, String>(
        [
            ("additionalItems",
                "{0}: index '{1}' is not defined in the schema and the schema does not allow additional items"),
            ("contains.max", "{0}: must contain at most {1} element(s) that passes these validations: {2}"),
            ("contains.min", "{0}: must contain at least {1} element(s) that passes these validations: {2}"),
            ("format.date", "{0}: does not match the {1} pattern must be a valid RFC 3339 full-date"),
            ("format.date-time", "{0}: does not match the {1} pattern must be a valid RFC 3339 date-time"),
            ("format.duration", "{0}: does not match the {1} pattern must be a valid ISO 8601 duration"),
            ("format.email", "{0}: does not match the {1} pattern must be a valid RFC 5321 Mailbox"),
            ("format.ipv4", "{0}: does not match the {1} pattern must be a valid RFC 2673 IP address"),
            ("format.ipv6", "{0}: does not match the {1} pattern must be a valid RFC 4291 IP address"),
            ("format.idn-email", "{0}: does not match the {1} pattern must be a valid RFC 6531 Mailbox"),
            ("format.idn-hostname",
                "{0}: does not match the {1} pattern must be a valid RFC 5890 internationalized hostname"),
            ("format.iri", "{0}: does not match the {1} pattern must be a valid RFC 3987 IRI"),
            ("format.iri-reference", "{0}: does not match the {1} pattern must be a valid RFC 3987 IRI-reference"),
            ("format.uri", "{0}: does not match the {1} pattern must be a valid RFC 3986 URI"),
            ("format.uri-reference", "{0}: does not match the {1} pattern must be a valid RFC 3986 URI-reference"),
            ("format.uri-template", "{0}: does not match the {1} pattern must be a valid RFC 6570 URI Template"),
            ("format.uuid", "{0}: does not match the {1} pattern must be a valid RFC 4122 UUID"),
            ("format.regex", "{0}: does not match the {1} pattern must be a valid ECMA-262 regular expression"),
            ("format.time", "{0}: does not match the {1} pattern must be a valid RFC 3339 time"),
            ("format.hostname", "{0}: does not match the {1} pattern must be a valid RFC 1123 host name"),
            ("format.json-pointer", "{0}: does not match the {1} pattern must be a valid RFC 6901 JSON Pointer"),
            ("format.relative-json-pointer",
                "{0}: does not match the {1} pattern must be a valid IETF Relative JSON Pointer"),
            ("format.unknown", "{0}: has an unknown format '{1}'"),
            ("minContainsVsMaxContains", "{0}: minContains must less than or equal to maxContains in {1}"),
            ("oneOf.indexes", "{0}: must be valid to one and only one schema, but {1} are valid with indexes '{2}'"),
            (ValidatorTypeCodeValues.REF, "{0}: has an error with 'refs'"),
            (ValidatorTypeCodeValues.ADDITIONAL_PROPERTIES,
                "{0}: property '{1}' is not defined in the schema and the schema does not allow additional properties"),
            (ValidatorTypeCodeValues.ALL_OF, "{0}: must be valid to all the schemas {1}"),
            (ValidatorTypeCodeValues.ANY_OF, "{0}: must be valid to any of the schemas {1}"),
            (ValidatorTypeCodeValues.CONST, "{0}: must be the constant value '{1}'"),
            (ValidatorTypeCodeValues.CONTAINS, "{0}: does not contain an element that passes these validations: {2}"),
            (ValidatorTypeCodeValues.DEPENDENCIES, "{0}: has an error with dependencies {1}"),
            (ValidatorTypeCodeValues.DEPENDENT_REQUIRED,
                "{0}: has a missing property '{1}' which is dependent required because '{2}' is present"),
            (ValidatorTypeCodeValues.DEPENDENT_SCHEMAS, "{0}: has an error with dependentSchemas {1}"),
            (ValidatorTypeCodeValues.ENUM, "{0}: does not have a value in the enumeration {1}"),
            (ValidatorTypeCodeValues.EXCLUSIVE_MAXIMUM, "{0}: must have an exclusive maximum value of {1}"),
            (ValidatorTypeCodeValues.EXCLUSIVE_MINIMUM, "{0}: must have an exclusive minimum value of {1}"),
            (ValidatorTypeCodeValues.FALSE, "{0}: schema for '{1}' is false"),
            (ValidatorTypeCodeValues.FORMAT, "{0}: does not match the {1} pattern {2}"),
            (ValidatorTypeCodeValues.ID, "{0}: '{1}' is not a valid {2}"),
            (ValidatorTypeCodeValues.ITEMS,
                "{0}: index '{1}' is not defined in the schema and the schema does not allow additional items"),
            (ValidatorTypeCodeValues.MAX_CONTAINS, "{0}: must be a non-negative integer in {1}"),
            (ValidatorTypeCodeValues.MAX_ITEMS, "{0}: must have at most {1} items but found {2}"),
            (ValidatorTypeCodeValues.MAX_LENGTH, "{0}: must be at most {1} characters long"),
            (ValidatorTypeCodeValues.MAX_PROPERTIES, "{0}: must have at most {1} properties"),
            (ValidatorTypeCodeValues.MAXIMUM, "{0}: must have a maximum value of {1}"),
            (ValidatorTypeCodeValues.MIN_CONTAINS, "{0}: must be a non-negative integer in {1}"),
            (ValidatorTypeCodeValues.MIN_ITEMS, "{0}: must have at least {1} items but found {2}"),
            (ValidatorTypeCodeValues.MIN_LENGTH, "{0}: must be at least {1} characters long"),
            (ValidatorTypeCodeValues.MIN_PROPERTIES, "{0}: must have at least {1} properties"),
            (ValidatorTypeCodeValues.MINIMUM, "{0}: must have a minimum value of {1}"),
            (ValidatorTypeCodeValues.MULTIPLE_OF, "{0}: must be multiple of {1}"),
            (ValidatorTypeCodeValues.NOT, "{0}: must not be valid to the schema {1}"),
            (ValidatorTypeCodeValues.NOT_ALLOWED, "{0}: property '{1}' is not allowed but it is in the data"),
            (ValidatorTypeCodeValues.ONE_OF, "{0}: must be valid to one and only one schema, but {1} are valid"),
            (ValidatorTypeCodeValues.PATTERN, "{0}: does not match the regex pattern {1}"),
            (ValidatorTypeCodeValues.PATTERN_PROPERTIES, "{0}: has some error with 'pattern properties'"),
            (ValidatorTypeCodeValues.PREFIX_ITEMS, "{0}: no validator found at this index"),
            (ValidatorTypeCodeValues.PROPERTIES, "{0}: has an error with properties'"),
            (ValidatorTypeCodeValues.PROPERTY_NAMES, "{0}: property '{1}' name is not valid: {2}"),
            (ValidatorTypeCodeValues.READ_ONLY, "{0}: is a readonly field, it cannot be changed"),
            (ValidatorTypeCodeValues.REQUIRED, "{0}: required property '{1}' not found"),
            (ValidatorTypeCodeValues.TYPE, "{0}: {1} found, {2} expected"),
            (ValidatorTypeCodeValues.UNEVALUATED_ITEMS,
                "{0}: index '{1}' is not evaluated and the schema does not allow unevaluated items"),
            (ValidatorTypeCodeValues.UNEVALUATED_PROPERTIES,
                "{0}: property '{1}' is not evaluated and the schema does not allow unevaluated properties"),
            (ValidatorTypeCodeValues.UNION_TYPE, "{0}: {1} found, {2} expected"),
            (ValidatorTypeCodeValues.UNIQUE_ITEMS, "{0}: must have only unique items in the array"),
            (ValidatorTypeCodeValues.WRITE_ONLY, "{0}: is a write-only field, it cannot appear in the data"),
            (ValidatorTypeCodeValues.CONTENT_ENCODING, "{0}: does not match content encoding {1}"),
            (ValidatorTypeCodeValues.CONTENT_MEDIA_TYPE, "{0}: is not a content media type {1}")
        ]
    )

    public func getMessage(pattern: String, args: ?Array<ToString>): String {
        args ?? return String.empty
        var message = pattern

        if (let Some(args) <- args) {
            for (idx in 0..args.size) {
                message = message.replace("{${idx}}", args[idx].toString())
            }
        }
        message
    }

    // cjlint-ignore -start !G.FUN.02
    public func getMessage(key: ?String, defaultMessage: ?() -> String, args: ?Array<ToString>): String {
        // cjlint-ignore -end !G.FUN.02

        if (let Some(key) <- key) {
            var message = resourceBundleMap[key]
            args ?? return message

            if (let Some(args) <- args) {
                for (idx in 0..args.size) {
                    message = message.replace("{${idx}}", args[idx].toString())
                }
            }
            return message
        }
        defaultMessage?() ?? String.empty
    }
}
