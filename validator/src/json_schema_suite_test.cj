package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.testmacro.TestBuilder

@TestBuilder
public func buildJsonSchemaSuiteTest(): TestSuite {
    JsonSchemaSuiteTest().initTestSuite()
}

public class JsonSchemaSuiteTest <: AbstractJsonSchemaSuiteTest {
    protected prop name: String {
        get() {
            "JsonSchemaSuiteTest"
        }
    }

    protected prop testParams: Array<TestSuiteParam> {
        get() {
            [
                TestSuiteParam(
                    "Test Suite: Draft 4",
                    VersionFlag.V4,
                    "../test/suite/tests/draft4",
                    skipTests: [
                        SkipFile("optional/format/email.json",
                            [SkipTestCase("validation of e-mail addresses",
                                specs: ["an invalid e-mail address", "dot before local part is not valid",
                                    "dot after local part is not valid",
                                    "two subsequent dots inside local part are not valid"])]),
                        SkipFile("optional/format/ipv4.json",
                            [SkipTestCase("validation of IP addresses",
                                specs: ["an IP address with too many components",
                                    "an IP address with out-of-range values", "an IP address without 4 components",
                                    "an IP address as an integer", "an IP address as an integer (decimal)",
                                    "invalid leading zeroes, as they are treated as octals",
                                    "invalid non-ASCII '২' (a Bengali 2)", "netmask is not a part of ipv4 address"])]),
                        SkipFile("optional/format/date-time.json",
                            [SkipTestCase("validation of date-time strings",
                                specs: ["an invalid date-time past leap second, UTC",
                                    "an invalid date-time with leap second on a wrong minute, UTC",
                                    "an invalid date-time with leap second on a wrong hour, UTC",
                                    "an invalid day in date-time string", "an invalid offset in date-time string",
                                    "an invalid closing Z after time-zone offset", "an invalid date-time string",
                                    "only RFC3339 not all of ISO 8601 are valid", "invalid non-padded month dates",
                                    "invalid non-padded day dates",
                                    "invalid non-ASCII '৪' (a Bengali 4) in date portion",
                                    "invalid non-ASCII '৪' (a Bengali 4) in time portion"])]),
                        SkipFile("optional/format/hostname.json",
                            [SkipTestCase("validation of host names",
                                specs: ["a host name starting with an illegal character",
                                    "a host name containing illegal characters", "a host name with a component too long",
                                    "starts with hyphen", "ends with hyphen", "starts with underscore",
                                    "ends with underscore", "contains underscore", "exceeds maximum label length"])]),
                        SkipFile("optional/format/uri.json",
                            [SkipTestCase("validation of URIs",
                                specs: ["an invalid protocol-relative URI Reference",
                                    "an invalid relative URI Reference", "an invalid URI",
                                    "an invalid URI though valid URI reference", "an invalid URI with spaces",
                                    "an invalid URI with spaces and missing scheme",
                                    "an invalid URI with comma in scheme"])]),
                        SkipFile("optional/id.json",
                            [SkipTestCase("id inside an enum is not a real identifier",
                                specs: ["match $ref to id", "no match on enum or $ref to id"])]),
                        SkipFile("optional/format/ipv6.json", []),
                        SkipFile("ref.json", []),
                        SkipFile("definitions.json", []),
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: ["property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])])
                    ],
                    skipByFiles: [
                        "test/suite/tests/draft4/optional/bignum.json",
                        "test/suite/tests/draft4/optional/ecmascript-regex.json"
                    ]
                ),
                TestSuiteParam(
                    "Test Suite: Draft 6",
                    VersionFlag.V6,
                    "../test/suite/tests/draft6",
                    skipTests: [
                        SkipFile("ref.json", []),
                        SkipFile("definitions.json", []),
                        SkipFile("const.json", [
                            SkipTestCase("const with object",
                                specs: ["same object with different property order is valid"])]),
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: [
                                    "property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])]),
                        SkipFile("type.json", [
                            SkipTestCase("integer type matches integers",
                                specs: [
                                    "a float with zero fractional part is an integer"])])
                    ],
                    skipByFiles: [
                        "test/suite/tests/draft6/optional/bignum.json",
                        "test/suite/tests/draft6/optional/ecmascript-regex.json",
                        // Failed tests
                        "test/suite/tests/draft6/optional/float-overflow.json",
                        "test/suite/tests/draft6/optional/format/date-time.json",
                        "test/suite/tests/draft6/optional/format/email.json",
                        "test/suite/tests/draft6/optional/format/hostname.json",
                        "test/suite/tests/draft6/optional/format/ipv4.json",
                        "test/suite/tests/draft6/optional/format/ipv6.json",
                        "test/suite/tests/draft6/optional/format/json-pointer.json",
                        "test/suite/tests/draft6/optional/format/uri-reference.json",
                        "test/suite/tests/draft6/optional/format/uri-template.json",
                        "test/suite/tests/draft6/optional/format/uri.json"
                    ]
                ),
                TestSuiteParam(
                    "Test Suite: Draft 7",
                    VersionFlag.V7,
                    "../test/suite/tests/draft7",
                    skipTests: [
                        SkipFile("const.json", [
                            SkipTestCase("const with object",
                                specs: ["same object with different property order is valid"])]),
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: [
                                    "property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])]),
                        SkipFile("type.json", [
                            SkipTestCase("integer type matches integers",
                                specs: [
                                    "a float with zero fractional part is an integer"])])
                    ],
                    skipByFiles: [
                        "test/suite/tests/draft7/optional/bignum.json",
                        "test/suite/tests/draft7/optional/ecmascript-regex.json",
                        // Failed tests
                        "test/suite/tests/draft7/optional/float-overflow.json",
                        "test/suite/tests/draft7/optional/format/date-time.json",
                        "test/suite/tests/draft7/optional/format/date.json",
                        "test/suite/tests/draft7/optional/format/email.json",
                        "test/suite/tests/draft7/optional/format/hostname.json",
                        "test/suite/tests/draft7/optional/format/idn-email.json",
                        "test/suite/tests/draft7/optional/format/idn-hostname.json",
                        "test/suite/tests/draft7/optional/format/ipv4.json",
                        "test/suite/tests/draft7/optional/format/ipv6.json",
                        "test/suite/tests/draft7/optional/format/iri-reference.json",
                        "test/suite/tests/draft7/optional/format/iri.json",
                        "test/suite/tests/draft7/optional/format/json-pointer.json",
                        "test/suite/tests/draft7/optional/format/regex.json",
                        "test/suite/tests/draft7/optional/format/relative-json-pointer.json",
                        "test/suite/tests/draft7/optional/format/time.json",
                        "test/suite/tests/draft7/optional/format/uri-reference.json",
                        "test/suite/tests/draft7/optional/format/uri-template.json",
                        "test/suite/tests/draft7/optional/format/uri.json",
                        "test/suite/tests/draft7/ref.json",
                        "test/suite/tests/draft7/definitions.json"
                    ]
                ),
                TestSuiteParam(
                    "Test Suite: Draft 2019-09",
                    VersionFlag.V201909,
                    "../test/suite/tests/draft2019-09",
                    skipTests: [
                        SkipFile("const.json", [
                            SkipTestCase("const with object",
                                specs: ["same object with different property order is valid"])]),
                        SkipFile("unevaluatedProperties.json", [
                            SkipTestCase("unevaluatedProperties schema",
                                specs: ["with invalid unevaluated properties"]),
                            SkipTestCase("unevaluatedProperties with $recursiveRef",
                                specs: [
                                    "with no unevaluated properties",
                                    "with unevaluated properties"]),
                            SkipTestCase("unevaluatedProperties not affected by propertyNames",
                                specs: ["string property is invalid"])]),
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: [
                                    "property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])]),
                        SkipFile("type.json", [
                            SkipTestCase("integer type matches integers",
                                specs: [
                                    "a float with zero fractional part is an integer"])]),
                        SkipFile("vocabulary.json", [
                            SkipTestCase("schema that uses custom metaschema with with no validation vocabulary",
                                specs: [
                                    "no validation: invalid number, but it still validates"])]),
                        SkipFile("recursiveRef.json", [
                            SkipTestCase("multiple dynamic paths to the $recursiveRef keyword",
                                specs: [
                                    "recurse to anyLeafNode - floats are allowed",
                                    "recurse to integerNode - floats are not allowed"]),
                            SkipTestCase("dynamic $recursiveRef destination (not predictable at schema compile time)",
                                specs: [
                                    "numeric node",
                                    "integer node"])]),
                        SkipFile("unevaluatedItems.json", [
                            SkipTestCase("unevaluatedItems with uniform items",
                                specs: ["unevaluatedItems doesn't apply"]),
                            SkipTestCase("unevaluatedItems with tuple",
                                specs: ["with no unevaluated items"]),
                            SkipTestCase("unevaluatedItems with nested items",
                                specs: ["with no additional items"]),
                            SkipTestCase("unevaluatedItems with nested items and additionalItems",
                                specs: ["with no additional items"]),
                            SkipTestCase("unevaluatedItems with $ref",
                                specs: ["with no unevaluated items"]),
                            SkipTestCase("unevaluatedItems with $recursiveRef",
                                specs: [
                                    "with no unevaluated items",
                                    "with unevaluated items"]),
                            SkipTestCase("item is evaluated in an uncle schema to unevaluatedItems",
                                specs: ["no extra items"]),
                            SkipTestCase("unevaluatedItems can see annotations from if without then and else",
                                specs: ["valid in case if is evaluated"])]),
                        SkipFile("minContains.json", [
                            SkipTestCase("minContains=2 with contains with a decimal value",
                                specs: [
                                    "one element matches, invalid minContains"])]),
                        SkipFile("maxContains.json", [
                            SkipTestCase("maxContains without contains is ignored",
                                specs: [
                                    "one item valid against lone maxContains",
                                    "two items still valid against lone maxContains"]),
                            SkipTestCase("maxContains with contains, value with a decimal",
                                specs: [
                                    "one element matches, valid maxContains"]),
                            SkipTestCase("maxContains with contains",
                                specs: [
                                    "all elements match, valid maxContains",
                                    "some elements match, valid maxContains"])])
                    ],
                    skipByFiles: [
                        "test/suite/tests/draft2019-09/optional/bignum.json",
                        "test/suite/tests/draft2019-09/optional/ecmascript-regex.json",
                        // Failed tests
                        "test/suite/tests/draft2019-09/dependentSchemas.json",
                        "test/suite/tests/draft2019-09/optional/anchor.json",
                        "test/suite/tests/draft2019-09/optional/float-overflow.json",
                        "test/suite/tests/draft2019-09/optional/format/date-time.json",
                        "test/suite/tests/draft2019-09/optional/format/date.json",
                        "test/suite/tests/draft2019-09/optional/format/duration.json",
                        "test/suite/tests/draft2019-09/optional/format/email.json",
                        "test/suite/tests/draft2019-09/optional/format/hostname.json",
                        "test/suite/tests/draft2019-09/optional/format/idn-email.json",
                        "test/suite/tests/draft2019-09/optional/format/idn-hostname.json",
                        "test/suite/tests/draft2019-09/optional/format/ipv4.json",
                        "test/suite/tests/draft2019-09/optional/format/ipv6.json",
                        "test/suite/tests/draft2019-09/optional/format/iri-reference.json",
                        "test/suite/tests/draft2019-09/optional/format/iri.json",
                        "test/suite/tests/draft2019-09/optional/format/json-pointer.json",
                        "test/suite/tests/draft2019-09/optional/format/regex.json",
                        "test/suite/tests/draft2019-09/optional/format/relative-json-pointer.json",
                        "test/suite/tests/draft2019-09/optional/format/time.json",
                        "test/suite/tests/draft2019-09/optional/format/uri-reference.json",
                        "test/suite/tests/draft2019-09/optional/format/uri-template.json",
                        "test/suite/tests/draft2019-09/optional/format/uri.json",
                        "test/suite/tests/draft2019-09/optional/format/uuid.json",
                        "test/suite/tests/draft2019-09/ref.json",
                        "test/suite/tests/draft2019-09/anchor.json",
                        "test/suite/tests/draft2019-09/refRemote.json"
                    ]
                ),
                TestSuiteParam(
                    "Test Suite: Draft 2020-12",
                    VersionFlag.V202012,
                    "../test/suite/tests/draft2020-12",
                    skipTests: [
                        SkipFile("const.json", [
                            SkipTestCase("const with object",
                                specs: ["same object with different property order is valid"])]),
                        SkipFile("unevaluatedProperties.json", [
                            SkipTestCase("unevaluatedProperties schema",
                                specs: ["with invalid unevaluated properties"]),
                            SkipTestCase("unevaluatedProperties with $dynamicRef",
                                specs: [
                                    "with no unevaluated properties",
                                    "with unevaluated properties"]),
                            SkipTestCase("unevaluatedProperties not affected by propertyNames",
                                specs: ["string property is invalid"])]),
                        SkipFile("uniqueItems.json", [
                            SkipTestCase("uniqueItems validation",
                                specs: [
                                    "property order of array of objects is ignored",
                                    "objects are non-unique despite key order"])]),
                        SkipFile("type.json", [
                            SkipTestCase("integer type matches integers",
                                specs: [
                                    "a float with zero fractional part is an integer"])]),
                        SkipFile("vocabulary.json", [
                            SkipTestCase("schema that uses custom metaschema with with no validation vocabulary",
                                specs: [
                                    "no validation: invalid number, but it still validates"])]),
                        SkipFile("minContains.json", [
                            SkipTestCase("minContains=2 with contains with a decimal value",
                                specs: [
                                    "one element matches, invalid minContains"])]),
                        SkipFile("maxContains.json", [
                            SkipTestCase("maxContains without contains is ignored",
                                specs: [
                                    "one item valid against lone maxContains",
                                    "two items still valid against lone maxContains"]),
                            SkipTestCase("maxContains with contains, value with a decimal",
                                specs: [
                                    "one element matches, valid maxContains"]),
                            SkipTestCase("maxContains with contains",
                                specs: [
                                    "all elements match, valid maxContains",
                                    "some elements match, valid maxContains"])]),
                        SkipFile("unevaluatedItems.json", [
                            SkipTestCase("unevaluatedItems with tuple",
                                specs: ["with no unevaluated items"]),
                            SkipTestCase("unevaluatedItems with nested prefixItems and items",
                                specs: ["with no additional items"]),
                            SkipTestCase("unevaluatedItems with $ref",
                                specs: ["with no unevaluated items"]),
                            SkipTestCase("unevaluatedItems with $dynamicRef",
                                specs: [
                                    "with no unevaluated items",
                                    "with unevaluated items"]),
                            SkipTestCase("item is evaluated in an uncle schema to unevaluatedItems",
                                specs: ["no extra items"]),
                            SkipTestCase("unevaluatedItems can see annotations from if without then and else",
                                specs: ["valid in case if is evaluated"])]),
                        SkipFile("refRemote.json", [
                            SkipTestCase("base URI change - change folder",
                                specs: [
                                    "number is valid",
                                    "string is invalid"]),
                            SkipTestCase("base URI change - change folder in subschema",
                                specs: [
                                    "number is valid",
                                    "string is invalid"]),
                            SkipTestCase("remote HTTP ref with nested absolute ref",
                                specs: [
                                    "number is invalid",
                                    "string is valid"])])
                    ],
                    skipByFiles: [
                        "test/suite/tests/draft2020-12/optional/bignum.json",
                        "test/suite/tests/draft2020-12/optional/ecmascript-regex.json",
                        // Failed tests
                        "test/suite/tests/draft2020-12/anchor.json",
                        "test/suite/tests/draft2020-12/defs.json",
                        "test/suite/tests/draft2020-12/dynamicRef.json",
                        "test/suite/tests/draft2020-12/ref.json",
                        "test/suite/tests/draft2020-12/dependentSchemas.json",
                        "test/suite/tests/draft2020-12/optional/anchor.json",
                        "test/suite/tests/draft2020-12/optional/float-overflow.json",
                        "test/suite/tests/draft2020-12/optional/format/date-time.json",
                        "test/suite/tests/draft2020-12/optional/format/date.json",
                        "test/suite/tests/draft2020-12/optional/format/duration.json",
                        "test/suite/tests/draft2020-12/optional/format/email.json",
                        "test/suite/tests/draft2020-12/optional/format/hostname.json",
                        "test/suite/tests/draft2020-12/optional/format/idn-email.json",
                        "test/suite/tests/draft2020-12/optional/format/idn-hostname.json",
                        "test/suite/tests/draft2020-12/optional/format/ipv4.json",
                        "test/suite/tests/draft2020-12/optional/format/ipv6.json",
                        "test/suite/tests/draft2020-12/optional/format/iri-reference.json",
                        "test/suite/tests/draft2020-12/optional/format/iri.json",
                        "test/suite/tests/draft2020-12/optional/format/json-pointer.json",
                        "test/suite/tests/draft2020-12/optional/format/regex.json",
                        "test/suite/tests/draft2020-12/optional/format/relative-json-pointer.json",
                        "test/suite/tests/draft2020-12/optional/format/time.json",
                        "test/suite/tests/draft2020-12/optional/format/uri-reference.json",
                        "test/suite/tests/draft2020-12/optional/format/uri-template.json",
                        "test/suite/tests/draft2020-12/optional/format/uri.json",
                        "test/suite/tests/draft2020-12/optional/format/uuid.json",
                        "test/suite/tests/draft2020-12/optional/format-assertion.json"
                    ]
                )
            ]
        }
    }
}
