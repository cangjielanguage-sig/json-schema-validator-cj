package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.ArrayList
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue

@Test
public class EnumValidatorTest {
    private static let TEST_SCHEMA_LOCATION = SchemaLocation.of("test.json", "#/enum")
    private static let TEST_EVALUATION_PATH = JsonNodePath.root(PathType.JsonPointer)
    private static let TEST_INSTANCE_LOCATION = JsonNodePath.root(PathType.JsonPointer)

    @TestCase
    public func enumWithObjectNodes(): Unit {
    }

    @TestCase
    public func enumWithHeterogenousNodes(): Unit {
        let schemaData = ##"[6.015000, "foo", [], true, {"foo": 12}]"##
        let inputData = ##"{
                    "name": "FOO",
                    "cardinality": 50
                }"##

        testValidationMessages(schemaData, inputData,
            [": does not have a value in the enumeration [6.015, \"foo\", [], true, {\"foo\":12}]"])
    }

    private func testValidationMessages(schemaData: String, inputData: String,
        expectedValidationMessageTexts: Array<String>): Unit {
        let schemaNode = JsonValue.fromStr(schemaData)
        let node = JsonValue.fromStr(inputData)
        let schemaValidator = createValidator(schemaNode)
        let executionContext = ExecutionContext()
        schemaValidator.validate(executionContext, node, node, TEST_INSTANCE_LOCATION)
        let messages = executionContext.getValidationErrors()

        let messagesIter = messages.iterator()
        let obtainedMessageTexts = HashSet<String>()
        while (let Some(validationMessage) <- messagesIter.next()) {
            obtainedMessageTexts.add(validationMessage.toString())
        }

        @Assert(messages.size, expectedValidationMessageTexts.size)

        for (expectedValidationMessageText in expectedValidationMessageTexts) {
            if (!obtainedMessageTexts.contains(expectedValidationMessageText)) {
                @Assert("false", "Expected validation message <${expectedValidationMessageText}> is absent in validation results for:\n\n schemaData = ${schemaData}\n\n, inputData = ${inputData}\n\n\n")
            }
        }
    }

    private func createValidator(schemaNode: JsonValue): BaseJsonValidator {
        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)
        return EnumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ENUM),
            TEST_SCHEMA_LOCATION,
            TEST_EVALUATION_PATH,
            schemaNode,
            Option.None,
            validationContext
        )
    }
}
