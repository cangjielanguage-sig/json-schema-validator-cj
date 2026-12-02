package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.collection.ArrayList
import std.collection.Set
import std.collection.HashSet
// cjlint-ignore -start !G.OTH.03

@Test
public class AdditionalPropertiesValidatorTest {
    @TestCase
    public func messageFalse(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"{
  "$id": "https://www.example.org/schema",
  "type": "object",
  "properties": {
    "foo": {
      "type": "string"
    }
  },
  "additionalProperties": false
}"##
        // cjlint-ignore -end !G.OTH.03

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)

        let inputData = ##"{
  "foo":"hello",
  "bar":"world"
}"##
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(false, messages.isEmpty())

        let message = messages.iterator().next().getOrThrow()

        @Assert("/additionalProperties", message.getEvaluationPath().getOrThrow().toString())
        @Assert("https://www.example.org/schema#/additionalProperties", message.getSchemaLocation().getOrThrow().toString())
        @Assert("", message.getInstanceLocation().getOrThrow().toString())
        @Assert("false", message.getSchemaNode().getOrThrow().toString())
        @Assert("{\"foo\":\"hello\",\"bar\":\"world\"}", message.getInstanceNode().getOrThrow().toString())
        @Assert(": property 'bar' is not defined in the schema and the schema does not allow additional properties", message.getMessage())
        @Assert("bar", message.getProperty().getOrThrow())
    }

    @TestCase
    public func messageSchema(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"{
  "$id": "https://www.example.org/schema",
  "type": "object",
  "properties": {
    "foo": {
      "type": "string"
    }
  },
  "additionalProperties": { "type": "number" }
}"##
        // cjlint-ignore -end !G.OTH.03

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)

        let inputData = ##"{
  "foo":"hello",
  "bar":"world"
}"##
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(false, messages.isEmpty())

        let message = messages.iterator().next().getOrThrow()

        @Assert("/additionalProperties/type", message.getEvaluationPath().getOrThrow().toString())
        @Assert("https://www.example.org/schema#/additionalProperties/type", message.getSchemaLocation().getOrThrow().toString())
        @Assert("/bar", message.getInstanceLocation().getOrThrow().toString())
        @Assert("\"number\"", message.getSchemaNode().getOrThrow().toString())
        @Assert("\"world\"", message.getInstanceNode().getOrThrow().toString())
        @Assert("/bar: string found, number expected", message.getMessage())
        @Assert(true, message.getProperty().isNone())
    }
    // cjlint-ignore -end !G.OTH.03
}
