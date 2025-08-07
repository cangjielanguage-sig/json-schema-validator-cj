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

@Test
public class JsonSchemaWalkListenerItemListenerDraft201909Test {
    @TestCase
    public func itemListenerDraft201909(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "type": "object",
  "properties": {
    "name": {
      "type": "string"
    },
    "children": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "name": {
            "type": "string"
          }
        }
      }
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let listener = ItemWalkEventCollector201909()
        let config = SchemaValidatorsConfig.builder().itemWalkListener(listener).propertyWalkListener(listener).build()
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V201909).getSchema(schemaData, config)
        let result = schema.walk(NULL_NODE, true)

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(items)) <- result
            .getExecutionContext()
            .getCollectorContext()
            .get("items")) {

            @Assert(4, items.size)
            
            @Assert("/name", items[0].getInstanceLocation().toString())
            @Assert("properties", items[0].getKeyword())
            @Assert("#/properties/name", items[0].getSchema().getSchemaLocation().toString())
            
            @Assert("/children/0/name", items[1].getInstanceLocation().toString())
            @Assert("properties", items[1].getKeyword())
            @Assert("#/properties/children/items/properties/name", items[1].getSchema().getSchemaLocation().toString())
            
            @Assert("/children/0", items[2].getInstanceLocation().toString())
            @Assert("items", items[2].getKeyword())
            @Assert("#/properties/children/items", items[2].getSchema().getSchemaLocation().toString())
            
            @Assert("/children", items[3].getInstanceLocation().toString())
            @Assert("properties", items[3].getKeyword())
            @Assert("#/properties/children", items[3].getSchema().getSchemaLocation().toString())
        } else {
            @Fail("items not found")
        }
    }
}

class ItemWalkEventCollector201909 <: JsonSchemaWalkListener {
    // cjlint-ignore -start !G.ITF.04
    public func onWalkStart(_: WalkEvent): WalkFlow {
        WalkFlow.CONTINUE
    }

    public func onWalkEnd(walkEvent: WalkEvent, _: Set<ValidationMessage>): Unit {
        let collectorContext = walkEvent.getExecutionContext().getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(items)) <- collectorMap.get("items")) {
            items.add(walkEvent)
        } else {
            let newItems = ArrayList<WalkEvent>()
            newItems.add(walkEvent)
            collectorMap["items"] = CollectorMapValue.ArrayListValueOfWalkEvent(newItems)
        }
    }
    // cjlint-ignore -end !G.ITF.04
}
