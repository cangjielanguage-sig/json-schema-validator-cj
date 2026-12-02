package jsonschemavalidator

import std.unittest.AssertIntermediateException
import std.unittest.AssertException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonArray
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import std.regex.RegexException

// cjlint-ignore -start !G.OTH.03
@Test
public class PatternPropertiesValidatorTest {
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("urn:test:schema", "/patternProperties")
    private static let TEST_EVALUATION_PATH = JsonNodePath.fromString("/patternProperties", PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.fromString("/test", PathType.JsonPointer)

    private func createValidator(schemaNode: JsonValue): PatternPropertiesValidator {
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let metaSchema = jsonSchemaFactory.getMetaSchema("https://json-schema.org/draft/2020-12/schema", config)
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        return PatternPropertiesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PATTERN_PROPERTIES),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }

    private func createSchemaNode(patternProperties: Array<(String, JsonValue)>): JsonObject {
        let schemaObject = JsonObject()
        for ((pattern, schema) in patternProperties) {
            schemaObject.put(StringCacheManager.intern(pattern), schema)
        }
        return schemaObject
    }

    private func createObject(properties: Array<(String, JsonValue)>): JsonObject {
        let object = JsonObject()
        for ((name, value) in properties) {
            object.put(StringCacheManager.intern(name), value)
        }
        return object
    }

    private func validate(validator: JsonValidator, value: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext(ExecutionConfig(), CollectorContext())
        validator.validate(executionContext, value, value, TEST_INSTANCE_LOCATION)
        return executionContext.getValidationErrors()
    }

    @TestCase
    public func testValidPatternProperties(): Unit {
        // Create schema with pattern properties
        let schemaNode = createSchemaNode(
            [
                ("^[a-z]+$", JsonObject()), // lowercase letters only
                ("^[A-Z]+$", JsonObject()) // uppercase letters only
            ]
        )
        let validator = createValidator(schemaNode)

        // Test valid object with matching properties
        let validObject = createObject(
            [
                ("hello", JsonString("world")),
                ("WORLD", JsonString("hello"))
            ]
        )

        let result = validate(validator, validObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testInvalidPatternProperties(): Unit {
        // Create schema with pattern properties that require specific validation
        let innerSchema = JsonObject()
        innerSchema.put(StringCacheManager.intern("type"), JsonString("string"))
        innerSchema.put(StringCacheManager.intern("minLength"), JsonInt(3))

        let schemaNode = createSchemaNode([("^[a-z]+$", innerSchema) // lowercase letters with minLength=3
            ])
        let validator = createValidator(schemaNode)

        // Test object with property that matches pattern but fails inner validation
        let invalidObject = createObject([("hello", JsonString("hi")) // matches pattern but length < 3
            ])

        let result = validate(validator, invalidObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 1)
    }

    @TestCase
    public func testNonObjectInput(): Unit {
        let schemaNode = createSchemaNode([("^test$", JsonObject())])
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
        let schemaNode = createSchemaNode([("^test$", JsonObject())])
        let validator = createValidator(schemaNode)

        let emptyObject = createObject([])
        let result = validate(validator, emptyObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testMultiplePatterns(): Unit {
        let stringSchema = JsonObject()
        stringSchema.put(StringCacheManager.intern("type"), JsonString("string"))

        let numberSchema = JsonObject()
        numberSchema.put(StringCacheManager.intern("type"), JsonString("number"))

        let schemaNode = createSchemaNode(
            [
                ("^str_", stringSchema), // properties starting with "str_"
                ("^num_", numberSchema) // properties starting with "num_"
            ]
        )
        let validator = createValidator(schemaNode)

        // Test object with multiple matching properties
        let testObject = createObject(
            [
                ("str_name", JsonString("John")),
                ("str_city", JsonString("New York")),
                ("num_age", JsonInt(30)),
                ("num_score", JsonInt(95))
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testMixedValidAndInvalidProperties(): Unit {
        let stringSchema = JsonObject()
        stringSchema.put(StringCacheManager.intern("type"), JsonString("string"))
        stringSchema.put(StringCacheManager.intern("minLength"), JsonInt(3))

        let schemaNode = createSchemaNode([("^str_", stringSchema)])
        let validator = createValidator(schemaNode)

        // Test object with both valid and invalid properties
        let testObject = createObject(
            [
                ("str_name", JsonString("John")), // valid: matches pattern and schema
                ("str_city", JsonString("NY")), // invalid: matches pattern but fails minLength
                ("other_prop", JsonString("ignored")) // ignored: doesn't match pattern
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 1) // Only one validation error for str_city
    }

    @TestCase
    public func testComplexRegexPatterns(): Unit {
        let emailSchema = JsonObject()
        emailSchema.put(StringCacheManager.intern("type"), JsonString("string"))
        emailSchema.put(StringCacheManager.intern("format"), JsonString("email"))

        let phoneSchema = JsonObject()
        phoneSchema.put(StringCacheManager.intern("type"), JsonString("string"))
        phoneSchema.put(StringCacheManager.intern("pattern"), JsonString("^\\+?[1-9]\\d{1,14}$"))

        let schemaNode = createSchemaNode(
            [
                ("^email_", emailSchema), // email properties
                ("^phone_", phoneSchema) // phone properties
            ]
        )
        let validator = createValidator(schemaNode)

        // Test with complex patterns
        let testObject = createObject(
            [
                ("email_primary", JsonString("user@example.com")),
                ("email_secondary", JsonString("backup@domain.org")),
                ("phone_mobile", JsonString("+1234567890")),
                ("phone_work", JsonString("1234567890"))
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testConstructorWithInvalidSchemaNode(): Unit {
        // Test constructor with non-object schema node
        let invalidSchemaNode = JsonString("not an object")

        @AssertThrows[JsonSchemaException]({
            createValidator(invalidSchemaNode)
        })
    }

    @TestCase
    public func testConstructorWithInvalidRegexPattern(): Unit {
        // Test constructor with invalid regex pattern
        let schemaObject = JsonObject()
        schemaObject.put(StringCacheManager.intern("[invalid regex"), JsonObject()) // Invalid regex

        @AssertThrows[RegexException]({
            createValidator(schemaObject)
        })
    }

    @TestCase
    public func testNoMatchingProperties(): Unit {
        let schemaNode = createSchemaNode([("^test_", JsonObject())])
        let validator = createValidator(schemaNode)

        // Test object with no properties matching the pattern
        let testObject = createObject(
            [
                ("other_prop", JsonString("value")),
                ("another_prop", JsonInt(123))
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testNestedObjectValidation(): Unit {
        let nestedSchema = JsonObject()
        nestedSchema.put(StringCacheManager.intern("type"), JsonString("object"))
        nestedSchema.put(StringCacheManager.intern("properties"), JsonObject())
        nestedSchema.put(StringCacheManager.intern("required"), JsonArray([JsonString("name")]))

        let schemaNode = createSchemaNode([("^nested_", nestedSchema)])
        let validator = createValidator(schemaNode)

        // Test with nested objects
        let validNestedObject = JsonObject()
        validNestedObject.put(StringCacheManager.intern("name"), JsonString("John"))

        let testObject = createObject([("nested_user", validNestedObject)])

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)

        // Test with invalid nested object
        let invalidNestedObject = JsonObject()
        // Missing required "name" property

        let invalidTestObject = createObject([("nested_user", invalidNestedObject)])

        let invalidResult = validate(validator, invalidTestObject)
        @Assert(invalidResult.isEmpty(), false)
    }

    @TestCase
    public func testArrayPropertyValidation(): Unit {
        let arraySchema = JsonObject()
        arraySchema.put(StringCacheManager.intern("type"), JsonString("array"))
        arraySchema.put(StringCacheManager.intern("minItems"), JsonInt(2))

        let schemaNode = createSchemaNode([("^array_", arraySchema)])
        let validator = createValidator(schemaNode)

        // Test with valid array
        let validArray = JsonArray()
        validArray.add(JsonString("item1"))
        validArray.add(JsonString("item2"))

        let testObject = createObject([("array_items", validArray)])

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)

        // Test with invalid array (too few items)
        let invalidArray = JsonArray()
        invalidArray.add(JsonString("item1"))

        let invalidTestObject = createObject([("array_items", invalidArray)])

        let invalidResult = validate(validator, invalidTestObject)
        @Assert(invalidResult.isEmpty(), false)
    }

    @TestCase
    public func testMultipleValidationErrors(): Unit {
        let stringSchema = JsonObject()
        stringSchema.put(StringCacheManager.intern("type"), JsonString("string"))
        stringSchema.put(StringCacheManager.intern("minLength"), JsonInt(5))

        let numberSchema = JsonObject()
        numberSchema.put(StringCacheManager.intern("type"), JsonString("number"))
        numberSchema.put(StringCacheManager.intern("minimum"), JsonInt(10))

        let schemaNode = createSchemaNode(
            [
                ("^str_", stringSchema),
                ("^num_", numberSchema)
            ]
        )
        let validator = createValidator(schemaNode)

        // Test object with multiple validation errors
        let testObject = createObject(
            [
                ("str_short", JsonString("hi")), // too short
                ("num_small", JsonInt(5)) // too small
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), false)
        @Assert(result.size, 2) // Two validation errors
    }

    @TestCase
    public func testUnicodePatternMatching(): Unit {
        let unicodeSchema = JsonObject()
        unicodeSchema.put(StringCacheManager.intern("type"), JsonString("string"))

        let schemaNode = createSchemaNode([("^[\\p{L}]+$", unicodeSchema) // Unicode letter properties
            ])
        let validator = createValidator(schemaNode)

        // Test with Unicode property names
        let testObject = createObject(
            [
                ("hello", JsonString("world")),
                ("привет", JsonString("мир")),
                ("こんにちは", JsonString("世界"))
            ]
        )

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testFactoryMethod(): Unit {
        let schemaNode = createSchemaNode([("^test$", JsonObject())])

        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        let validator = PatternPropertiesValidator.NEW_INSTANCE(
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )

        @Assert(validator is PatternPropertiesValidator, true)

        // Test that the factory-created validator works
        let testObject = createObject([("test", JsonString("value"))])
        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testValidationMessageContent(): Unit {
        let innerSchema = JsonObject()
        innerSchema.put(StringCacheManager.intern("type"), JsonString("string"))
        innerSchema.put(StringCacheManager.intern("minLength"), JsonInt(5))

        let schemaNode = createSchemaNode([("^test_", innerSchema)])
        let validator = createValidator(schemaNode)

        let testObject = createObject([("test_short", JsonString("hi"))])

        let result = validate(validator, testObject)
        @Assert(result.size, 1)

        if (let Some(message) <- result.iterator().next()) {
            @Assert(message.getInstanceLocation(), TEST_INSTANCE_LOCATION.append(StringCacheManager.intern("test_short")))
        }
    }

    @TestCase
    public func testEmptyPatternPropertiesObject(): Unit {
        let schemaNode = createSchemaNode([])
        let validator = createValidator(schemaNode)

        let testObject = createObject([("any_property", JsonString("any_value"))])

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)
    }

    @TestCase
    public func testBooleanPropertyValidation(): Unit {
        let booleanSchema = JsonObject()
        booleanSchema.put(StringCacheManager.intern("type"), JsonString("boolean"))

        let schemaNode = createSchemaNode([("^bool_", booleanSchema)])
        let validator = createValidator(schemaNode)

        // Test with valid boolean
        let testObject = createObject([("bool_flag", JsonBool(true))])

        let result = validate(validator, testObject)
        @Assert(result.isEmpty(), true)

        // Test with invalid boolean (string instead)
        let invalidTestObject = createObject([("bool_flag", JsonString("true"))])

        let invalidResult = validate(validator, invalidTestObject)
        @Assert(invalidResult.isEmpty(), false)
    }
}
// cjlint-ignore -end !G.OTH.03
