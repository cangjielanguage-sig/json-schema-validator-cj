# JSON Schema Validator

## Introduction

This is a Java implementation of the [JSON Schema Core Draft v4, v6, v7, v2019-09 and v2020-12](https://json-schema.org/specification) specification for JSON schema validation. This implementation supports [Customizing Meta-Schemas, Vocabularies, Keywords and Formats](https://github.com/networknt/json-schema-validator/blob/master/doc/custom-meta-schema.md).

The validator supports multiple JSON Schema drafts. The current implementation supports the following drafts:

- Draft 4
- Draft 6
- Draft 7
- Draft 2019-09
- Draft 2020-12

## Project Information

The project uses:

- Cangjie SDK v1.0.0
- STDX library v1.0.0.1

The library has been tested across multiple platforms:
- Linux x86-64
- Windows x86-64
- macOS AArch64
- Linux AArch64

## Project Structure

```
json-schema-validator-cj/
|-- validator/
|   |-- src/                     # Library source code
|   `-- cjpm.toml                # Library project file
|-- examples/
|   |-- hello-world/
|   |   |-- src/                 # Hello World source code
|   |   `-- cjpm.toml            # Hello World project file
|   `-- quick-start/
|       |-- src/                 # Quick Start source code
|       `-- cjpm.toml            # Quick Start project file
|-- benchmarks/
|   |-- bench-cangjie/
|   |   |-- src/                 # Cangjie Benchmarks source code
|   |   `-- cjpm.toml            # Cangjie Benchmarks project file
|   `-- bench-java/
|       |-- src/                 # Java Comparison Benchmarks source code
|       `-- build.gradle         # Java Comparison Benchmarks Gradle configuration
|-- docs/
|   |-- api-reference/
|   |   `-- README.md            # Public API Reference
|   |-- architecture.md          # Architecture Overview
|   |-- build-and-test.md        # Build and Test Instructions
|   `-- README.md                # Documentation And User Guide
`-- test/                        # JSON Schema test suites and resources
```

- Validator library
- Examples
  - [Hello World](./examples/hello-world/README.md) - Minimal demonstration of basic JSON Schema validation
  - [Quick Start](./examples/quick-start/README.md) - Advanced usage including file-based schema loading, mappers, and error handling
- [Benchmarks](./benchmarks/README.md) - Performance testing framework with Cangjie and Java comparison benchmarks
- [Documentation And User Guide](./docs/README.md)
  - [Public API Reference](./docs/api-reference/README.md)
  - [Architecture Overview](./docs/architecture.md)
  - [Build and Test Instructions](./docs/build-and-test.md)
- Comprehensive Test Suite - 8,054 unit tests and test suite cases covering Draft 4, 6, 7, 2019-09, and 2020-12 specifications. Code coverage is 87.7%.
