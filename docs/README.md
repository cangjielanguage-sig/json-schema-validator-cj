# JSON Schema Validator — Documentation And User Guide

## Table of Contents

- [Introduction](#introduction)
- [Key Features](#key-features)
  - [Supported Specifications](#supported-specifications)
  - [Keywords Supported](#keywords-supported)
- [Dependencies](#dependencies)
- [Tests](#tests)
  - [Functionality](#functionality)
- [Benchmarks](#benchmarks)
- [Examples](#examples)
- [Getting Started](#getting-started)
- [Architecture Overview](#architecture-overview)
- [API](#api)

## Introduction

This user guide provides a high‑level overview of the JSON Schema Validator library, including its capabilities, architecture, and links to detailed API documentation and runnable examples.

The JSON Schema Validator validates JSON documents against JSON Schema specifications. It targets robust conformance, clear diagnostics, and predictable performance for production systems.

This is a Cangjie implementation of the [JSON Schema Core](https://json-schema.org/specification), supporting Drafts 4, 6, 7, 2019‑09, and 2020‑12.

## Key Features

- Standards‑driven validation of JSON documents against JSON Schema specifications
- Multiple draft support via configurable version flags
- Flexible schema loading: by schema location (with mapping and loading), from in‑memory strings, or from parsed JSON values
- Configurable validation behavior and format assertions via execution context and validator configuration
- Clear validation diagnostics through structured validation messages

### Supported Specifications

The validator supports multiple JSON Schema drafts. The current implementation supports the following drafts:

- Draft 4
- Draft 6
- Draft 7
- Draft 2019-09
- Draft 2020-12

Select the desired version at runtime using version flags. See the version matrix and usage details in:

- [API Reference: VersionFlag](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/version-flag.md)

### Keywords Supported

| Keyword                    | Draft 4 | Draft 6 | Draft 7 | Draft 2019-09 | Draft 2020-12 |
|:---------------------------|:-------:|:-------:|:-------:|:-------------:|:-------------:|
| $anchor                    | ✗ | ✗ | ✗ | ✓ | ✓ |
| $defs                      | ✗ | ✗ | ✗ | ✓ | ✓ |
| $dynamicAnchor             | ✗ | ✗ | ✗ | ✗ | ✓ |
| $dynamicRef                | ✗ | ✗ | ✗ | ✗ | ✓ |
| $id                        | ✓ | ✓ | ✓ | ✓ | ✓ |
| $recursiveAnchor           | ✗ | ✗ | ✗ | ✓ | ✗ |
| $recursiveRef              | ✗ | ✗ | ✗ | ✓ | ✗ |
| $ref                       | ✓ | ✓ | ✓ | ✓ | ✓ |
| $vocabulary                | ✗ | ✗ | ✗ | ✓ | ✓ |
| additionalItems            | ✓ | ✓ | ✓ | ✓ | ✓ |
| additionalProperties       | ✓ | ✓ | ✓ | ✓ | ✓ |
| allOf                      | ✓ | ✓ | ✓ | ✓ | ✓ |
| anyOf                      | ✓ | ✓ | ✓ | ✓ | ✓ |
| const                      | ✗ | ✓ | ✓ | ✓ | ✓ |
| contains                   | ✗ | ✓ | ✓ | ✓ | ✓ |
| contentEncoding            | ✗ | ✗ | ✓ | ✓ | ✓ |
| contentMediaType           | ✗ | ✗ | ✓ | ✓ | ✓ |
| contentSchema              | ✗ | ✗ | ✗ | ✓ | ✓ |
| definitions                | ✓ | ✓ | ✓ | ✗ | ✗ |
| dependencies               | ✓ | ✓ | ✓ | ✗ | ✗ |
| dependentRequired          | ✗ | ✗ | ✗ | ✓ | ✓ |
| dependentSchemas           | ✗ | ✗ | ✗ | ✓ | ✓ |
| enum                       | ✓ | ✓ | ✓ | ✓ | ✓ |
| exclusiveMaximum (boolean) | ✓ | ✗ | ✗ | ✗ | ✗ |
| exclusiveMaximum (numeric) | ✗ | ✓ | ✓ | ✓ | ✓ |
| exclusiveMinimum (boolean) | ✓ | ✗ | ✗ | ✗ | ✗ |
| exclusiveMinimum (numeric) | ✗ | ✓ | ✓ | ✓ | ✓ |
| if-then-else               | ✗ | ✗ | ✓ | ✓ | ✓ |
| items                      | ✓ | ✓ | ✓ | ✓ | ✓ |
| maxContains                | ✗ | ✗ | ✗ | ✓ | ✓ |
| minContains                | ✗ | ✗ | ✗ | ✓ | ✓ |
| maximum                    | ✓ | ✓ | ✓ | ✓ | ✓ |
| maxItems                   | ✓ | ✓ | ✓ | ✓ | ✓ |
| maxLength                  | ✓ | ✓ | ✓ | ✓ | ✓ |
| maxProperties              | ✓ | ✓ | ✓ | ✓ | ✓ |
| minimum                    | ✓ | ✓ | ✓ | ✓ | ✓ |
| minItems                   | ✓ | ✓ | ✓ | ✓ | ✓ |
| minLength                  | ✓ | ✓ | ✓ | ✓ | ✓ |
| minProperties              | ✓ | ✓ | ✓ | ✓ | ✓ |
| multipleOf                 | ✓ | ✓ | ✓ | ✓ | ✓ |
| not                        | ✓ | ✓ | ✓ | ✓ | ✓ |
| oneOf                      | ✓ | ✓ | ✓ | ✓ | ✓ |
| pattern                    | ✓ | ✓ | ✓ | ✓ | ✓ |
| patternProperties          | ✓ | ✓ | ✓ | ✓ | ✓ |
| prefixItems                | ✗ | ✗ | ✗ | ✗ | ✓ |
| properties                 | ✓ | ✓ | ✓ | ✓ | ✓ |
| propertyNames              | ✗ | ✓ | ✓ | ✓ | ✓ |
| readOnly                   | ✗ | ✗ | ✓ | ✓ | ✓ |
| required                   | ✓ | ✓ | ✓ | ✓ | ✓ |
| type                       | ✓ | ✓ | ✓ | ✓ | ✓ |
| unevaluatedItems           | ✗ | ✗ | ✗ | ✓ | ✓ |
| unevaluatedProperties      | ✗ | ✗ | ✗ | ✓ | ✓ |
| uniqueItems                | ✓ | ✓ | ✓ | ✓ | ✓ |
| writeOnly                  | ✗ | ✗ | ✓ | ✓ | ✓ |

## Dependencies

Version 1.0.5 of the validator library has minimal dependencies:

- Cangjie standard library 1.0.5
- Cangjie STDX library version 1.0.5.1

## Tests

This implementation is tested against the [JSON Schema Test Suite](https://github.com/json-schema-org/JSON-Schema-Test-Suite). As tests are continually added to the suite, these test results may not be current.

### Functionality

The table below shows the results of running the JSON Schema Test Suite against the Cangjie implementation. The notation uses **r** for **required** tests (mandatory compliance tests) and **o** for **optional** tests (tests in the `optional/` subdirectory covering format validation, big numbers, ECMA-262 regex, etc.).

| Implementations | Overall                                      | DRAFT_04                                     | DRAFT_06                                     | DRAFT_07                                      | DRAFT_2019_09                                 | DRAFT_2020_12                                 |
| --------------- | -------------------------------------------- | -------------------------------------------- | -------------------------------------------- | --------------------------------------------- | --------------------------------------------- | --------------------------------------------- |
| json-schema-validator-cj     | pass: r:4817 (100.0%) o:1839 (77.6%)<br>skip: r:0 (0.0%) o:531 (22.4%) | pass: r:610 (100.0%) o:165 (65.7%)<br>skip: r:0 (0.0%) o:86 (34.3%) | pass: r:822 (100.0%) o:232 (73.0%)<br>skip: r:0 (0.0%) o:86 (27.0%) | pass: r:906 (100.0%) o:423 (78.2%)<br>skip: r:0 (0.0%) o:118 (21.8%) | pass: r:1227 (100.0%) o:506 (81.0%)<br>skip: r:0 (0.0%) o:119 (19.0%) | pass: r:1252 (100.0%) o:513 (80.8%)<br>skip: r:0 (0.0%) o:122 (19.2%) |
| NetworkNt 1.5.7               | pass: r:4803 (100.0%) o:2372 (100.0%)<br>fail: r:0 (0.0%) o:0 (0.0%)   | pass: r:610 (100.0%) o:251 (100.0%)<br>fail: r:0 (0.0%) o:0 (0.0%)  | pass: r:822 (100.0%) o:318 (100.0%)<br>fail: r:0 (0.0%) o:0 (0.0%)  | pass: r:906 (100.0%) o:541 (100.0%)<br>fail: r:0 (0.0%) o:0 (0.0%)  | pass: r:1220 (100.0%) o:625 (100.0%)<br>fail: r:0 (0.0%) o:0 (0.0%) | pass: r:1245 (100.0%) o:637 (100.0%)<br>fail: r:0 (0.0%) o:0 (0.0%) |

All **required** tests pass at 100% across every draft. The skipped optional tests are due to Cangjie platform limitations:

| Skipped optional tests                        | Reason                                                                           | Skipped test specs per draft                                  |
| --------------------------------------------- | -------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| `optional/bignum.json`                        | Cangjie JSON parser does not support arbitrary-precision numbers                  | 9                                                             |
| `optional/ecmascript-regex.json`              | Cangjie regex engine does not support ECMA-262 regular expressions                | 74; 75 in Draft 2020-12                                       |
| `optional/format/date-time.json`    | No leap second support; no case-insensitive `T`/`Z` in Cangjie datetime parser   | 3                                                             |
| `optional/format/time.json`         | No leap second support; no case-insensitive `Z` in Cangjie datetime parser       | 7 (Draft 7+)                                                  |
| `optional/format/idn-hostname.json` | Incomplete Unicode support in Cangjie (Hangul, combining marks, bidi)             | 24 (Draft 7); 25 (Draft 2019-09+)                             |
| `optional/format/idn-email.json`    | Incomplete Unicode support in Cangjie (Hangul)                                    | 1 (Draft 7+)                                                  |


The total number of successful unit and suite tests is 8,119.

Each skip is documented in the corresponding test file:

- [json_schema_suite_draft_4_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_4_test.cj)
- [json_schema_suite_draft_6_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_6_test.cj)
- [json_schema_suite_draft_7_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_7_test.cj)
- [json_schema_suite_draft_2019_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_2019_test.cj)
- [json_schema_suite_draft_2020_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_2020_test.cj)

### Comparison with NetworkNt 1.5.7 (Java)

| Draft         | Required tests               |                      | Optional tests               |                     |
| ------------- | ---------------------------- | -------------------- | ---------------------------- | ------------------- |
|               | **json-schema-validator-cj** | **NetworkNt 1.5.7**  | **json-schema-validator-cj** | **NetworkNt 1.5.7** |
| DRAFT_04      | 610/610 (100%)               | 610/610 (100%)       | 165/251 (66%)                | 251/251 (100%)      |
| DRAFT_06      | 822/822 (100%)               | 822/822 (100%)       | 232/318 (73%)                | 318/318 (100%)      |
| DRAFT_07      | 906/906 (100%)               | 906/906 (100%)       | 423/541 (78%)                | 541/541 (100%)      |
| DRAFT_2019_09 | 1227/1227 (100%)             | 1220/1220 (100%)     | 506/625 (81%)                | 625/625 (100%)      |
| DRAFT_2020_12 | 1252/1252 (100%)             | 1245/1245 (100%)     | 513/635 (81%)                | 637/637 (100%)      |

Note: json-schema-validator-cj uses a newer version of the JSON Schema Test Suite, which has more required tests in Draft 2019-09 and 2020-12. The Java 1.5.7 optional test advantage is due to `JoniRegularExpressionFactory` (ECMA-262 regex) and Jackson BigInteger/BigDecimal support, which are not available in the Cangjie runtime.

### Detailed results

#### json-schema-validator-cj

##### Draft_04

| suite                              | pass | fail | total |
| ---------------------------------- | ----:| ----:| -----:|
| additionalItems.json               |   18 |    0 |    18 |
| additionalProperties.json          |   16 |    0 |    16 |
| allOf.json                         |   27 |    0 |    27 |
| anyOf.json                         |   15 |    0 |    15 |
| default.json                       |    7 |    0 |     7 |
| definitions.json                   |    2 |    0 |     2 |
| dependencies.json                  |   29 |    0 |    29 |
| enum.json                          |   45 |    0 |    45 |
| format.json                        |   36 |    0 |    36 |
| infinite-loop-detection.json       |    2 |    0 |     2 |
| items.json                         |   21 |    0 |    21 |
| maxItems.json                      |    4 |    0 |     4 |
| maxLength.json                     |    5 |    0 |     5 |
| maxProperties.json                 |    8 |    0 |     8 |
| maximum.json                       |   14 |    0 |    14 |
| minItems.json                      |    4 |    0 |     4 |
| minLength.json                     |    5 |    0 |     5 |
| minProperties.json                 |    6 |    0 |     6 |
| minimum.json                       |   17 |    0 |    17 |
| multipleOf.json                    |   10 |    0 |    10 |
| not.json                           |   20 |    0 |    20 |
| oneOf.json                         |   23 |    0 |    23 |
| pattern.json                       |    9 |    0 |     9 |
| patternProperties.json             |   18 |    0 |    18 |
| properties.json                    |   24 |    0 |    24 |
| ref.json                           |   45 |    0 |    45 |
| refRemote.json                     |   17 |    0 |    17 |
| required.json                      |   15 |    0 |    15 |
| type.json                          |   79 |    0 |    79 |
| uniqueItems.json                   |   69 |    0 |    69 |
| optional/bignum.json               |    0 |    9 |     9 |
| optional/ecmascript-regex.json     |    0 |   74 |    74 |
| optional/float-overflow.json       |    1 |    0 |     1 |
| optional/id.json                   |    3 |    0 |     3 |
| optional/non-bmp-regex.json        |   12 |    0 |    12 |
| optional/zeroTerminatedFloats.json |    1 |    0 |     1 |
| optional/format/date-time.json     |   22 |    3 |    25 |
| optional/format/email.json         |   15 |    0 |    15 |
| optional/format/hostname.json      |   22 |    0 |    22 |
| optional/format/ipv4.json          |   16 |    0 |    16 |
| optional/format/ipv6.json          |   40 |    0 |    40 |
| optional/format/unknown.json       |    7 |    0 |     7 |
| optional/format/uri.json           |   26 |    0 |    26 |

##### Draft_06

| suite                              | pass | fail | total |
| ---------------------------------- | ----:| ----:| -----:|
| additionalItems.json               |   20 |    0 |    20 |
| additionalProperties.json          |   16 |    0 |    16 |
| allOf.json                         |   30 |    0 |    30 |
| anyOf.json                         |   18 |    0 |    18 |
| boolean_schema.json                |   18 |    0 |    18 |
| const.json                         |   50 |    0 |    50 |
| contains.json                      |   19 |    0 |    19 |
| default.json                       |    7 |    0 |     7 |
| definitions.json                   |    2 |    0 |     2 |
| dependencies.json                  |   36 |    0 |    36 |
| enum.json                          |   45 |    0 |    45 |
| exclusiveMaximum.json              |    4 |    0 |     4 |
| exclusiveMinimum.json              |    4 |    0 |     4 |
| format.json                        |   54 |    0 |    54 |
| infinite-loop-detection.json       |    2 |    0 |     2 |
| items.json                         |   28 |    0 |    28 |
| maxItems.json                      |    6 |    0 |     6 |
| maxLength.json                     |    7 |    0 |     7 |
| maxProperties.json                 |   10 |    0 |    10 |
| maximum.json                       |    8 |    0 |     8 |
| minItems.json                      |    6 |    0 |     6 |
| minLength.json                     |    7 |    0 |     7 |
| minProperties.json                 |    8 |    0 |     8 |
| minimum.json                       |   11 |    0 |    11 |
| multipleOf.json                    |   10 |    0 |    10 |
| not.json                           |   38 |    0 |    38 |
| oneOf.json                         |   27 |    0 |    27 |
| pattern.json                       |    9 |    0 |     9 |
| patternProperties.json             |   23 |    0 |    23 |
| properties.json                    |   28 |    0 |    28 |
| propertyNames.json                 |   13 |    0 |    13 |
| ref.json                           |   70 |    0 |    70 |
| refRemote.json                     |   23 |    0 |    23 |
| required.json                      |   16 |    0 |    16 |
| type.json                          |   80 |    0 |    80 |
| uniqueItems.json                   |   69 |    0 |    69 |
| optional/bignum.json               |    0 |    9 |     9 |
| optional/ecmascript-regex.json     |    0 |   74 |    74 |
| optional/float-overflow.json       |    1 |    0 |     1 |
| optional/id.json                   |    7 |    0 |     7 |
| optional/non-bmp-regex.json        |   12 |    0 |    12 |
| optional/unknownKeyword.json       |    3 |    0 |     3 |
| optional/format/date-time.json     |   22 |    3 |    25 |
| optional/format/email.json         |   15 |    0 |    15 |
| optional/format/hostname.json      |   22 |    0 |    22 |
| optional/format/ipv4.json          |   16 |    0 |    16 |
| optional/format/ipv6.json          |   40 |    0 |    40 |
| optional/format/json-pointer.json  |   38 |    0 |    38 |
| optional/format/unknown.json       |    7 |    0 |     7 |
| optional/format/uri-reference.json |   13 |    0 |    13 |
| optional/format/uri-template.json  |   10 |    0 |    10 |
| optional/format/uri.json           |   26 |    0 |    26 |

##### Draft_07

| suite                                      | pass | fail | total |
| ------------------------------------------ | ----:| ----:| -----:|
| additionalItems.json                       |   20 |    0 |    20 |
| additionalProperties.json                  |   16 |    0 |    16 |
| allOf.json                                 |   30 |    0 |    30 |
| anyOf.json                                 |   18 |    0 |    18 |
| boolean_schema.json                        |   18 |    0 |    18 |
| const.json                                 |   50 |    0 |    50 |
| contains.json                              |   21 |    0 |    21 |
| default.json                               |    7 |    0 |     7 |
| definitions.json                           |    2 |    0 |     2 |
| dependencies.json                          |   36 |    0 |    36 |
| enum.json                                  |   45 |    0 |    45 |
| exclusiveMaximum.json                      |    4 |    0 |     4 |
| exclusiveMinimum.json                      |    4 |    0 |     4 |
| format.json                                |  102 |    0 |   102 |
| if-then-else.json                          |   26 |    0 |    26 |
| infinite-loop-detection.json               |    2 |    0 |     2 |
| items.json                                 |   28 |    0 |    28 |
| maxItems.json                              |    6 |    0 |     6 |
| maxLength.json                             |    7 |    0 |     7 |
| maxProperties.json                         |   10 |    0 |    10 |
| maximum.json                               |    8 |    0 |     8 |
| minItems.json                              |    6 |    0 |     6 |
| minLength.json                             |    7 |    0 |     7 |
| minProperties.json                         |    8 |    0 |     8 |
| minimum.json                               |   11 |    0 |    11 |
| multipleOf.json                            |   10 |    0 |    10 |
| not.json                                   |   38 |    0 |    38 |
| oneOf.json                                 |   27 |    0 |    27 |
| pattern.json                               |    9 |    0 |     9 |
| patternProperties.json                     |   23 |    0 |    23 |
| properties.json                            |   28 |    0 |    28 |
| propertyNames.json                         |   13 |    0 |    13 |
| ref.json                                   |   78 |    0 |    78 |
| refRemote.json                             |   23 |    0 |    23 |
| required.json                              |   16 |    0 |    16 |
| type.json                                  |   80 |    0 |    80 |
| uniqueItems.json                           |   69 |    0 |    69 |
| optional/bignum.json                       |    0 |    9 |     9 |
| optional/content.json                      |   10 |    0 |    10 |
| optional/cross-draft.json                  |    2 |    0 |     2 |
| optional/ecmascript-regex.json             |    0 |   74 |    74 |
| optional/float-overflow.json               |    1 |    0 |     1 |
| optional/id.json                           |    7 |    0 |     7 |
| optional/non-bmp-regex.json                |   12 |    0 |    12 |
| optional/unknownKeyword.json               |    3 |    0 |     3 |
| optional/format/date-time.json             |   22 |    3 |    25 |
| optional/format/date.json                  |   47 |    0 |    47 |
| optional/format/email.json                 |   15 |    0 |    15 |
| optional/format/hostname.json              |   22 |    0 |    22 |
| optional/format/idn-email.json             |    9 |    1 |    10 |
| optional/format/idn-hostname.json          |   31 |   24 |    55 |
| optional/format/ipv4.json                  |   16 |    0 |    16 |
| optional/format/ipv6.json                  |   40 |    0 |    40 |
| optional/format/iri-reference.json         |   13 |    0 |    13 |
| optional/format/iri.json                   |   15 |    0 |    15 |
| optional/format/json-pointer.json          |   38 |    0 |    38 |
| optional/format/regex.json                 |    8 |    0 |     8 |
| optional/format/relative-json-pointer.json |   18 |    0 |    18 |
| optional/format/time.json                  |   38 |    7 |    45 |
| optional/format/unknown.json               |    7 |    0 |     7 |
| optional/format/uri-reference.json         |   13 |    0 |    13 |
| optional/format/uri-template.json          |   10 |    0 |    10 |
| optional/format/uri.json                   |   26 |    0 |    26 |

##### Draft_2019_09

| suite                                      | pass | fail | total |
| ------------------------------------------ | ----:| ----:| -----:|
| additionalItems.json                       |   20 |    0 |    20 |
| additionalProperties.json                  |   16 |    0 |    16 |
| allOf.json                                 |   30 |    0 |    30 |
| anchor.json                                |   11 |    0 |    11 |
| anyOf.json                                 |   18 |    0 |    18 |
| boolean_schema.json                        |   18 |    0 |    18 |
| const.json                                 |   50 |    0 |    50 |
| contains.json                              |   21 |    0 |    21 |
| content.json                               |   18 |    0 |    18 |
| default.json                               |    7 |    0 |     7 |
| defs.json                                  |    2 |    0 |     2 |
| dependentRequired.json                     |   20 |    0 |    20 |
| dependentSchemas.json                      |   20 |    0 |    20 |
| enum.json                                  |   45 |    0 |    45 |
| exclusiveMaximum.json                      |    4 |    0 |     4 |
| exclusiveMinimum.json                      |    4 |    0 |     4 |
| format.json                                |  114 |    0 |   114 |
| id.json                                    |   13 |    0 |    13 |
| if-then-else.json                          |   26 |    0 |    26 |
| infinite-loop-detection.json               |    2 |    0 |     2 |
| items.json                                 |   28 |    0 |    28 |
| maxContains.json                           |   12 |    0 |    12 |
| maxItems.json                              |    6 |    0 |     6 |
| maxLength.json                             |    7 |    0 |     7 |
| maxProperties.json                         |   10 |    0 |    10 |
| maximum.json                               |    8 |    0 |     8 |
| minContains.json                           |   28 |    0 |    28 |
| minItems.json                              |    6 |    0 |     6 |
| minLength.json                             |    7 |    0 |     7 |
| minProperties.json                         |    8 |    0 |     8 |
| minimum.json                               |   11 |    0 |    11 |
| multipleOf.json                            |   10 |    0 |    10 |
| not.json                                   |   40 |    0 |    40 |
| oneOf.json                                 |   27 |    0 |    27 |
| pattern.json                               |    9 |    0 |     9 |
| patternProperties.json                     |   23 |    0 |    23 |
| properties.json                            |   28 |    0 |    28 |
| propertyNames.json                         |   13 |    0 |    13 |
| recursiveRef.json                          |   34 |    0 |    34 |
| ref.json                                   |   78 |    0 |    78 |
| refRemote.json                             |   31 |    0 |    31 |
| required.json                              |   16 |    0 |    16 |
| type.json                                  |   80 |    0 |    80 |
| unevaluatedItems.json                      |   55 |    0 |    55 |
| unevaluatedProperties.json                 |  119 |    0 |   119 |
| uniqueItems.json                           |   69 |    0 |    69 |
| vocabulary.json                            |    5 |    0 |     5 |
| optional/anchor.json                       |    4 |    0 |     4 |
| optional/bignum.json                       |    0 |    9 |     9 |
| optional/cross-draft.json                  |    3 |    0 |     3 |
| optional/dependencies-compatibility.json   |   36 |    0 |    36 |
| optional/ecmascript-regex.json             |    0 |   74 |    74 |
| optional/float-overflow.json               |    1 |    0 |     1 |
| optional/id.json                           |    3 |    0 |     3 |
| optional/no-schema.json                    |    3 |    0 |     3 |
| optional/non-bmp-regex.json                |   12 |    0 |    12 |
| optional/refOfUnknownKeyword.json          |    6 |    0 |     6 |
| optional/unknownKeyword.json               |    3 |    0 |     3 |
| optional/format/date-time.json             |   22 |    3 |    25 |
| optional/format/date.json                  |   47 |    0 |    47 |
| optional/format/duration.json              |   25 |    0 |    25 |
| optional/format/email.json                 |   15 |    0 |    15 |
| optional/format/hostname.json              |   23 |    0 |    23 |
| optional/format/idn-email.json             |    9 |    1 |    10 |
| optional/format/idn-hostname.json          |   31 |   25 |    56 |
| optional/format/ipv4.json                  |   16 |    0 |    16 |
| optional/format/ipv6.json                  |   40 |    0 |    40 |
| optional/format/iri-reference.json         |   13 |    0 |    13 |
| optional/format/iri.json                   |   15 |    0 |    15 |
| optional/format/json-pointer.json          |   38 |    0 |    38 |
| optional/format/regex.json                 |    8 |    0 |     8 |
| optional/format/relative-json-pointer.json |   18 |    0 |    18 |
| optional/format/time.json                  |   38 |    7 |    45 |
| optional/format/unknown.json               |    7 |    0 |     7 |
| optional/format/uri-reference.json         |   13 |    0 |    13 |
| optional/format/uri-template.json          |   10 |    0 |    10 |
| optional/format/uri.json                   |   26 |    0 |    26 |
| optional/format/uuid.json                  |   21 |    0 |    21 |

##### Draft_2020_12

| suite                                      | pass | fail | total |
| ------------------------------------------ | ----:| ----:| -----:|
| additionalProperties.json                  |   16 |    0 |    16 |
| allOf.json                                 |   30 |    0 |    30 |
| anchor.json                                |   11 |    0 |    11 |
| anyOf.json                                 |   18 |    0 |    18 |
| boolean_schema.json                        |   18 |    0 |    18 |
| const.json                                 |   50 |    0 |    50 |
| contains.json                              |   21 |    0 |    21 |
| content.json                               |   18 |    0 |    18 |
| default.json                               |    7 |    0 |     7 |
| defs.json                                  |    2 |    0 |     2 |
| dependentRequired.json                     |   20 |    0 |    20 |
| dependentSchemas.json                      |   20 |    0 |    20 |
| dynamicRef.json                            |   40 |    0 |    40 |
| enum.json                                  |   45 |    0 |    45 |
| exclusiveMaximum.json                      |    4 |    0 |     4 |
| exclusiveMinimum.json                      |    4 |    0 |     4 |
| format.json                                |  133 |    0 |   133 |
| id.json                                    |   13 |    0 |    13 |
| if-then-else.json                          |   26 |    0 |    26 |
| infinite-loop-detection.json               |    2 |    0 |     2 |
| items.json                                 |   29 |    0 |    29 |
| maxContains.json                           |   12 |    0 |    12 |
| maxItems.json                              |    6 |    0 |     6 |
| maxLength.json                             |    7 |    0 |     7 |
| maxProperties.json                         |   10 |    0 |    10 |
| maximum.json                               |    8 |    0 |     8 |
| minContains.json                           |   28 |    0 |    28 |
| minItems.json                              |    6 |    0 |     6 |
| minLength.json                             |    7 |    0 |     7 |
| minProperties.json                         |    8 |    0 |     8 |
| minimum.json                               |   11 |    0 |    11 |
| multipleOf.json                            |   10 |    0 |    10 |
| not.json                                   |   40 |    0 |    40 |
| oneOf.json                                 |   27 |    0 |    27 |
| pattern.json                               |    9 |    0 |     9 |
| patternProperties.json                     |   23 |    0 |    23 |
| prefixItems.json                           |   11 |    0 |    11 |
| properties.json                            |   28 |    0 |    28 |
| propertyNames.json                         |   10 |    0 |    10 |
| ref.json                                   |   78 |    0 |    78 |
| refRemote.json                             |   31 |    0 |    31 |
| required.json                              |   16 |    0 |    16 |
| type.json                                  |   80 |    0 |    80 |
| unevaluatedItems.json                      |   66 |    0 |    66 |
| unevaluatedProperties.json                 |  119 |    0 |   119 |
| uniqueItems.json                           |   69 |    0 |    69 |
| vocabulary.json                            |    5 |    0 |     5 |
| optional/anchor.json                       |    4 |    0 |     4 |
| optional/bignum.json                       |    0 |    9 |     9 |
| optional/cross-draft.json                  |    1 |    0 |     1 |
| optional/dependencies-compatibility.json   |   36 |    0 |    36 |
| optional/ecmascript-regex.json             |    0 |   75 |    75 |
| optional/float-overflow.json               |    1 |    0 |     1 |
| optional/format-assertion.json             |    2 |    2 |     4 |
| optional/id.json                           |    3 |    0 |     3 |
| optional/no-schema.json                    |    3 |    0 |     3 |
| optional/non-bmp-regex.json                |   12 |    0 |    12 |
| optional/refOfUnknownKeyword.json          |    6 |    0 |     6 |
| optional/unknownKeyword.json               |    3 |    0 |     3 |
| optional/format/date-time.json             |   22 |    3 |    25 |
| optional/format/date.json                  |   47 |    0 |    47 |
| optional/format/duration.json              |   25 |    0 |    25 |
| optional/format/email.json                 |   22 |    0 |    22 |
| optional/format/hostname.json              |   23 |    0 |    23 |
| optional/format/idn-email.json             |    9 |    1 |    10 |
| optional/format/idn-hostname.json          |   31 |   25 |    56 |
| optional/format/ipv4.json                  |   16 |    0 |    16 |
| optional/format/ipv6.json                  |   40 |    0 |    40 |
| optional/format/iri-reference.json         |   13 |    0 |    13 |
| optional/format/iri.json                   |   15 |    0 |    15 |
| optional/format/json-pointer.json          |   38 |    0 |    38 |
| optional/format/regex.json                 |    8 |    0 |     8 |
| optional/format/relative-json-pointer.json |   18 |    0 |    18 |
| optional/format/time.json                  |   38 |    7 |    45 |
| optional/format/unknown.json               |    7 |    0 |     7 |
| optional/format/uri-reference.json         |   13 |    0 |    13 |
| optional/format/uri-template.json          |   10 |    0 |    10 |
| optional/format/uri.json                   |   26 |    0 |    26 |
| optional/format/uuid.json                  |   21 |    0 |    21 |

## Benchmarks

The validator project is designed with the performance in mind. It provides benchmark projects for measuring performance.
The project includes two benchmark suites:

- Primary benchmarks for the Cangjie implementation
- Java comparison benchmarks to evaluate performance against the original library

Review the detailed description of the benchmark projects:

- [Benchmarks](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/benchmarks/README.md)

## Examples

Validator documentation intentionally contains no code snippets. Cangjie is a new language that evolves quickly. Code snippets injected in the documentation can be outdated. For working, compiled examples, please refer to the example projects linked below.

- [Hello World](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/examples/hello-world/README.md)
  - A minimal example that demonstrates how to use JSON Schema Validator in the Cangjie programming language.
- [Quick Start](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/examples/quick-start/README.md)
  - More advanced than the Hello World example.
    - How to load a schema from a file
    - How to validate a schema that is preloaded into a JsonValue
    - How to use mappers
    - Workaround for several Cangjie HTTP client issues. The Cangjie HTTP client has critical issues; see:
      - [Cangjie: HTTP Client throws TlsException - sslv3 alert handshake failure](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/48)
      - [Cangjie: HTTP Client throws HttpException: Unknown HTTP/2 setting](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/62)

Typical usage involves the following steps:

1. Choose a JSON Schema draft via the version flag
2. Create a schema factory for the chosen draft
3. Load a schema using one of the supported mechanisms:
   - Schema location (recommended), with schema mappers and schema loaders configured
   - In‑memory string containing the schema JSON
   - Parsed JSON value containing the schema JSON
4. Optionally configure validation behavior using validator configuration and an execution context
5. Validate JSON input and inspect structured validation messages

For comprehensive API semantics, consult the API documents:

- [API Reference](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/README.md)

## Getting Started

Before building or running the library and examples, review the prerequisites and step‑by‑step instructions:

- [Build And Test](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/build-and-test.md)

That guide covers required software, building the validator, running tests, generating coverage, and running benchmarks.

## Architecture Overview

For a dedicated, concise architecture guide, see the separate document: [Architecture Guide](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/architecture.md).

## API

The project provides the detailed description of the public API.
- [API Reference](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/docs/api-reference/README.md)
