package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class NotValidatorTest {
    @TestCase
    public func walkValidationWithNullNodeShouldNotValidate(): Unit {
        let schemaContents = ##"{
  "type": "object",
  "properties": {
    "prop1": {
      "not": {
        "type": "string"
      }
    }
  },
  "additionalProperties": false
}"##

        let jsonContents = "{}"

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(schemaContents)
        let result = schema.walk(jsonContents, InputFormat.JSON, true)
        @Assert(true, result.getValidationMessages().isEmpty())
    }
}
