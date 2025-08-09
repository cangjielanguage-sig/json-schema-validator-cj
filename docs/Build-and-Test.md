# JSON Schema Validator - Building and Testing Instructions

## Table of Contents

- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Building the Library](#building-the-library)
- [Running Tests](#running-tests)
- [Test Coverage](#test-coverage)
- [Running Benchmarks](#running-benchmarks)
  - [Cangjie Benchmarks](#cangjie-benchmarks)
  - [Java Benchmarks](#java-benchmarks)
- [Running Examples](#running-examples)
  - [Hello World Application](#hello-world-application)
  - [Quick Start Application](#quick-start-application)

## Prerequisites

The JSON Schema Validator project uses
- The native Cangjie package manager (cjpm) for build, test, and running benchmark project
- Gradle for running Java benchmark projects

**Note:** The process of installing and configuring Cangjie, Java, and OpenSSL is outside the scope of this document. Please refer to the official documentation for detailed installation instructions.

The following applications need to be installed prior to building and testing the validator.

### Required Software 

#### Cangjie SDK

The [Cangjie Home page](https://gitcode.com/Cangjie) contains all links required to find installation packages for your target platform.
This project was created with the following Cangjie versions:
- [Cangjie SDK 1.0.0](https://cangjie-lang.cn/download/1.0.0)

#### Cangjie STDX Library

- [Cangjie STDX 1.0.0.1](https://gitcode.com/Cangjie/cangjie-stdx-bin/releases/v1.0.0.1)

### Optional Software

#### OpenSSL

- Required for HTTPS operations

#### JDK

- Required for running Java benchmarks
- Supported version 11 or 17

## Getting Started

Clone the repository:

```bash
git clone https://gitcode.com/Cangjie-TPC/json-schema-validator-cj.git
```
## Building the Library

Navigate to the validator project directory.

```bash
cd json-schema-validator-cj/validator
```

Build the project using cjpm build command.

```bash
cjpm build
```

The build process will compile the Cangjie source code and create the necessary artifacts for the JSON Schema Validator library.

## Running Tests

Navigate to the validator project directory.

```bash
cd json-schema-validator-cj/validator
```

Run the cjpm test command.

```bash
cjpm test --no-color --show-all-output --no-progress
```

This command will execute all unit tests and all from the test suite and display the total number of test.

## Test Coverage

To generate test coverage reports.

Navigate to the validator project directory.

```bash
cd json-schema-validator-cj/validator
```

Run cjpm test command with additional parameters to collect coverage information.

```bash
cjpm test --coverage --no-color --show-all-output --no-progress
```

Generate HTML coverage report:

```bash
cjcov --html-details --exclude=*_test.cj --output=reports
```

View the coverage report by navigating to the `reports` directory and opening the `index.html` file in your web browser.

## Running Benchmarks

**Note:** You can refer to the separate documentation page about runing benchmarks https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/benchmarks-readme/benchmarks/README.md

### Cangjie Benchmarks

Navigate to the Cangjie benchmarks project.

```bash
cd json-schema-validator-cj/benchmarks/bench-cangjie
```

Run the benchmark.

```bash
cjpm bench
```

The output will contain a table with information about the average validation time for different test scenarios.

### Java Benchmarks

> **Prerequisites:** Ensure JDK 11 or 17 is installed and configured.

Navigate to the Java benchmarks project:

```bash
cd json-schema-validator-cj/benchmarks/bench-java
```

Run the Gradle benchmark:

```bash
./gradlew clean run
```

The output will contain a table with information about the average validation time, allowing you to compare performance between Cangjie and Java implementations.

## Running Examples

### Hello World Application

This example demonstrates basic usage of the JSON Schema Validator.

Navigate to the Hello World project:

```bash
cd json-schema-validator-cj/examples/hello-world
```

Run the application:

```bash
cjpm run
```

This will execute a simple example showing how to validate JSON data against a schema.

### Quick Start Application

This example provides a more comprehensive demonstration of the validator's capabilities.

Navigate to the Quick Start project:

```bash
cd json-schema-validator-cj/examples/quick-start
```

Run the application:

```bash
cjpm run
```

This will execute examples showing various validation scenarios and features of the JSON Schema Validator.

## Troubleshooting

If you encounter any issues during the build or test process:

1. Ensure all prerequisites are properly installed and configured
2. Verify that required Cangjie SDK environment variables are correctly configured using the "envsetup" script.
3. Check that you're using the correct versions as specified in the prerequisites
4. For Java benchmark issues, verify your JDK installation and JAVA_HOME environment variable

For additional help, please refer to the project's issue tracker or documentation.
