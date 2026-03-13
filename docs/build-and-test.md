# JSON Schema Validator: Build and Test Instructions

## Table of Contents

- [Prerequisites](#prerequisites)
  - [Required Software](#required-software)
  - [Optional Software](#optional-software)
- [Getting Started](#getting-started)
- [Building the Validator Library](#building-the-validator-library)
- [Running linter](#running-linter)
- [Running the Validator Library Tests](#running-the-validator-library-tests)
- [Test Coverage](#test-coverage)
- [Running Benchmarks](#running-benchmarks)
  - [Cangjie Benchmarks](#cangjie-benchmarks)
  - [Java Benchmarks](#java-benchmarks)
- [Running Examples](#running-examples)
  - [Hello World Application](#hello-world-application)
  - [Quick Start Application](#quick-start-application)
- [Troubleshooting](#troubleshooting)

## Prerequisites

The JSON Schema Validator project uses

- The native Cangjie package manager (cjpm) for building, testing, and running the Cangjie benchmark project
- JDK and Gradle for running Java benchmark projects
- OpenSSL for running example applications and accessing JSON schemas via HTTPS

**Note:** The process of installing and configuring the Cangjie SDK, the Cangjie STDX library, the JDK, and OpenSSL is outside the scope of this document. Please refer to the official documentation for detailed installation instructions.


### Required Software

The following software must be installed prior to building and testing the validator.

#### Cangjie SDK

The Cangjie homepage provides links to installation packages for your target platform.
This project was created with Cangjie SDK 1.0.5.

- [Cangjie homepage](https://gitcode.com/Cangjie)
- [Cangjie SDK 1.0.5](https://cangjie-lang.cn/download/1.0.5)

#### Cangjie STDX Library

The validator uses the Cangjie STDX library for JSON parsing, TLS, HTTP client operations, and logging. The project was developed and tested with the Cangjie STDX library version 1.0.5.1.

- [Cangjie STDX 1.0.5.1](https://gitcode.com/Cangjie/cangjie-stdx-bin/releases/v1.0.5.1)

### Optional Software

#### JDK

The JDK and Gradle are required to run the Java benchmarks. The project was developed and tested with JDK 11 or 17.

#### OpenSSL

- Required for accessing JSON schemas via HTTPS.
- Required for running example applications that use HTTPS connections.

## Getting Started

Clone the repository:

```bash
$ git clone https://gitcode.com/Cangjie-TPC/json-schema-validator-cj.git
```
## Building the Validator Library

Change to the validator project directory:

```bash
$ cd json-schema-validator-cj/validator
```

Build the project using the `cjpm build` command.

```bash
$ cjpm build
```

The build process will compile the Cangjie source code and create the necessary artifacts for the JSON Schema Validator library.

## Running linter

Change to the validator project directory:

```bash
$ cd json-schema-validator-cj/validator
```

Run the `cjlint` command.

```
cjlint -f src -c "../scripts/cjlint"
```

## Running the Validator Library Tests

Change to the validator project directory:

```bash
$ cd json-schema-validator-cj/validator
```

Run the `cjpm test` command.

```bash
$ cjpm test --no-color --show-all-output --no-progress
```

This command runs all unit tests and the entire test suite and displays the total number of tests.

## Test Coverage

To generate test coverage reports, follow the steps below.

Change to the validator project directory:

```bash
$ cd json-schema-validator-cj/validator
```

Run the `cjpm test` command with additional parameters to collect coverage information.

```bash
$ cjpm test --coverage --no-color --show-all-output --no-progress
```

Generate the HTML coverage report:

```bash
$ cjcov --html-details --exclude="*_test.cj *stdx*" --output=reports
```

View the coverage report by changing to the `reports` directory and opening the `index.html` file in your web browser.

## Running Benchmarks

**Note:** You can refer to a separate [README.md](https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/blob/master/benchmarks/README.md) documentation page about running benchmarks.

### Cangjie Benchmarks

Change to the Cangjie benchmarks project:

```bash
$ cd json-schema-validator-cj/benchmarks/bench-cangjie
```

Run the benchmarks:

```bash
$ mkdir reports
$ cjpm bench --no-color --report-format csv_raw --report-path reports --filter CjBenchmarkTest.schemaValidate*
```

The output will contain a table with information about the average validation time for different schema drafts.

### Java Benchmarks

**Prerequisites:** Ensure JDK 11 or 17 is installed and configured.

Change to the Java benchmarks project:

```bash
$ cd json-schema-validator-cj/benchmarks/bench-java
```

Run the Gradle benchmark:

```bash
$ ./gradlew clean jmh -Dbench.filter=schemaValidate
```

The output will contain a table with information about the average validation time, allowing you to compare performance between Cangjie and Java implementations.

### Cangjie vs Java Comparison

Change to the Java benchmarks directory
```
$ cd json-schema-validator-cj/benchmarks/scripts
```

Run the `./gen-report.sh` script
```
$ ./gen-report.sh
```

## Running Examples

### Hello World Application

This example demonstrates basic usage of the JSON Schema Validator.

Change to the Hello World project:

```bash
$ cd json-schema-validator-cj/examples/hello-world
```

Run the application:

```bash
$ cjpm run
```

This will execute a simple example showing how to validate JSON data against a schema.

### Quick Start Application

This example provides a more comprehensive demonstration of the validator's capabilities.

Change to the Quick Start project:

```bash
$ cd json-schema-validator-cj/examples/quick-start
```

Run the application:

```bash
$ cjpm run
```

This will execute examples showing various validation scenarios and features of the JSON Schema Validator.

## Troubleshooting

If you encounter any issues during the build or test process:

1. Ensure all prerequisites are properly installed and configured.
2. Verify that the required Cangjie SDK environment variables are correctly configured using the `envsetup` script.
3. Check that you are using the correct versions as specified in the prerequisites.
4. For Java benchmark issues, verify your JDK installation and the `JAVA_HOME` environment variable.

For additional help, please refer to the project's issue tracker or documentation.
