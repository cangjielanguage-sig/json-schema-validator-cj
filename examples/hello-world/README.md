# JSON Schema Validator - Hello World

A minimal example that demonstrates how to use JSON Schema Validator in the Cangjie programming language.

## Description

This example demonstrates the basic capabilities of JSON Schema Validator:

- Creating a schema factory for JSON Schema 2020-12 (Draft 2020-12)
- Creating a schema from a JSON string with an enumeration constraint `[1, 2, 3, 4]`
- Validating correct and incorrect data
    - Validates a valid value `3` — expected to pass
    - Validates an invalid value `7` — expected to fail with a validation error
- Handling validation error messages
    - Prints an error such as `: does not have a value in the enumeration [1, 2, 3, 4]`

## Project Structure

```
hello-world/
├── src/
│   └── main.cj  # Main program file
├── cjpm.toml    # Project configuration
└── README.md    # This file
```

## Running the Project

Change to the Hello World example directory:

```bash
cd examples/hello-world
```

Run the example with `cjpm run` command.

```bash
cjpm run
```

## Expected Output

Upon successful execution, the program will output a validation error message for the invalid input:

```
: does not have a value in the enumeration [1, 2, 3, 4]
```
