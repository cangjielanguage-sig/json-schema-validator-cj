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
import stdxlocal.encoding.json.JsonValue
import std.collection.Set

@Test
public class JsonSchemaWalkListenerApplyInvalidDefaultsWithWalkerTest {
    @TestCase
    public func applyInvalidDefaultsWithWalker(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "",
  "type": "object",
  "properties": {
    "s": {
      "type": "string",
      "default": 1
    },
    "ref": { "$ref": "#/$defs/r" }
  },
  "required": [ "s", "ref" ],

  "$defs": {
    "r": {
      "type": "string",
      "default": "REF"
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let config = SchemaValidatorsConfig.builder().propertyWalkListener(DefaultApplyingWalkListener()).build()

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        var inputNode = JsonValue.fromStr("{}")
        var result = schema.walk(inputNode, true)
        @Assert("{\"s\":1,\"ref\":\"REF\"}", inputNode.toString())

        let validationErrors = schema.validate(inputNode)
        @Assert(false, validationErrors.isEmpty())

        inputNode = JsonValue.fromStr("{}")
        result = schema.walk(inputNode, false)
        @Assert("{\"s\":1,\"ref\":\"REF\"}", inputNode.toString())
        @Assert(true, result.getValidationMessages().isEmpty())
    }
}
