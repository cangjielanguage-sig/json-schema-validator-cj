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
public class JsonSchemaWalkListenerPropertyListenerTest {
    @TestCase
    // cjlint-ignore -start !G.FUN.01
    public func propertyListener(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "http://json-schema.org/draft-07/schema#",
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

        let config = SchemaValidatorsConfig.builder().propertyWalkListener(PropertyWalkEventCollector()).build()
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V7).getSchema(schemaData, config)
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

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(properties)) <- result
            .getExecutionContext()
            .getCollectorContext()
            .get("properties")) {
            @Assert(5, properties.size)
            @Assert("properties", properties[0].getValidator().getKeyword())

            @Assert("/tags", properties[0].getInstanceLocation().toString())
            @Assert("/properties/tags", properties[0].getSchema().getEvaluationPath().toString())

            @Assert("/tags/0/name", properties[1].getInstanceLocation().toString())
            @Assert("image", properties[1].getInstanceNode().asString().getValue())
            @Assert("/properties/tags/items/$ref/properties/name", properties[1].getSchema().getEvaluationPath().toString())

            @Assert("/tags/0/description", properties[2].getInstanceLocation().toString())
            @Assert("An image", properties[2].getInstanceNode().asString().getValue())
            @Assert("/properties/tags/items/$ref/properties/description", properties[2].getSchema().getEvaluationPath().toString())

            @Assert("/tags/1/name", properties[3].getInstanceLocation().toString())
            @Assert("link", properties[3].getInstanceNode().asString().getValue())
            @Assert("/properties/tags/items/$ref/properties/name", properties[3].getSchema().getEvaluationPath().toString())

            @Assert("/tags/1/description", properties[4].getInstanceLocation().toString())
            @Assert("A link", properties[4].getInstanceNode().asString().getValue())
            @Assert("/properties/tags/items/$ref/properties/description", properties[4].getSchema().getEvaluationPath().toString())
        } else {
            @Fail("properties not found")
        }
    }
    // cjlint-ignore -end !G.FUN.01

}

class PropertyWalkEventCollector <: JsonSchemaWalkListener {
    // cjlint-ignore -start !G.ITF.04
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        let collectorContext = walkEvent.getExecutionContext().getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(properties)) <- collectorMap.get("properties")) {
            properties.add(walkEvent)
        } else {
            let newProperties = ArrayList<WalkEvent>()
            newProperties.add(walkEvent)
            collectorMap["properties"] = CollectorMapValue.ArrayListValueOfWalkEvent(newProperties)
        }
        WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
    }
    // cjlint-ignore -end !G.ITF.04
}
