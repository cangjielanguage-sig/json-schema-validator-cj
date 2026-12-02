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
import std.collection.Set
import std.collection.ArrayList
import stdxlocal.encoding.json.JsonNull
import stdxlocal.encoding.json.JsonValue

@Test
public class ItemsValidator202012Test {

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func messageInvalid(): Unit {
        let schemaData = ###"
{
  "$id": "https://www.example.org/schema",
  "items": {"type": "integer"}
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)
        let inputData = "[1, \"x\"]"
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(false, messages.isEmpty())

        if (let Some(message) <- messages.iterator().next()) {
            @Assert("/items/type", message.getEvaluationPath()?.toString())
            @Assert("https://www.example.org/schema#/items/type", message.getSchemaLocation()?.toString())
            @Assert("/1", message.getInstanceLocation()?.toString())
            @Assert("\"integer\"", message.getSchemaNode()?.toString())
            @Assert("\"x\"", message.getInstanceNode()?.toString())
            @Assert("/1: string found, integer expected", message.getMessage())
            @Assert(Option<String>.None, message.getProperty())
        }
    }
    // cjlint-ignore -end !G.OTH.03

    @TestCase
    public func walkNull(): Unit {
        let schemaData = ###"
{
  "items": {
    "type": "string"
  }
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .itemWalkListener(ValidatorTestCollectorWalkListener("items"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk(NULL_NODE, true)

        @Assert(true, result.getValidationMessages().isEmpty())

        match (result.getExecutionContext().getCollectorContext().get("items").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(items) =>
                @Assert(1, items.size)
                @Assert("/0", items[0].getInstanceLocation().toString())
            case _ => @Fail("Unexpected collector map value")
        }
    }

    @TestCase
    public func walkNullPrefixItems(): Unit {
        let schemaData = ###"
{
  "prefixItems": [
    {
      "type": "integer"
    }
  ],
  "items": {
    "type": "string"
  }
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .itemWalkListener(ValidatorTestCollectorWalkListener("items"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk(NULL_NODE, true)

        @Assert(true, result.getValidationMessages().isEmpty())

        match (result.getExecutionContext().getCollectorContext().get("items").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(items) =>
                @Assert(2, items.size)
                @Assert("/0", items[0].getInstanceLocation().toString())
                @Assert("prefixItems", items[0].getKeyword())
                @Assert("/1", items[1].getInstanceLocation().toString())
                @Assert("items", items[1].getKeyword())
            case _ => @Fail("Unexpected collector map value")
        }
    }
}
