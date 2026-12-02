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
import std.collection.ArrayList
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonString
import stdxlocal.encoding.json.JsonObject
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
import jsonschemavalidator.walk.WalkFlow

@Test
public class DependentSchemasWalkTest {
    @TestCase
    public func shouldWalkDependentSchemas(): Unit {
        let stringCollector = StringCollector()
        let config = SchemaValidatorsConfig.builder().keywordWalkListener(stringCollector).build()

        let jsonSchema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(SCHEMA_DATA, config)
        let jsonData = JsonValue.fromStr(TEST_DATA)

        jsonSchema.walk(jsonData, false)

        let expectedStrings = ArrayList<String>(
            [
                "my_credit_card",
                "my_billing_address"
            ]
        )
        @Assert(expectedStrings, stringCollector.strings)
    }

    // cjlint-ignore -start !G.OTH.03
    private static const SCHEMA_DATA = ##"
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "properties": {
    "credit_card": {
      "type": "string"
    }
  },
  "dependentSchemas": {
    "credit_card": {
      "properties": {
        "billing_address": {
          "type": "string"
        }
      },
      "required": ["billing_address"]
    }
  }
}
"##
    // cjlint-ignore -end !G.OTH.03

    private static const TEST_DATA = ##"
{
  "credit_card": "my_credit_card",
  "billing_address": "my_billing_address"
}
"##
}

class StringCollector <: JsonSchemaWalkListener {
    public let strings: ArrayList<String>

    init() {
        strings = ArrayList<String>()
    }

    // cjlint-ignore -start !G.FUN.01
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        let schemaNode = walkEvent.getSchema().getSchemaNode()
        // cjlint-ignore -start !G.VAR.02
        let instanceNode = walkEvent.getInstanceNode()
        // cjlint-ignore -end !G.VAR.02
        if (schemaNode.isJsObject()) {
            let typeValue = schemaNode.asObject().get(StringCacheManager.intern("type")).tryAsString()
            if (let Some(typeStr) <- typeValue) {
                if (typeStr == "string") {
                    if (!refEq(instanceNode, NULL_NODE)) {
                        if (let Some(strValue) <- instanceNode.tryAsString()) {
                            strings.add(strValue)
                        }
                    }
                }
            }
        }
        WalkFlow.CONTINUE
    }
    // cjlint-ignore -end !G.FUN.01

    // cjlint-ignore -start !G.ITF.04
    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // nothing to do here
    }
    // cjlint-ignore -end !G.ITF.04
}
