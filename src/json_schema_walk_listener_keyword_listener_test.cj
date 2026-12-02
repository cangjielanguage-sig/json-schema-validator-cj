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
import std.collection.Set
import std.collection.ArrayList
import jsonschemavalidator.walk.WalkFlow
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonSchemaWalkListenerKeywordListenerTest {
    @TestCase
    // cjlint-ignore -start !G.FUN.01
    public func keywordListener(): Unit {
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

        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES, KeywordWalkEventCollector())
            .build()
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

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(propertyKeywords)) <- result
            .getExecutionContext()
            .getCollectorContext()
            .get("propertyKeywords")) {
            @Assert(3, propertyKeywords.size)
            @Assert("properties", propertyKeywords[0].getValidator().getKeyword())
            @Assert("", propertyKeywords[0].getInstanceLocation().toString())
            @Assert("/properties", propertyKeywords[0].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[0].getKeyword())).toString())
            @Assert("/tags/0", propertyKeywords[1].getInstanceLocation().toString())
            @Assert("image", propertyKeywords[1].getInstanceNode().asObject().get(StringCacheManager.intern("name")).getOrThrow().asString().getValue())
            @Assert("/properties/tags/items/$ref/properties", propertyKeywords[1].getValidator().getEvaluationPath().toString())
            @Assert("/properties/tags/items/$ref/properties", propertyKeywords[1].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[1].getKeyword())).toString())
            @Assert("/tags/1", propertyKeywords[2].getInstanceLocation().toString())
            @Assert("/properties/tags/items/$ref/properties", propertyKeywords[2].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[2].getKeyword())).toString())
            @Assert("link", propertyKeywords[2].getInstanceNode().asObject().get(StringCacheManager.intern("name")).getOrThrow().asString().getValue())
        } else {
            @Fail("propertyKeywords not found")
        }
    }
    // cjlint-ignore -end !G.FUN.01

}

class KeywordWalkEventCollector <: JsonSchemaWalkListener {
    // cjlint-ignore -start !G.ITF.04
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        let collectorContext = walkEvent.getExecutionContext().getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(propertyKeywords)) <- collectorMap.get(
            "propertyKeywords")) {
            propertyKeywords.add(walkEvent)
        } else {
            let newPropertyKeywords = ArrayList<WalkEvent>()
            newPropertyKeywords.add(walkEvent)
            collectorMap["propertyKeywords"] = CollectorMapValue.ArrayListValueOfWalkEvent(newPropertyKeywords)
        }
        WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
    }
    // cjlint-ignore -end !G.ITF.04
}
