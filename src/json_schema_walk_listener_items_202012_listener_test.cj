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
import jsonschemavalidator.walk.WalkFlow

@Test
public class JsonSchemaWalkListenerItems202012ListenerTest {
    @TestCase
    // cjlint-ignore -start !G.FUN.01
    public func items202012Listener(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "description": "Default Description",
  "properties": {
    "tags": {
      "type": "array",
      "items": {
        "$ref": "#/definitions/tag"
      }
    }
  },
  "definitions": {
    "tag": {
      "properties": {
        "name": {
          "type": "string"
        },
        "description": {
          "type": "string"
        }
      }
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let config = SchemaValidatorsConfig.builder().itemWalkListener(ItemWalkEventCollectorItems202012()).build()
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        let inputData = ##"
{
  "tags": [
    {
      "name": "image",
      "description": "An image"
    },
    {
      "name": "link",
      "description": "A link"
    }
  ]
}
"##
        let result = schema.walk(inputData, InputFormat.JSON, true)
        @Assert(true, result.getValidationMessages().isEmpty())

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(items)) <- result
            .getExecutionContext()
            .getCollectorContext()
            .get("items")) {
            @Assert(2, items.size)
            @Assert("items", items[0].getValidator().getKeyword())

            @Assert("/tags/0", items[0].getInstanceLocation().toString())
            @Assert("/properties/tags/items", items[0].getSchema().getEvaluationPath().toString())

            @Assert("/tags/1", items[1].getInstanceLocation().toString())
            @Assert("/properties/tags/items", items[1].getSchema().getEvaluationPath().toString())
        } else {
            @Fail("items not found")
        }
    }
    // cjlint-ignore -end !G.FUN.01

}

class ItemWalkEventCollectorItems202012 <: JsonSchemaWalkListener {
    // cjlint-ignore -start !G.ITF.04
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        let collectorContext = walkEvent.getExecutionContext().getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(items)) <- collectorMap.get("items")) {
            items.add(walkEvent)
        } else {
            let newItems = ArrayList<WalkEvent>()
            newItems.add(walkEvent)
            collectorMap["items"] = CollectorMapValue.ArrayListValueOfWalkEvent(newItems)
        }
        WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
    }
    // cjlint-ignore -end !G.ITF.04
}
