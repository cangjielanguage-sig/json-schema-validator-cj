# JSON Schema Validator — Documentation And User Guide

## Table of Contents

- [Introduction](#introduction)
- [Key Features](#key-features)
  - [Supported Specifications](#supported-specifications)
  - [Keywords Supported](#keywords-supported)
- [Dependencies](#dependencies)
- [Tests](#tests)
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

Version 1.0.0 of the validator library has minimal dependencies:

- Cangjie standard library 1.0.0
- Cangjie STDX library version 1.0.0.1

## Tests

This implementation is tested against the [JSON Schema Test Suite](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/tree/master/test). It follows the upstream Java validator’s suite at [networknt/json-schema-validator](https://github.com/networknt/json-schema-validator/tree/master/src/test).
As of August 2025, the total number of successful unit and suite tests is 7,970.
Some tests were adjusted due to differences in Cangjie’s standard date/time handling.
Some tests are skipped due to differences between the Cangjie JSON parser and Jackson (e.g., extremely large numbers unsupported by the Cangjie parser).
Each such case is documented in the corresponding test files listed below.

- [json_schema_suite_draft_4_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_4_test.cj)
- [json_schema_suite_draft_6_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_6_test.cj)
- [json_schema_suite_draft_7_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_7_test.cj)
- [json_schema_suite_draft_2019_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_2019_test.cj)
- [json_schema_suite_draft_2020_test.cj](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/validator/src/json_schema_suite_draft_2020_test.cj)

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
