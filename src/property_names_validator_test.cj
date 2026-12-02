package jsonschemavalidator

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Skip
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonBool
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class PropertyNamesValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/propertyNames")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/propertyNames", PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/test", PathType.JsonPointer)

    private func createValidator(schemaNode: JsonValue): PropertyNamesValidator {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema(SchemaId.V202012, config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return PropertyNamesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PROPERTY_NAMES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }

    private func createObject(properties: Array<(String, JsonValue)>): JsonObject {
        let object = JsonObject()
        for ((name, value) in properties) {
            object.put(StringCacheManager.intern(name), value)
        }
        return object
    }

    private func validate(validator: JsonValidator, value: JsonValue): Set<ValidationMessage> {
        let execCfg = ExecutionConfig()
        execCfg.setFormatAssertionsEnabled(true)
        let executionContext = ExecutionContext(execCfg, CollectorContext())
        validator.validate(executionContext, value, value, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testValidPropertyNames(): Unit {
        // Test with a simple string pattern schema
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z_][a-z0-9_]*$"
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test object with valid property names (lowercase with underscores)
        let validObject = createObject(
            [
                ("name", JsonString("John")),
                ("age", JsonInt(30)),
                ("user_id", JsonString("123"))
            ]
        )

        let result = validate(validator, validObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testInvalidPropertyNames(): Unit {
        // Test with a pattern that requires lowercase letters only
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test object with invalid property names (contains uppercase and numbers)
        let invalidObject = createObject(
            [
                ("Name", JsonString("John")), // Invalid: starts with uppercase
                ("age123", JsonInt(30)), // Invalid: contains numbers
                ("USER_ID", JsonString("123")) // Invalid: uppercase
            ]
        )

        let result = validate(validator, invalidObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 3) // All three property names should fail validation
    }

    @TestCase
    public func testNonObjectInput(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 3
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test non-object inputs (should return empty set)
        let nonObjectInputs = [
            JsonString("not an object"),
            JsonInt(123),
            JsonBool(true),
            JsonArray()
        ]

        for (input in nonObjectInputs) {
            let result = validate(validator, input)
            @Assert(result.isEmpty(), true)
        }
    }

    @TestCase
    public func testEmptyObject(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let emptyObject = createObject([])
        let result = validate(validator, emptyObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testMixedValidAndInvalidProperties(): Unit {
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test object with both valid and invalid property names
        let testObject = createObject(
            [
                ("name", JsonString("John")), // Valid: lowercase
                ("age", JsonInt(30)), // Valid: lowercase
                ("Name", JsonString("Jane")), // Invalid: starts with uppercase
                ("USER_ID", JsonString("123")) // Invalid: uppercase
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Only the invalid property names should fail
    }

    @TestCase
    public func testComplexPropertyNameValidation(): Unit {
        // Test with a complex schema that requires specific property name format
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z][a-z0-9_]*$",
            "minLength": 2,
            "maxLength": 20
        }
        "###)
        let validator = createValidator(schemaNode)

        // Test various property name scenarios
        let testObject = createObject(
            [
                ("ab", JsonString("valid")), // Valid: 2 chars, lowercase
                ("user123", JsonString("valid")), // Valid: lowercase with numbers
                ("my_property", JsonString("valid")), // Valid: lowercase with underscore
                ("a", JsonString("invalid")), // Invalid: too short
                ("very_long_property_name_that_exceeds_limit", JsonString("invalid")), // Invalid: too long
                ("1property", JsonString("invalid")), // Invalid: starts with number
                ("Property", JsonString("invalid")) // Invalid: starts with uppercase
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 4) // Four invalid property names
    }

    @TestCase
    public func testPropertyNamesWithEnum(): Unit {
        // Test with enum schema that restricts property names to specific values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "enum": ["name", "age", "email", "phone"]
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("name", JsonString("John")), // Valid: in enum
                ("age", JsonInt(30)), // Valid: in enum
                ("email", JsonString("john@example.com")), // Valid: in enum
                ("address", JsonString("123 Main St")), // Invalid: not in enum
                ("phone", JsonString("555-1234")), // Valid: in enum
                ("city", JsonString("New York")) // Invalid: not in enum
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two invalid property names
    }

    @TestCase
    public func testPropertyNamesWithFormat(): Unit {
        // Test with format validation
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "format": "email"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("user@example.com", JsonString("valid")), // Valid: email format
                ("invalid-email", JsonString("invalid")), // Invalid: not email format
                ("another@test.org", JsonString("valid")) // Valid: email format
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 1) // One invalid property name
    }

    @TestCase
    public func testPropertyNamesWithMultipleConstraints(): Unit {
        // Test with multiple constraints on property names
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z][a-z0-9_]*$",
            "minLength": 3,
            "maxLength": 10,
            "not": {
                "enum": ["test", "temp", "tmp"]
            }
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("name", JsonString("valid")), // Valid: meets all constraints
                ("user123", JsonString("valid")), // Valid: meets all constraints
                ("ab", JsonString("invalid")), // Invalid: too short
                ("very_long_name", JsonString("invalid")), // Invalid: too long
                ("1property", JsonString("invalid")), // Invalid: starts with number
                ("test", JsonString("invalid")), // Invalid: in excluded enum
                ("tmp", JsonString("invalid")), // Invalid: in excluded enum
                ("valid_name", JsonString("valid")) // Valid: meets all constraints
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 5) // Five invalid property names
    }

    @TestCase
    public func testPropertyNamesWithNestedObjects(): Unit {
        // Test property names validation with nested object structures
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z_]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let nestedObject = JsonObject()
        nestedObject.put(StringCacheManager.intern("nested_prop"), JsonString("value"))

        let testObject = createObject(
            [
                ("simple_prop", JsonString("value")), // Valid: lowercase with underscore
                ("nested_object", nestedObject), // Valid: property name is valid
                ("InvalidProp", JsonString("value")), // Invalid: uppercase
                ("complex_123", JsonString("value")) // Invalid: contains numbers
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two invalid property names
    }

    @TestCase
    public func testPropertyNamesWithArrays(): Unit {
        // Test property names validation with array values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let arrayValue = JsonArray()
        arrayValue.add(JsonString("item1"))
        arrayValue.add(JsonString("item2"))

        let testObject = createObject(
            [
                ("items", arrayValue), // Valid: property name is valid
                ("Items", arrayValue), // Invalid: starts with uppercase
                ("numbers", JsonArray()), // Valid: property name is valid
                ("123items", arrayValue) // Invalid: starts with number
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two invalid property names
    }

    @TestCase
    public func testPropertyNamesWithNullValues(): Unit {
        // Test property names validation with null values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("name", JsonValue.fromStr("null")), // Valid: property name is valid
                ("Name", JsonValue.fromStr("null")), // Invalid: starts with uppercase
                ("age", JsonValue.fromStr("null")), // Valid: property name is valid
                ("123age", JsonValue.fromStr("null")) // Invalid: starts with number
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two invalid property names
    }

    @TestCase
    public func testPropertyNamesWithBooleanValues(): Unit {
        // Test property names validation with boolean values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("enabled", JsonBool(true)), // Valid: property name is valid
                ("Enabled", JsonBool(false)), // Invalid: starts with uppercase
                ("active", JsonBool(true)), // Valid: property name is valid
                ("123active", JsonBool(false)) // Invalid: starts with number
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two invalid property names
    }

    @TestCase
    public func testPropertyNamesWithNumericValues(): Unit {
        // Test property names validation with numeric values
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("count", JsonInt(10)), // Valid: property name is valid
                ("Count", JsonInt(20)), // Invalid: starts with uppercase
                ("total", JsonInt(100)), // Valid: property name is valid
                ("123total", JsonInt(50)) // Invalid: starts with number
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two invalid property names
    }

    @TestCase
    public func testPropertyNamesWithSpecialCharacters(): Unit {
        // Test property names validation with special characters in property names
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-zA-Z0-9_]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("normal_prop", JsonString("value")), // Valid: alphanumeric with underscore
                ("prop123", JsonString("value")), // Valid: alphanumeric
                ("prop-with-dash", JsonString("value")), // Invalid: contains dash
                ("prop.with.dot", JsonString("value")), // Invalid: contains dot
                ("prop with space", JsonString("value")), // Invalid: contains space
                ("prop@symbol", JsonString("value")) // Invalid: contains @ symbol
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 4) // Four invalid property names
    }

    @TestCase
    public func testPropertyNamesWithUnicode(): Unit {
        // Test property names validation with unicode characters
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("name", JsonString("value")), // Valid: lowercase letters
                ("námé", JsonString("value")), // Invalid: contains accented character
                ("name123", JsonString("value")), // Invalid: contains numbers
                ("n\u{00e4}me", JsonString("value")) // Invalid: contains unicode character
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 3) // Three invalid property names
    }

    @TestCase
    public func testPropertyNamesWithEmptyString(): Unit {
        // Test property names validation with empty string property names
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "minLength": 1
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject([("", JsonString("value")) // Invalid: empty string
            ])

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 1) // One invalid property name
    }

    @TestCase
    public func testPropertyNamesWithVeryLongNames(): Unit {
        // Test property names validation with very long property names
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "maxLength": 10
        }
        "###)
        let validator = createValidator(schemaNode)

        let shortName = "short"
        let longName = "very_long_property_name_that_exceeds_the_limit"

        let testObject = createObject(
            [
                (shortName, JsonString("value")), // Valid: short name
                (longName, JsonString("value")) // Invalid: too long
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 1) // One invalid property name
    }

    @TestCase
    public func testPropertyNamesWithAllValidNames(): Unit {
        // Test property names validation with all valid property names
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z_]+$",
            "minLength": 1,
            "maxLength": 20
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("name", JsonString("John")),
                ("age", JsonInt(30)),
                ("user_id", JsonString("123")),
                ("email_address", JsonString("john@example.com")),
                ("phone_number", JsonString("555-1234"))
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true) // All property names should be valid
    }

    @TestCase
    public func testPropertyNamesWithAllInvalidNames(): Unit {
        // Test property names validation with all invalid property names
        let schemaNode = JsonValue.fromStr(
            ###"
        {
            "type": "string",
            "pattern": "^[a-z]+$"
        }
        "###)
        let validator = createValidator(schemaNode)

        let testObject = createObject(
            [
                ("Name", JsonString("John")), // Invalid: starts with uppercase
                ("AGE", JsonString("30")), // Invalid: all uppercase
                ("user123", JsonString("123")), // Invalid: contains numbers
                ("email-address", JsonString("john@example.com")), // Invalid: contains dash
                ("phone_number", JsonString("555-1234")) // Invalid: contains underscore
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 5) // All property names should be invalid
    }

    @TestCase
    public func messageInvalid(): Unit {
        let schemaData = ##"{
  "$id": "https://www.example.org/schema",
  "propertyNames": {"maxLength": 3}
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)

        let inputData = ##"{
  "foo": {},
  "foobar": {}
}"##
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(false, messages.isEmpty())

        let message = messages.iterator().next().getOrThrow()
        @Assert("/propertyNames", message.getEvaluationPath().getOrThrow().toString())
        @Assert("https://www.example.org/schema#/propertyNames", message.getSchemaLocation().getOrThrow().toString())
        @Assert("", message.getInstanceLocation().getOrThrow().toString())
        @Assert("{\"maxLength\":3}", message.getSchemaNode().getOrThrow().toString())
        @Assert("{\"foo\":{},\"foobar\":{}}", message.getInstanceNode().getOrThrow().toString())
        @Assert(": property 'foobar' name is not valid: must be at most 3 characters long", message.getMessage())
        @Assert("foobar", message.getProperty().getOrThrow())
    }
    // cjlint-ignore -end !G.OTH.03
}
