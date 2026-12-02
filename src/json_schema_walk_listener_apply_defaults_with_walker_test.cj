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
import jsonschemavalidator.walk.WalkFlow
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonSchemaWalkListenerApplyDefaultsWithWalkerTest {
    @TestCase
    public func applyDefaultsWithWalker(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "",
  "type": "object",
  "properties": {
    "s": {
      "type": "string",
      "default": "S"
    },
    "ref": { "$ref": "#/$defs/r" }
  },
  "required": [ "s", "ref" ],

  "$defs": {
    "r": {
      "type": "string",
      "default": "REF"
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let config = SchemaValidatorsConfig.builder().propertyWalkListener(DefaultApplyingWalkListener()).build()

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        let inputNode = JsonValue.fromStr("{}")
        let result = schema.walk(inputNode, true)
        @Assert("{\"s\":\"S\",\"ref\":\"REF\"}", inputNode.toString())
        @Assert(true, result.getValidationMessages().isEmpty())
    }
}

class DefaultApplyingWalkListener <: JsonSchemaWalkListener {
    // cjlint-ignore -start !G.ITF.04
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        if (refEq(walkEvent.getInstanceNode(), NULL_NODE)) {
            var schema = walkEvent.getSchema()

            if (let Some(schemaRef) <- JsonSchemaRefs.from(schema)) {
                if (let Some(resolvedSchema) <- schemaRef.getSchema()) {
                    schema = resolvedSchema
                }
            }

            let defaultNode = schema.getSchemaNode().tryNestedField("default")
            if (let Some(defaultValue) <- defaultNode) {
                let parentPath = walkEvent.getInstanceLocation().parent()
                if (let Some(parentNode) <- JsonNodeUtil.get(walkEvent.getRootNode(), parentPath)) {
                    if (let Some(parentObj) <- parentNode.tryAsObject()) {
                        let propertyName = walkEvent.getInstanceLocation().last()
                        parentObj.put(StringCacheManager.intern(propertyName), defaultValue)
                    }
                }
            }
        }
        WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
    }
    // cjlint-ignore -end !G.ITF.04
}
