package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import stdxlocal.encoding.json.JsonValue
import jsonschemavalidator.walk.WalkFlow

@Test
public class AnyOfWalkerTest {
    public static const COLLECTOR_ID: String = "collector-451"

    @TestCase
    public func shouldWalkAnyOfProperties(): Unit {
        walk(NULL_NODE, false)
    }

    @TestCase
    public func shouldWalkAnyOfPropertiesWithWithPayloadAndValidation(): Unit {
        walk(TEST_DATA, true)
    }

    @TestCase
    public func shouldWalkAnyOfPropertiesWithWithPayload(): Unit {
        walk(TEST_DATA, false)
    }

    // cjlint-ignore -start !G.OTH.03
    private func walk(inputData: JsonValue, shouldValidate: Bool): Unit {
        let config = SchemaValidatorsConfig.builder().propertyWalkListener(CountingWalker()).build()
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V7).getSchema(SCHEMA_DATA, config)

        let collectorContext = schema.walk(inputData, shouldValidate).getCollectorContext()
        let collectorOpt = collectorContext.get(COLLECTOR_ID)
        if (let Some(collector) <- collectorOpt) {
            match (collector) {
                case CollectorMapValue.MapOfStringToInt64(collectorMap) =>
                    // Verify that both definition schemas were visited
                    @Assert(collectorMap.get("https://example.com/issue-451.json#/definitions/definition1/properties/a") ?? 0, 2)
                    @Assert(collectorMap.get("https://example.com/issue-451.json#/definitions/definition2/properties/x") ?? 0, 2)
                case _ => @Fail("Unexpected collector type")
            }
        } else {
            @Fail("Collector not found")
        }
    }

    private static const SCHEMA_DATA = ##"
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "$id": "https://example.com/issue-451.json",
  "title": "AllOf structuring payload",
  "description": "Test description",
  "type": "object",
  "properties": {
    "allOfAttr" : {
      "allOf" : [
        {"$ref":  "#/definitions/definition1"},
        {"$ref":  "#/definitions/definition2"}
      ]
    },
    "anyOfAttr" : {
      "anyOf" : [
        {"$ref":  "#/definitions/definition1"},
        {"$ref":  "#/definitions/definition2"}
      ]
    }
  },
  "additionalProperties": false,
  "definitions": {
    "definition1" : {
      "type": "object",
      "properties": {
        "a" : {"type": "string"},
        "c" : {"type": "integer"}
      },
      "additionalProperties": false
    },
    "definition2" : {
      "type": "object",
      "properties": {
        "x" : {"type": "number"},
        "y" : {"type": "number"}
      },
      "required": ["x", "y"],
      "additionalProperties": false
    }
  }
}
"##
    // cjlint-ignore -end !G.OTH.03

    private static let TEST_DATA = JsonValue.fromStr(
        ##"
{
  "allOfAttr" : {
    "a": "foo",
    "x": 1,
    "y": "xx"
  },
  "anyOfAttr" : {
    "a": "bar",
    "x": 1
  }
}
"##)
}

// cjlint-ignore -start !G.ITF.04 - The type of parameter '...' is interface, please avoid directly using interface as type parameter
class CountingWalker <: JsonSchemaWalkListener {
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        let path = walkEvent.getSchema().getSchemaLocation()
        let collector = getCollector(walkEvent.getExecutionContext())
        let currentCount = collector.get(path.toString()) ?? 0
        collector[path.toString()] = currentCount + 1
        return WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }

    private func getCollector(executionContext: ExecutionContext): HashMap<String, Int64> {
        let collector = executionContext.getCollectorContext().get(AnyOfWalkerTest.COLLECTOR_ID)
        if (let Some(existingCollector) <- collector) {
            match (existingCollector) {
                case CollectorMapValue.MapOfStringToInt64(map) => return map
                case _ =>
                    let newCollector = HashMap<String, Int64>()
                    executionContext
                        .getCollectorContext()
                        .add(AnyOfWalkerTest.COLLECTOR_ID, CollectorMapValue.MapOfStringToInt64(newCollector))
                    newCollector
            }
        } else {
            let newCollector = HashMap<String, Int64>()
            executionContext
                .getCollectorContext()
                .add(AnyOfWalkerTest.COLLECTOR_ID, CollectorMapValue.MapOfStringToInt64(newCollector))
            return newCollector
        }
    }
}
// cjlint-ignore -end !G.ITF.04 
