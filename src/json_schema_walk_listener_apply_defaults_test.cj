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

@Test
public class JsonSchemaWalkListenerApplyDefaultsTest {
    @TestCase
    public func applyDefaults(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "",
  "type": "object",
  "properties": {
    "s": {
      "type": "string",
      "default": "S"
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

        let config = SchemaValidatorsConfig
            .builder()
            .applyDefaultsStrategy(ApplyDefaultsStrategy(true, true, true))
            .build()
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        let inputNode = JsonValue.fromStr("{}")
        let result = schema.walk(inputNode, true)
        @Assert("{\"s\":\"S\",\"ref\":\"REF\"}", inputNode.toString())
        @Assert(true, result.getValidationMessages().isEmpty())
    }
}
