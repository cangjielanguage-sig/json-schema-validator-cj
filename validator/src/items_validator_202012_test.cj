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
import stdx.encoding.json.JsonNull
import stdx.encoding.json.JsonValue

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
        @Assert(messages.isEmpty(), false)

        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getEvaluationPath()?.toString(), "/items/type")
            @Assert(message.getSchemaLocation()?.toString(), "https://www.example.org/schema#/items/type")
            @Assert(message.getInstanceLocation()?.toString(), "/1")
            @Assert(message.getSchemaNode()?.toString(), "\"integer\"")
            @Assert(message.getInstanceNode()?.toString(), "\"x\"")
            @Assert(message.getMessage(), "/1: string found, integer expected")
            @Assert(message.getProperty(), Option<String>.None)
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

        // Should match Java behavior with isJsNull() check
        @Assert(result.getValidationMessages().isEmpty(), true)

        match (result.getExecutionContext().getCollectorContext().get("items").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(items) =>
                @Assert(items.size, 1)
                @Assert(items[0].getInstanceLocation().toString(), "/0")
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

        // Should match Java behavior - no validation errors
        @Assert(result.getValidationMessages().isEmpty(), true)

        match (result.getExecutionContext().getCollectorContext().get("items").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(items) =>
                @Assert(items.size, 2)
                @Assert(items[0].getInstanceLocation().toString(), "/0")
                @Assert(items[0].getKeyword(), "prefixItems")
                @Assert(items[1].getInstanceLocation().toString(), "/1")
                @Assert(items[1].getKeyword(), "items")
            case _ => @Fail("Unexpected collector map value")
        }
    }
}
