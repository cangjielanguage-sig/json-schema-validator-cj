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
import std.collection.HashMap
import std.collection.ArrayList
import jsonschemavalidator.walk.WalkFlow
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonSchemaWalkListenerMissingRequiredTest {
    @TestCase
    public func missingRequired(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "",
  "type": "object",
  "properties": {
    "s": {
      "type": "integer"
    },
    "ref": { "$ref": "#/$defs/r" }
  },
  "required": [ "s", "ref" ],

  "$defs": {
    "r": {
      "type": "string"
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let missingSchemaNode = HashMap<FCMPString, JsonValue>()
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES, MissingRequiredWalkListener(missingSchemaNode))
            .build()

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        let inputNode = JsonValue.fromStr("{}")
        let result = schema.walk(inputNode, true)
        @Assert(false, result.getValidationMessages().isEmpty())
        @Assert("{\"type\":\"integer\"}", missingSchemaNode.get(StringCacheManager.intern("s")).getOrThrow().toString())
        @Assert("{\"type\":\"string\"}", missingSchemaNode.get(StringCacheManager.intern("ref")).getOrThrow().toString())
    }
}

class MissingRequiredWalkListener <: JsonSchemaWalkListener {
    private let missingSchemaNode: HashMap<FCMPString, JsonValue>

    public init(missingSchemaNode: HashMap<FCMPString, JsonValue>) {
        this.missingSchemaNode = missingSchemaNode
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.01
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        let requiredNode = walkEvent.getSchema().getSchemaNode().tryNestedField("required")
        var requiredProperties = ArrayList<String>()

        if (let Some(required) <- requiredNode) {
            if (required.isJsArray()) {
                let array = required.asArray()
                if (array.size() > 0) {
                    for (i in 0..array.size()) {
                        if (let Some(fieldName) <- array.get(i)) {
                            if (let Some(str) <- fieldName.tryAsString()) {
                                requiredProperties.add(str)
                            }
                        }
                    }
                }
            }
        }

        if (requiredProperties.isEmpty()) {
            return WalkFlow.CONTINUE
        }

        for (i in 0..requiredProperties.size) {
            // cjlint-ignore -start !G.VAR.02
            let requiredProperty = requiredProperties[i]
            // cjlint-ignore -end !G.VAR.02
            let propertyNode = walkEvent.getInstanceNode().tryNestedField(requiredProperty)
            if (propertyNode.isNone()) {
                if (let Some(propertiesValidator) <- (walkEvent.getValidator() as PropertiesValidator)) {
                    if (let Some(propertySchema) <- propertiesValidator
                        .getSchemas()
                        .get(StringCacheManager.intern(requiredProperty))) {
                        var schema = propertySchema
                        if (let Some(schemaRef) <- JsonSchemaRefs.from(schema)) {
                            if (let Some(resolvedSchema) <- schemaRef.getSchema()) {
                                schema = resolvedSchema
                            }
                        }
                        missingSchemaNode[StringCacheManager.intern(requiredProperty)] = schema.getSchemaNode()
                    }
                }
            }
        }
        // cjlint-ignore -end !G.FUN.01
        WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
    }
    // cjlint-ignore -end !G.ITF.04
}
