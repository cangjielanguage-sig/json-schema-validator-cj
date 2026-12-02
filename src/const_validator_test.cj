package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat

@Test
public class ConstValidatorTest {

    // Test data constants
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/const")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func localeMessageOthers(): Unit {
        let constValue = JsonString("aa")
        let validator = createValidator(constValue)
        let inputData = JsonString("bb")

        let messages = validate(validator, inputData)

        // Invalid input should produce validation message
        @Assert(messages.size, 1)
    }

    @TestCase
    public func localeMessageNumber(): Unit {
        let constValue = JsonInt(1)
        let validator = createValidator(constValue)
        let inputData = JsonInt(2)

        let messages = validate(validator, inputData)

        // Invalid input should produce validation message  
        @Assert(messages.size, 1)
    }

    @TestCase
    public func validOthers(): Unit {
        let constValue = JsonString("aa")
        let validator = createValidator(constValue)
        let inputData = JsonString("aa")

        let messages = validate(validator, inputData)

        // Valid input should have no validation messages
        @Assert(messages.size, 0)
    }

    @TestCase
    public func validNumber(): Unit {
        let constValue = JsonFloat(1234.56789)
        let validator = createValidator(constValue)
        let inputData = JsonFloat(1234.56789)

        let messages = validate(validator, inputData)

        // Valid input should have no validation messages
        @Assert(messages.size, 0)
    }

    @TestCase
    public func invalidNumber(): Unit {
        let constValue = JsonFloat(1234.56789)
        let validator = createValidator(constValue)
        let inputData = JsonString("1234.56789") // String instead of number

        let messages = validate(validator, inputData)

        // Invalid input (different type) should produce validation message
        @Assert(messages.size, 1)
    }

    // Helper methods
    private func validate(validator: JsonValidator, node: JsonValue): Set<ValidationMessage> {
        let executionContext = ExecutionContext()
        validator.validate(
            executionContext,
            node,
            node,
            TEST_INSTANCE_LOCATION
        )
        return executionContext.getValidationErrors()
    }

    private func createValidator(schemaNode: JsonValue): ConstValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return ConstValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.CONST),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }
}
