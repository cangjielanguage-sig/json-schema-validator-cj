package jsonschemavalidator

import std.unittest.AssertIntermediateException
import std.unittest.AssertException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertCaughtUnexpectedE
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.ArrayList
import std.collection.Set
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonArray
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonBool
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonNull

@Test
public class PrefixItemsValidatorTest {
    @TestCase
    public func testEmptyPrefixItemsException(): Unit {
        let param = TestSuiteParam(
            "PrefixItemsValidatorTest",
            VersionFlag.V202012,
            "test/resources/prefixItemsException"
        )
        let testCase = AbstractJsonSchemaSuiteTest.createTestCases(param).get(0).getOrThrow()
        let testSpec = testCase.getTestSpecs()[0]

        @AssertThrows[JsonSchemaException]({
            let schema = AbstractJsonSchemaSuiteTest.buildSchema(param, testCase, testSpec)
            AbstractJsonSchemaSuiteTest.runTestCase(schema, testCase, testSpec)
        })
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func messageInvalid(): Unit {
        let schemaData = ###"
{
    "$id": "https://www.example.org/schema",
    "prefixItems": [{"type": "string"}, {"type": "integer"}]
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)
        let inputData = "[1, \"x\"]"
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(messages.isEmpty(), false)

        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getEvaluationPath()?.toString(), "/prefixItems/0/type")
            @Assert(message.getSchemaLocation()?.toString(), "https://www.example.org/schema#/prefixItems/0/type")
            @Assert(message.getInstanceLocation()?.toString(), "/0")
            @Assert(message.getSchemaNode()?.toString(), "\"string\"")
            @Assert(message.getInstanceNode()?.toString(), "1")
            @Assert(message.getMessage(), "/0: integer found, string expected")
            @Assert(message.getProperty(), Option<String>.None)
        }
    }

    @TestCase
    public func messageValid(): Unit {
        let schemaData = ###"
{
    "$id": "https://www.example.org/schema",
    "prefixItems": [{"type": "string"}, {"type": "integer"}]
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)
        let inputData = "[\"x\", 1, 1]"
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(messages.isEmpty(), true)
    }

    @TestCase
    public func messageInvalidAdditionalItems(): Unit {
        let schemaData = ###"
{
    "$id": "https://www.example.org/schema",
    "prefixItems": [{"type": "string"}, {"type": "integer"}],
    "items": false
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)
        let inputData = "[\"x\", 1, 1, 2]"
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(messages.isEmpty(), false)

        if (let Some(message) <- messages.iterator().next()) {
            @Assert(message.getEvaluationPath()?.toString(), "/items")
            @Assert(message.getSchemaLocation()?.toString(), "https://www.example.org/schema#/items")
            @Assert(message.getInstanceLocation()?.toString(), "")
            @Assert(message.getSchemaNode()?.toString(), "false")
            @Assert(message.getInstanceNode()?.toString(), "[\"x\",1,1,2]")
            @Assert(message.getMessage(), ": index '2' is not defined in the schema and the schema does not allow additional items")
            @Assert(message.getProperty(), Option<String>.None)
        }
    }

    @TestCase
    public func walkNull(): Unit {
        let schemaData = ###"
{
    "prefixItems": [
        {
            "type": "integer"
        },
        {
            "type": "string"
        },
        {
            "type": "integer"
        }
    ]
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .itemWalkListener(ValidatorTestCollectorWalkListener("items"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk(NULL_NODE, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        match (result.getExecutionContext().getCollectorContext().get("items").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(value) =>
                @Assert(value.size, 3)
                @Assert(value[0].getInstanceLocation().toString(), "/0")
                @Assert(value[0].getKeyword(), "prefixItems")
                @Assert(value[0].getSchema().getSchemaLocation().toString(), "#/prefixItems/0")
                @Assert(value[1].getInstanceLocation().toString(), "/1")
                @Assert(value[1].getKeyword(), "prefixItems")
                @Assert(value[1].getSchema().getSchemaLocation().toString(), "#/prefixItems/1")
                @Assert(value[2].getInstanceLocation().toString(), "/2")
                @Assert(value[2].getKeyword(), "prefixItems")
                @Assert(value[2].getSchema().getSchemaLocation().toString(), "#/prefixItems/2")
            case _ => @Fail("Unexpected collector map value")
        }
    }

    @TestCase
    public func walkDefaults(): Unit {
        let schemaData = ###"
{
    "prefixItems": [
        {
            "type": "integer",
            "default": 1
        },
        {
            "type": "string",
            "default": "2"
        },
        {
            "type": "integer",
            "default": 3
        }
    ]
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .applyDefaultsStrategy(ApplyDefaultsStrategy(true, true, true))
            .itemWalkListener(ValidatorTestCollectorWalkListener("items"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let input = JsonValue.fromStr("[null, null]")
        let result = schema.walk(input, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        match (result.getExecutionContext().getCollectorContext().get("items").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(value) =>
                @Assert(value.size, 3)
                @Assert(value[0].getInstanceLocation().toString(), "/0")
                @Assert(value[0].getKeyword(), "prefixItems")
                @Assert(value[0].getSchema().getSchemaLocation().toString(), "#/prefixItems/0")
                @Assert(value[1].getInstanceLocation().toString(), "/1")
                @Assert(value[1].getKeyword(), "prefixItems")
                @Assert(value[1].getSchema().getSchemaLocation().toString(), "#/prefixItems/1")
                @Assert(value[2].getInstanceLocation().toString(), "/2")
                @Assert(value[2].getKeyword(), "prefixItems")
                @Assert(value[2].getSchema().getSchemaLocation().toString(), "#/prefixItems/2")
            case _ => @Fail("Unexpected collector map value")
        }
    } // cjlint-ignore -end !G.OTH.03
}
