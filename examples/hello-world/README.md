# Hello World - JSON Schema Validator

A simple example demonstrating the usage of JSON Schema Validator in the Cangjie programming language.

## Description

This example demonstrates basic capabilities of the JSON Schema Validator:

- Creating a schema factory using JSON Schema Draft 2020-12
- Creating a schema from a JSON string with enumeration constraints `[1, 2, 3, 4]`
- Validating correct and incorrect data
    - Validates a correct value `3` - expects successful validation
    - Validates an incorrect value `7` - expects validation error
- Handling validation error messages
    - Print `: does not have a value in the enumeration [1, 2, 3, 4]`

## Project Structure

```
hello-world/
├── src/
│   └── main.cj              # Main program file
├── scripts/                 # Build and run scripts
│   ├── build-test.sh        # Linux/macOS: build and test
│   └── build-test.cmd       # Windows: build and test
├── cjpm.toml                # Project configuration
└── README.md                # This file
```

## Running the Project

### Linux / macOS

```bash
# Build, test and run
./scripts/build-test.sh

# Clean only
./scripts/clean.sh

# Lint only
./scripts/lint.sh
```

### Windows

```cmd
# Build, test and run
scripts\build-test.cmd

# Clean only
scripts\clean.cmd

# Lint only
scripts\lint.cmd
```

### Manual execution via cjpm

```bash
cjpm clean
cjpm build
cjpm run
```

## Expected Output

Upon successful execution, the program will output a validation error message:

```
: does not have a value in the enumeration [1, 2, 3, 4]
```
