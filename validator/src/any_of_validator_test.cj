package jsonschemavalidator

import std.unittest.AssertIntermediateException
import std.unittest.AssertException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class AnyOfValidatorTest {
    @TestCase
    public func invalidTypeShouldThrowJsonSchemaException(): Unit {
        let schemaData = ##"
{
  "$defs": {
    "User": true
  },
  "anyOf": {
    "$ref": "#/defs/User"
  }
}
"##
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let ex = @ExpectThrows[JsonSchemaException](
            factory.getSchema(schemaData)
        )
        @Assert("type", ex?.getValidationMessage()?.getMessageKey())
    }

    @TestCase
    public func walkValidationWithNullNodeShouldNotValidate(): Unit {
        let schemaContents = ##"
            {
                "type": "object",
                "properties": {
                    "prop1": {
                        "anyOf": [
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
            }
"##
        let jsonContents = "{}"
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(schemaContents)
        let result = schema.walk(jsonContents, InputFormat.JSON, true)
        @Assert(true, result.getValidationMessages().isEmpty())
    }
}
