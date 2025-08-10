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
public class OneOfValidatorTest {
    @TestCase
    public func oneOfMultiple(): Unit {
        let schemaData = ##"
{
  "oneOf": [
    { 
      "type" : "object" ,
      "properties" : {
        "hello" : { "type" : "string" }
      },
      "additionalProperties" : false
    },
    { 
      "type" : "object" ,
      "properties" : {
        "world" : { "type" : "string" }
      },
      "additionalProperties" : { "type" : "string" }
    },
    { 
      "type" : "object" ,
      "properties" : {
        "fox" : { "type" : "string" }
      },
      "additionalProperties" : { "type" : "string" }
    }
  ]
}
"##

        let inputData = ##"
{
  "fox" : "test",
  "world" : "test"
}
"##

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        let messages = schema.validate(inputData, InputFormat.JSON)

        @Assert(3, messages.size)

        let messagesList = ArrayList<ValidationMessage>()
        for (message in messages) {
            messagesList.add(message)
        }

        @Assert("oneOf", messagesList[0].getType())
        @Assert("", messagesList[0].getInstanceLocation().getOrThrow().toString())
        @Assert("/oneOf", messagesList[0].getEvaluationPath().getOrThrow().toString())
        @Assert(": must be valid to one and only one schema, but 2 are valid with indexes '1, 2'", messagesList[0].getMessage())
    }

    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func oneOfZero(): Unit {
        let schemaData = ##"
{
  "oneOf": [
    { 
      "type" : "object" ,
      "properties" : {
        "hello" : { "type" : "string" }
      },
      "additionalProperties" : false
    },
    { 
      "type" : "object" ,
      "properties" : {
        "world" : { "type" : "string" }
      },
      "additionalProperties" : { "type" : "string" }
    },
    { 
      "type" : "object" ,
      "properties" : {
        "fox" : { "type" : "string" }
      },
      "additionalProperties" : { "type" : "string" }
    }
  ]
}
"##

        let inputData = ##"
{
  "test" : 1
}
"##

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        let messages = schema.validate(inputData, InputFormat.JSON)

        @Assert(4, messages.size)

        let messagesList = ArrayList<ValidationMessage>()
        for (message in messages) {
            messagesList.add(message)
        }

        @Assert("oneOf", messagesList[0].getType())
        @Assert("", messagesList[0].getInstanceLocation().getOrThrow().toString())
        @Assert("/oneOf", messagesList[0].getEvaluationPath().getOrThrow().toString())
        @Assert(": must be valid to one and only one schema, but 0 are valid", messagesList[0].getMessage())

        @Assert("additionalProperties", messagesList[1].getType())
        @Assert("", messagesList[1].getInstanceLocation().getOrThrow().toString())
        @Assert("/oneOf/0/additionalProperties", messagesList[1].getEvaluationPath().getOrThrow().toString())

        @Assert("type", messagesList[2].getType())
        @Assert("/test", messagesList[2].getInstanceLocation().getOrThrow().toString())
        @Assert("/oneOf/1/additionalProperties/type", messagesList[2].getEvaluationPath().getOrThrow().toString())

        @Assert("type", messagesList[3].getType())
        @Assert("/test", messagesList[3].getInstanceLocation().getOrThrow().toString())
        @Assert("/oneOf/2/additionalProperties/type", messagesList[3].getEvaluationPath().getOrThrow().toString())
    }

    @TestCase
    public func invalidTypeShouldThrowJsonSchemaException(): Unit {
        let schemaData = ##"
{
  "$defs": {
    "User": true
  },
  "oneOf": {
    "$ref": "#/defs/User"
  }
}
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)

        try {
            factory.getSchema(schemaData)
            @Fail("Expected JsonSchemaException")
        } catch (ex: JsonSchemaException) {
            @Assert("type", ex.getValidationMessage().getOrThrow().getMessageKey())
        }
    }

    @TestCase
    public func invalidSwaggerIoExample(): Unit {
        let document = ##"
{
  "paths": {
    "/pets": {
      "patch": {
        "requestBody": {
          "content": {
            "application/json": {
              "schema": {
                "oneOf": [
                  { "$ref": "#/components/schemas/Cat" },
                  { "$ref": "#/components/schemas/Dog" }
                ]
              }
            }
          }
        },
        "responses": {
          "200": {
            "description": "Updated"
          }
        }
      }
    }
  },
  "components": {
    "schemas": {
      "Dog": {
        "type": "object",
        "properties": {
          "bark": {
            "type": "boolean"
          },
          "breed": {
            "type": "string",
            "enum": ["Dingo", "Husky", "Retriever", "Shepherd"]
          }
        }
      },
      "Cat": {
        "type": "object",
        "properties": {
          "hunts": {
            "type": "boolean"
          },
          "age": {
            "type": "integer"
          }
        }
      }
    }
  }
}
"##

        // cjlint-ignore -start !G.OTH.03
        let schemas = HashMap<String, String>()
        schemas["http://example.org/example.yaml"] = document

        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V202012))
            .schemaLoaders(SchemaLoaders.builder().schemas(schemas))
            .build()

        let schema = factory.getSchema(
            SchemaLocation.of(
                "http://example.org/example.yaml#/paths/~1pets/patch/requestBody/content/application~1json/schema"))
        // cjlint-ignore -end !G.OTH.03

        let example1 = ##"
{
  "bark": true,
  "breed": "Dingo" 
}
"##
        @Assert(false, schema.validate(example1, InputFormat.JSON, OutputFormats.BOOLEAN))

        let example2 = ##"
{
  "bark": true,
  "hunts": true
}
"##
        @Assert(false, schema.validate(example2, InputFormat.JSON, OutputFormats.BOOLEAN))

        let example3 = ##"
{
  "bark": true,
  "hunts": true,
  "breed": "Husky",
  "age": 3      
}
"##
        @Assert(false, schema.validate(example3, InputFormat.JSON, OutputFormats.BOOLEAN))
    }

    @TestCase
    public func fixedSwaggerIoExample(): Unit {
        let document = ##"
{
  "paths": {
    "/pets": {
      "patch": {
        "requestBody": {
          "content": {
            "application/json": {
              "schema": {
                "oneOf": [
                  { "$ref": "#/components/schemas/Cat" },
                  { "$ref": "#/components/schemas/Dog" }
                ]
              }
            }
          }
        },
        "responses": {
          "200": {
            "description": "Updated"
          }
        }
      }
    }
  },
  "components": {
    "schemas": {
      "Dog": {
        "type": "object",
        "properties": {
          "bark": {
            "type": "boolean"
          },
          "breed": {
            "type": "string",
            "enum": ["Dingo", "Husky", "Retriever", "Shepherd"]
          }
        },
        "required": ["bark"]
      },
      "Cat": {
        "type": "object",
        "properties": {
          "hunts": {
            "type": "boolean"
          },
          "age": {
            "type": "integer"
          }
        },
        "required": ["hunts"]
      }
    }
  }
}
"##

        // cjlint-ignore -start !G.OTH.03
        let schemas = HashMap<String, String>()
        schemas["http://example.org/example.yaml"] = document

        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V202012))
            .schemaLoaders(SchemaLoaders.builder().schemas(schemas))
            .build()

        let schema = factory.getSchema(
            SchemaLocation.of(
                "http://example.org/example.yaml#/paths/~1pets/patch/requestBody/content/application~1json/schema"))
        // cjlint-ignore -end !G.OTH.03

        let example1 = ##"
{
  "bark": true,
  "breed": "Dingo" 
}
"##
        @Assert(true, schema.validate(example1, InputFormat.JSON, OutputFormats.BOOLEAN))

        let example2 = ##"
{
  "hunts": true,
  "age": 3
}
"##
        @Assert(true, schema.validate(example2, InputFormat.JSON, OutputFormats.BOOLEAN))

        let example3 = ##"
{
  "bark": true,
  "hunts": true,
  "breed": "Husky",
  "age": 3      
}
"##
        @Assert(false, schema.validate(example3, InputFormat.JSON, OutputFormats.BOOLEAN))
    }

    @TestCase
    public func oneOfDiscriminatorEnabled(): Unit {
        let schemaData = ##"
{
  "oneOf": [
    {
      "type": "string"
    },
    {
      "type": "number"
    }
  ]
}
"##
        let schema = JsonSchemaFactory
            .getInstance(VersionFlag.V202012)
            .getSchema(schemaData, SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build())
        let inputData = "{}"
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(3, messages.size)
    }

    @TestCase
    public func oneOfDiscriminatorEnabledWithDiscriminator(): Unit {
        let schemaData = ##"
{
  "discriminator": {
    "propertyName": "type",
    "mapping": {
      "string": "#/$defs/string",
      "number": "#/$defs/number"
    }
  },
  "oneOf": [
    {
      "$ref": "#/$defs/string"
    },
    {
      "$ref": "#/$defs/number"
    }
  ],
  "$defs": {
    "string": {
      "properties": {
        "type": {
          "type": "string"
        },
        "value": {
          "type": "string"
        }
      }
    },
    "number": {
      "properties": {
        "type": {
          "type": "string"
        },
        "value": {
          "type": "number"
        }
      }
    }
  }
}
"##
        let schema = JsonSchemaFactory
            .getInstance(VersionFlag.V202012)
            .getSchema(schemaData, SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build())

        let inputData = ##"
{
  "type": "number",
  "value": 1
}
"##
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(0, messages.size)

        let inputData2 = ##"
{
  "type": "number",
  "value": {}
}
"##
        let messages2 = schema.validate(inputData2, InputFormat.JSON)
        @Assert(2, messages2.size)

        let schema2 = JsonSchemaFactory
            .getInstance(VersionFlag.V202012)
            .getSchema(schemaData, SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(false).build())
        let messages3 = schema2.validate(inputData2, InputFormat.JSON)
        @Assert(3, messages3.size)
    }

    @TestCase
    public func oneOfDiscriminatorEnabledWithDiscriminatorInSubclass(): Unit {
        let schemaData = ##"
{
  "oneOf" : [ {
    "$ref" : "#/$defs/string"
  }, {
    "$ref" : "#/$defs/number"
  } ],
  "$defs" : {
    "typed" : {
      "discriminator" : {
        "propertyName" : "type",
        "mapping" : {
          "string" : "#/$defs/string",
          "number" : "#/$defs/number"
        }
      }
    },
    "string" : {
      "allOf" : [ {
        "$ref" : "#/$defs/typed"
      }, {
        "properties" : {
          "type" : {
            "type" : "string"
          },
          "value" : {
            "type" : "string"
          }
        }
      } ]
    },
    "number" : {
      "allOf" : [ {
        "$ref" : "#/$defs/typed"
      }, {
        "properties" : {
          "type" : {
            "type" : "string"
          },
          "value" : {
            "type" : "number"
          }
        }
      } ]
    }
  }
}"##
        let schema = JsonSchemaFactory
            .getInstance(VersionFlag.V202012)
            .getSchema(schemaData, SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build())

        let inputData = ##"
{
  "type" : "number",
  "value" : 1
}"##
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(0, messages.size)

        let inputData2 = ##"
{
  "type" : "number",
  "value" : { }
}
"##
        let messages2 = schema.validate(inputData2, InputFormat.JSON)
        for (m in messages2) {
            println("DBG_ONEOF_SUBCLASS_MESSAGE")
            println(m.getType())
            println(m.getMessage())
            println(m.getEvaluationPath().getOrThrow().toString())
            println(m.getInstanceLocation().getOrThrow().toString())
        }
        @Assert(2, messages2.size)

        let schema2 = JsonSchemaFactory
            .getInstance(VersionFlag.V202012)
            .getSchema(schemaData, SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(false).build())
        let messages3 = schema2.validate(inputData2, InputFormat.JSON)
        @Assert(3, messages3.size)
    }

    @TestCase
    public func walkValidationWithNullNodeShouldNotValidate(): Unit {
        let schemaContents = ##"
{
    "type": "object",
    "properties": {
        "prop1": {
            "oneOf": [
                {
                "type": "string"
                },
                {
                "type": "integer"
                }
            ]
        }
    },
    "additionalProperties": false
}
"##

        let jsonContents = "{}"

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(schemaContents)
        let result = schema.walk(jsonContents, InputFormat.JSON, true)
        @Assert(true, result.getValidationMessages().isEmpty())
    }
    // cjlint-ignore -end !G.FUN.01

}
