package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.ArrayList
import std.collection.collectArrayList

@Test
public class DiscriminatorValidatorTest {

    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func discriminatorInArray(): Unit {
        let schemaData = ##"{
  "type" : "array",
  "items" : {
    "anyOf" : [ {
      "$ref" : "#/components/schemas/Kitchen"
    }, {
      "$ref" : "#/components/schemas/BedRoom"
    } ]
  },
  "components" : {
    "schemas" : {
      "Room" : {
        "type" : "object",
        "properties" : {
          "@type" : {
            "type" : "string"
          }
        },
        "required" : [ "@type" ],
        "discriminator" : {
          "propertyName" : "@type"
        }
      },
      "BedRoom" : {
        "type" : "object",
        "allOf" : [ {
          "$ref" : "#/components/schemas/Room"
        }, {
          "type" : "object",
          "properties" : {
            "numberOfBeds" : {
              "type" : "integer"
            }
          },
          "required" : [ "numberOfBeds" ]
        } ]
      },
      "Kitchen" : {
        "type" : "object",
        "allOf" : [ {
          "$ref" : "#/components/schemas/Room"
        }, {
          "type" : "object",
          "properties" : {
            "hasMicrowaveOven" : {
              "type" : "boolean"
            }
          },
          "required" : [ "hasMicrowaveOven" ]
        } ]
      }
    }
  }
}"##

        let inputData = ##"[ {
  "@type" : "Kitchen",
  "hasMicrowaveOven" : true
}, {
  "@type" : "BedRoom",
  "numberOfBeds" : 4
} ]"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages = schema.validate(inputData, InputFormat.JSON)
        for (m in messages) {
            println(">>>> TRACE discriminatorInArray error=${m.toString()}")
        }
        @Assert(true, messages.isEmpty())
    }

    @TestCase
    public func anyOfWithConfigEnabledButNoDiscriminator(): Unit {
        let schemaData = ##"
{
  "type": "object",
  "properties": {
    "intOrStringType": {
      "anyOf": [
        {
          "type": "integer"
        },
        {
          "type": "string"
        }
      ]
    }
  }
}
"##

        let inputData = ##"
{
  "intOrStringType": 4
}
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(true, messages.isEmpty())
    }

    @TestCase
    public func discriminatorInArrayInvalidDiscriminatorPropertyAnyOf(): Unit {
        let schemaData = ##"{
  "type": "array",
  "items": {
    "anyOf": [
      {
        "$ref": "#/components/schemas/Kitchen"
      },
      {
        "$ref": "#/components/schemas/BedRoom"
      }
    ]
  },
  "components": {
    "schemas": {
      "Room": {
        "type": "object",
        "properties": {
          "@type": {
            "type": "string"
          }
        },
        "required": [
          "@type"
        ],
        "discriminator": {
          "propertyName": "@type"
        }
      },
      "BedRoom": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "numberOfBeds": {
                "type": "integer"
              }
            },
            "required": [
              "numberOfBeds"
            ]
          }
        ]
      },
      "Kitchen": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "hasMicrowaveOven": {
                "type": "boolean"
              }
            },
            "required": [
              "hasMicrowaveOven"
            ]
          }
        ]
      }
    }
  }
}"##

        let inputData = ##"
[
  {
    "@type": "Kitchen",
    "hasMicrowaveOven": true
  },
  {
    "@type": "BedRooooom",
    "numberOfBeds": 4
  }
]
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(1, messages.size)
    }

    @TestCase
    public func discriminatorInArrayInvalidDiscriminatorPropertyOneOf(): Unit {
        let schemaData = ##"
{
  "type" : "array",
  "items" : {
    "oneOf" : [ {
      "$ref" : "#/components/schemas/Kitchen"
    }, {
      "$ref" : "#/components/schemas/BedRoom"
    } ]
  },
  "components" : {
    "schemas" : {
      "Room" : {
        "type" : "object",
        "properties" : {
          "@type" : {
            "type" : "string"
          }
        },
        "required" : [ "@type" ],
        "discriminator" : {
          "propertyName" : "@type"
        }
      },
      "BedRoom" : {
        "type" : "object",
        "allOf" : [ {
          "$ref" : "#/components/schemas/Room"
        }, {
          "type" : "object",
          "properties" : {
            "numberOfBeds" : {
              "type" : "integer"
            }
          },
          "required" : [ "numberOfBeds" ]
        } ]
      },
      "Kitchen" : {
        "type" : "object",
        "allOf" : [ {
          "$ref" : "#/components/schemas/Room"
        }, {
          "type" : "object",
          "properties" : {
            "hasMicrowaveOven" : {
              "type" : "boolean"
            }
          },
          "required" : [ "hasMicrowaveOven" ]
        } ]
      }
    }
  }
}"##

        let inputData = ##"
[
  {
    "@type" : "Kitchen",
    "hasMicrowaveOven" : true
  },
  {
    "@type" : "BedRooooom",
    "numberOfBeds" : 4
  }
]"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(1, messages.size)
    }

    @TestCase
    public func discriminatorInArrayOneOfShouldOnlyReportErrorsInMatchingDiscriminator(): Unit {
        let schemaData = ##"
{
  "type": "array",
  "items": {
    "oneOf": [
      {
        "$ref": "#/components/schemas/Kitchen"
      },
      {
        "$ref": "#/components/schemas/BedRoom"
      }
    ]
  },
  "components": {
    "schemas": {
      "Room": {
        "type": "object",
        "properties": {
          "@type": {
            "type": "string"
          }
        },
        "required": [
          "@type"
        ],
        "discriminator": {
          "propertyName": "@type"
        }
      },
      "BedRoom": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "numberOfBeds": {
                "type": "integer"
              }
            },
            "required": [
              "numberOfBeds"
            ]
          }
        ]
      },
      "Kitchen": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "hasMicrowaveOven": {
                "type": "boolean"
              }
            },
            "required": [
              "hasMicrowaveOven"
            ]
          }
        ]
      }
    }
  }
}
"##

        let inputData = ##"
[
  {
    "@type": "Kitchen",
    "hasMicrowaveOven": true
  },
  {
    "@type": "BedRoom",
    "incorrectProperty": 4
  }
]
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages = ArrayList<ValidationMessage>()
        for (m in schema.validate(inputData, InputFormat.JSON)) {
            messages.add(m)
        }
        @Assert(2, messages.size)
        @Assert(Option<String>.Some("oneOf"), messages.get(0).getOrThrow().getType())
        @Assert(Option<String>.Some("required"), messages.get(1).getOrThrow().getType())
        @Assert(Option<String>.Some("numberOfBeds"), messages.get(1).getOrThrow().getProperty())
    }

    @TestCase
    public func discriminatorInOneOfShouldOnlyReportErrorsInMatchingDiscriminator(): Unit {
        let schemaData = ##"
{
  "type": "array",
  "items": {
    "oneOf": [
      {
        "$ref": "#/components/schemas/Kitchen"
      },
      {
        "$ref": "#/components/schemas/BedRoom"
      }
    ],
    "discriminator": {
      "propertyName": "@type"
    }
  },
  "components": {
    "schemas": {
      "Room": {
        "type": "object",
        "properties": {
          "@type": {
            "type": "string"
          }
        },
        "required": [
          "@type"
        ]
      },
      "BedRoom": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "numberOfBeds": {
                "type": "integer"
              }
            },
            "required": [
              "numberOfBeds"
            ]
          }
        ]
      },
      "Kitchen": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "hasMicrowaveOven": {
                "type": "boolean"
              }
            },
            "required": [
              "hasMicrowaveOven"
            ]
          }
        ]
      }
    }
  }
}
"##

        let inputData = ##"
[
  {
    "@type": "Kitchen",
    "hasMicrowaveOven": true
  },
  {
    "@type": "BedRoom",
    "incorrectProperty": 4
  }
]
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(2, messages.size)
        let list = ArrayList<ValidationMessage>()
        for (m in messages) {
            list.add(m)
        }
        @Assert(Option<String>.Some("oneOf"), list.get(0).getOrThrow().getType())
        @Assert(Option<String>.Some("required"), list.get(1).getOrThrow().getType())
        @Assert(Option<String>.Some("numberOfBeds"), list.get(1).getOrThrow().getProperty())
    }

    @TestCase
    public func discriminatorMappingInOneOfShouldOnlyReportErrorsInMatchingDiscriminator(): Unit {
        let schemaData = ##"
{
  "type": "array",
  "items": {
    "oneOf": [
      {
        "$ref": "#/components/schemas/Kitchen"
      },
      {
        "$ref": "#/components/schemas/BedRoom"
      }
    ],
    "discriminator": {
      "propertyName": "@type",
      "mapping": {
        "kitchen": "#/components/schemas/Kitchen",
        "bedroom": "#/components/schemas/BedRoom"
      }
    }
  },
  "components": {
    "schemas": {
      "Room": {
        "type": "object",
        "properties": {
          "@type": {
            "type": "string"
          }
        },
        "required": [
          "@type"
        ]
      },
      "BedRoom": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "numberOfBeds": {
                "type": "integer"
              }
            },
            "required": [
              "numberOfBeds"
            ]
          }
        ]
      },
      "Kitchen": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "hasMicrowaveOven": {
                "type": "boolean"
              }
            },
            "required": [
              "hasMicrowaveOven"
            ]
          }
        ]
      }
    }
  }
}
"##

        let inputData = ##"
[
  {
    "@type": "kitchen",
    "hasMicrowaveOven": true
  },
  {
    "@type": "bedroom",
    "incorrectProperty": 4
  }
]
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages2 = ArrayList<ValidationMessage>()
        for (m in schema.validate(inputData, InputFormat.JSON)) {
            messages2.add(m)
        }
        @Assert(2, messages2.size)
        @Assert(Option<String>.Some("oneOf"), messages2.get(0).getOrThrow().getType())
        @Assert(Option<String>.Some("required"), messages2.get(1).getOrThrow().getType())
        @Assert(Option<String>.Some("numberOfBeds"), messages2.get(1).getOrThrow().getProperty())
    }

    @TestCase
    public func oneOfMissingDiscriminatorValue(): Unit {
        let schemaData = ##"{
  "type": "object",
  "discriminator": { "propertyName": "name" },
  "oneOf": [
    {
      "$ref": "#/defs/Foo"
    },
    {
      "$ref": "#/defs/Bar"
    }
  ],
  "defs": {
    "Foo": {
      "type": "object",
      "properties": {
        "name": {
          "const": "Foo"
        }
      },
      "required": [ "name" ],
      "additionalProperties": false
    },
    "Bar": {
      "type": "object",
      "properties": {
        "name": {
          "const": "Bar"
        }
      },
      "required": [ "name" ],
      "additionalProperties": false
    }
  }
}"##

        let inputData = ##"{}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages3 = ArrayList<ValidationMessage>()
        for (m in schema.validate(inputData, InputFormat.JSON)) {
            messages3.add(m)
        }
        @Assert(3, messages3.size)
        @Assert(Option<String>.Some("oneOf"), messages3.get(0).getOrThrow().getType())
        @Assert(Option<String>.Some("required"), messages3.get(1).getOrThrow().getType())
        @Assert(Option<String>.Some("required"), messages3.get(2).getOrThrow().getType())
    }

    @TestCase
    public func anyOfMissingDiscriminatorValue(): Unit {
        let schemaData = ##"
{
  "type": "array",
  "items": {
    "anyOf": [
      {
        "$ref": "#/components/schemas/Kitchen"
      },
      {
        "$ref": "#/components/schemas/BedRoom"
      }
    ]
  },
  "components": {
    "schemas": {
      "Room": {
        "type": "object",
        "properties": {
          "@type": {
            "type": "string"
          }
        },
        "required": [
          "@type"
        ],
        "discriminator": {
          "propertyName": "@type"
        }
      },
      "BedRoom": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "numberOfBeds": {
                "type": "integer"
              }
            },
            "required": [
              "numberOfBeds"
            ]
          }
        ]
      },
      "Kitchen": {
        "type": "object",
        "allOf": [
          {
            "$ref": "#/components/schemas/Room"
          },
          {
            "type": "object",
            "properties": {
              "hasMicrowaveOven": {
                "type": "boolean"
              }
            },
            "required": [
              "hasMicrowaveOven"
            ]
          }
        ]
      }
    }
  }
}
"##

        let inputData = ##"
[
  {
    "hasMicrowaveOven": true
  },
  {
    "@type": "BedRoom",
    "numberOfBeds": 4
  }
]
"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().discriminatorKeywordEnabled(true).build()
        let schema = factory.getSchema(schemaData, config)
        let messages4 = ArrayList<ValidationMessage>()
        for (m in schema.validate(inputData, InputFormat.JSON)) {
            messages4.add(m)
        }
        @Assert(Option<String>.Some("required"), messages4.get(0).getOrThrow().getType())
    }
    // cjlint-ignore -end !G.FUN.01
}
