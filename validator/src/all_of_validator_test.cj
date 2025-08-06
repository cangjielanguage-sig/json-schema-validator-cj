package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Fail
import std.collection.ArrayList
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject

@Test
public class AllOfValidatorTest {
    let schemaData = ##"{
    "$defs": {
        "User": true
    },
    "allOf": {
        "$ref": "#/defs/User"
    }
}"##

    @TestCase
    public func invalidTypeShouldThrowJsonSchemaException(): Unit {
        let schemaLocation = SchemaLocation(AbsoluteIri.of(String.empty),
            JsonNodePath(ArrayList<String>(["allOf"]), PathType.JSON_POINTER))
        let evaluationPath = JsonNodePath(ArrayList<String>(["allOf"]), PathType.JSON_PATH)
        let schemaNode = JsonValue.fromStr(##"{ "$ref" : "#/defs/User" }"##)
        @Assert(true, schemaNode is JsonObject)

        // cjlint-ignore -start !G.OTH.03
        let metaSchema = JsonMetaSchemaBuilder("https://json-schema.org/draft/2020-12/schema").build()
        // cjlint-ignore -end !G.OTH.03
        let jsonSchemaFactory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let validationContext = ValidationContext(metaSchema, jsonSchemaFactory, config)

        var validationMessageOpt = Option<ValidationMessage>.None

        try {
            let validator = AllOfValidator(ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ALL_OF),
                schemaLocation, evaluationPath, schemaNode, Option<JsonSchema>.None, validationContext)
        } catch (e: JsonSchemaException) {
            validationMessageOpt = e.getValidationMessage()
        }
        @Assert(true, validationMessageOpt.isSome())
        if (let Some(validationMessage) <- validationMessageOpt) {
            @Assert("type", validationMessage.getMessageKey())
        }
    }

    @TestCase
    public func walkValidationWithNullNodeShouldNotValidate(): Unit {
        let schemaContents = ###"
{
    "type": "object",
    "properties": {
        "prop1": {
            "allOf": [
                {
                "type": "string"
                },
                {
                "type": "integer"
                }
            ]
        }
    },
    "additionalProperties": false
}"###

        let jsonContents = "{}"

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(schemaContents)
        let result = schema.walk(jsonContents, InputFormat.JSON, true)
        @Assert(result.getValidationMessages().isEmpty(), true)
    }
}
