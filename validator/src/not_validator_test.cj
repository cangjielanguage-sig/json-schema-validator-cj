package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Skip

@Test
public class NotValidatorTest {

    @Skip[true]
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

        //TODO: Implement this
        // let factory = JsonSchemaFactory.getInstance(SpecVersion.VersionFlag.V7)
        // let schema = factory.getSchema(schemaContents)
        // let result = schema.walk(jsonContents, InputFormat.JSON, true)
        // @Assert(result.getValidationMessages().isEmpty(), true)
    }
} 