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
import std.collection.ArrayList
import std.collection.HashMap

@Test
public class UnevaluatedPropertiesValidatorTest {
    @TestCase
    public func annotationsOnlyDroppedAtTheEndOfSchemaProcessing(): Unit {
        let schemaData = ##"
{
  "type": "object",
  "required": [
    "key1"
  ],
  "properties": {
    "key1": {
      "type": "string"
    },
    "key2": {
      "type": "string"
    },
    "key3": {
      "type": "string"
    }
  },
  "unevaluatedProperties": false
}
"##

        let inputData = ##"
{
    "key2": "value2",
    "key3": "value3",
    "key4": "value4"
}
"##

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        let messages = schema.validate(inputData, InputFormat.JSON)

        @Assert(2, messages.size)

        let messagesList = ArrayList<ValidationMessage>()
        for (message in messages) {
            messagesList.add(message)
        }

        @Assert("required", messagesList[0].getType())
        @Assert("key1", messagesList[0].getProperty())
        @Assert("unevaluatedProperties", messagesList[1].getType())
        @Assert("key4", messagesList[1].getProperty())
    }

    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func subschemaProcessing(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2019-09/schema",
  "$defs" : {
    "subschema": {
      "type": "object",
      "required": ["group"],
      "properties": {
        "group": {
          "type": "object",
          "additionalProperties": false,
          "required": ["parentprop"],
          "properties": {
            "parentprop": {
              "type": "string"
            }
          }
        }
      }
    }
  },
  "type": "object",
  "unevaluatedProperties": false,
  "allOf": [
    {"properties": { "group" : {"type":"object"} } },
    {"$ref": "#/$defs/subschema"}
  ],
  "required": ["childprop"],
  "properties": {
    "childprop": {
      "type": "string"
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let inputData = ##"
{
  "childprop": "something",
  "group": {
     "parentprop":"something",
     "notallowed": false
  }
}
"##

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V201909).getSchema(schemaData)
        let messages = schema.validate(inputData, InputFormat.JSON)

        @Assert(1, messages.size)

        let messagesList = ArrayList<ValidationMessage>()
        for (message in messages) {
            messagesList.add(message)
        }

        @Assert("additionalProperties", messagesList[0].getType())
        @Assert("notallowed", messagesList[0].getProperty())
    }
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public func unevaluatedPropertiesSchema(): Unit {
        let schemaData = ##"
{
  "oneOf": [
    { 
      "type" : "object" ,
      "properties" : {
        "prop" : { "type" : "integer" }
      }
    }
  ],
  "unevaluatedProperties" : { "type" : "string" }
}
"##

        let inputData = ##"
{
  "prop": 1,
  "group": {
     "parentprop":"something",
     "notallowed": false
  }
}
"##

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V201909).getSchema(schemaData)
        let messages = schema.validate(inputData, InputFormat.JSON)

        @Assert(1, messages.size)

        let messagesList = ArrayList<ValidationMessage>()
        for (message in messages) {
            messagesList.add(message)
        }

        @Assert("type", messagesList[0].getType())
        @Assert("/unevaluatedProperties/type", messagesList[0].getEvaluationPath().getOrThrow().toString())
    }

    @TestCase
    public func ref(): Unit {
        let schemaData = ##"
{
    "definitions": {
        "other": {
            "type": "object",
            "properties": {
                "surfboard": {
                    "type": "string"
                }
            }
        }
    },
    "allOf": [
        {
            "$ref": "#/definitions/other"
        },
        {
            "properties": {
                "wheels": {},
                "headlights": {}
            }
        },
        {
            "properties": {
                "pontoons": {}
            }
        },
        {
            "properties": {
                "wings": {}
            }
        }
    ],
    "unevaluatedProperties": false
}
"##

        let inputData = ##"{ "pontoons": {}, "wheels": {}, "surfboard": "2" }"##

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V201909).getSchema(schemaData)
        let messages = schema.validate(inputData, InputFormat.JSON)

        @Assert(0, messages.size)
    }

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func nestedRef(): Unit {
        let schemaData = ##"
{
  "$schema": "https://json-schema.org/draft/2019-09/schema",
  "type": "object",
  "allOf": [ { "$ref": "https://www.example.org/PrimaryDeviceConfiguration.json#PrimaryDeviceConfiguration" } ],
  "properties": {
    "__type": { "const": "dk.cachet.carp.common.application.devices.Smartphone" }
  },
  "unevaluatedProperties": false
}
"##

        let primaryDeviceConfiguration = ##"
{
  "$schema": "https://json-schema.org/draft/2019-09/schema",
    "PrimaryDeviceConfiguration": {
      "$anchor": "PrimaryDeviceConfiguration",
      "allOf": [ { "$ref": "DeviceConfiguration.json#DeviceConfiguration" } ],
      "properties": {
        "isPrimaryDevice": { "const": true }
      },
      "required": [ "isPrimaryDevice" ]
    }
  }
"##

        let deviceConfiguration = ##"
{
  "$schema": "https://json-schema.org/draft/2019-09/schema",
    "DeviceConfiguration": {
      "properties": {
        "roleName": { "type": "string" }
      }
    }
}
"##

        let schemas = HashMap<String, String>()
        schemas["https://www.example.org/PrimaryDeviceConfiguration.json"] = primaryDeviceConfiguration
        schemas["https://www.example.org/DeviceConfiguration.json"] = deviceConfiguration

        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .schemaLoaders(SchemaLoaders.builder().schemas(schemas))
            .build()

        let schema = factory.getSchema(schemaData)
        let inputData = ##"{ "isPrimaryDevice": true, "roleName": "hello" }"##

        let outputUnit = schema.validate(inputData, InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionContext =>
                executionContext.getExecutionConfig().setAnnotationCollectionEnabled(false)
                executionContext.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }

        @Assert(true, outputUnit.isValid())
    }
    // cjlint-ignore -end !G.OTH.03
    // cjlint-ignore -end !G.FUN.01
}
