package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import jsonschemavalidator.walk.WalkFlow
import std.collection.Set
import std.collection.HashSet
import stdxlocal.encoding.json.JsonValue
import stdxlocal.StringCacheManager

@Test
public class PropertiesValidatorWalkTest {
    private static let FACTORY = JsonSchemaFactory.getInstance(VersionFlag.V7)

    @TestCase
    public func shouldWalkKeywordWithValidation(): Unit {
        let properties = HashSet<JsonNodePath>()
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES, KeywordWalkListener(properties))
            .build()
        let schema = FACTORY.getSchema(SCHEMA_DATA_1, config)
        let data = JsonValue.fromStr(TEST_DATA_1)
        let result = schema.walk(data, true)

        let expectedPaths = HashSet<String>(
            [
                "/properties",
                "/properties/tags/items/0/properties"
            ]
        )
        let actualPaths = HashSet<String>()
        for (path in properties) {
            actualPaths.add(path.toString())
        }
        @Assert(expectedPaths, actualPaths)
        @Assert(1, result.getValidationMessages().size)
    }

    @TestCase
    public func shouldWalkPropertiesWithValidation(): Unit {
        let properties = HashSet<JsonNodePath>()
        let config = SchemaValidatorsConfig.builder().propertyWalkListener(PropertyWalkListener(properties)).build()
        let schema = FACTORY.getSchema(SCHEMA_DATA_1, config)
        let data = JsonValue.fromStr(TEST_DATA_1)
        let result = schema.walk(data, true)

        let expectedPaths = HashSet<String>(
            [
                "/properties/tags",
                "/properties/tags/items/0/properties/category",
                "/properties/tags/items/0/properties/value"
            ]
        )
        let actualPaths = HashSet<String>()
        for (path in properties) {
            actualPaths.add(path.toString())
        }
        @Assert(expectedPaths, actualPaths)
        @Assert(1, result.getValidationMessages().size)
    }

    @TestCase
    public func shouldWalkWithValidation(): Unit {
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES, Walker())
            .build()
        let schema = FACTORY.getSchema(SCHEMA_DATA_2, config)
        let jsonData = JsonValue.fromStr(TEST_DATA_2)
        let result = schema.walk(jsonData, true)
        @Assert(true, result.getValidationMessages().isEmpty())
    }

    // cjlint-ignore -start !G.OTH.03
    private static const SCHEMA_DATA_1 = ##"
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "title": "default_schema",
  "description": "Default Description",
  "properties": {
    "tags": {
      "type": "array",
      "items": [
        {
          "type": "object",
          "properties": {
            "value" : {
              "type": "string"
            },
            "category" : {
              "type": "string"
            }
          },
          "required": [ "value" ]
        }
      ]
    }
  },
  "required": [ "tags" ]
}
"##
    private static const TEST_DATA_1 = ##"
{
"tags": [
  {
    "category": "book"
  },
  {
    "value": "2",
    "category": "book"
  },
  {
    "value": "3",
    "category": "book"
  },
  {
    "value": "4",
    "category": "book"
  }
]
}
"##

    private static const SCHEMA_DATA_2 = ##"
{
    "$schema": "http://json-schema.org/draft-07/schema#",
    "$id": "http://json-schema.org/draft-07/schema#",
    "title": "Core schema meta-schema",
    "definitions": {
        "schemaArray": {
            "type": "array",
            "minItems": 1,
            "items": { "$ref": "#" }
        },
        "nonNegativeInteger": {
            "type": "integer",
            "minimum": 0
        },
        "nonNegativeIntegerDefault0": {
            "allOf": [
                { "$ref": "#/definitions/nonNegativeInteger" },
                { "default": 0 }
            ]
        },
        "simpleTypes": {
            "enum": [
                "array",
                "boolean",
                "integer",
                "null",
                "number",
                "object",
                "string"
            ]
        },
        "stringArray": {
            "type": "array",
            "items": { "type": "string" },
            "uniqueItems": true,
            "default": []
        }
    },
    "type": ["object", "boolean"],
    "properties": {
        "$id": {
            "type": "string",
            "format": "uri-reference"
        },
        "$schema": {
            "type": "string",
            "format": "uri"
        },
        "$ref": {
            "type": "string",
            "format": "uri-reference"
        },
        "$comment": {
            "type": "string"
        },
        "title": {
            "type": "string"
        },
        "description": {
            "type": "string"
        },
        "default": true,
        "readOnly": {
            "type": "boolean",
            "default": false
        },
        "writeOnly": {
            "type": "boolean",
            "default": false
        },
        "examples": {
            "type": "array",
            "items": true
        },
        "multipleOf": {
            "type": "number",
            "exclusiveMinimum": 0
        },
        "maximum": {
            "type": "number"
        },
        "exclusiveMaximum": {
            "type": "number"
        },
        "minimum": {
            "type": "number"
        },
        "exclusiveMinimum": {
            "type": "number"
        },
        "maxLength": { "$ref": "#/definitions/nonNegativeInteger" },
        "minLength": { "$ref": "#/definitions/nonNegativeIntegerDefault0" },
        "pattern": {
            "type": "string",
            "format": "regex"
        },
        "additionalItems": { "$ref": "#" },
        "items": {
            "anyOf": [
                { "$ref": "#" },
                { "$ref": "#/definitions/schemaArray" }
            ],
            "default": true
        },
        "maxItems": { "$ref": "#/definitions/nonNegativeInteger" },
        "minItems": { "$ref": "#/definitions/nonNegativeIntegerDefault0" },
        "uniqueItems": {
            "type": "boolean",
            "default": false
        },
        "contains": { "$ref": "#" },
        "maxProperties": { "$ref": "#/definitions/nonNegativeInteger" },
        "minProperties": { "$ref": "#/definitions/nonNegativeIntegerDefault0" },
        "required": { "$ref": "#/definitions/stringArray" },
        "additionalProperties": { "$ref": "#" },
        "definitions": {
            "type": "object",
            "additionalProperties": { "$ref": "#" },
            "default": {}
        },
        "properties": {
            "type": "object",
            "additionalProperties": { "$ref": "#" },
            "default": {}
        },
        "patternProperties": {
            "type": "object",
            "additionalProperties": { "$ref": "#" },
            "propertyNames": { "format": "regex" },
            "default": {}
        },
        "dependencies": {
            "type": "object",
            "additionalProperties": {
                "anyOf": [
                    { "$ref": "#" },
                    { "$ref": "#/definitions/stringArray" }
                ]
            }
        },
        "propertyNames": { "$ref": "#" },
        "const": true,
        "enum": {
            "type": "array",
            "items": true,
            "minItems": 1,
            "uniqueItems": true
        },
        "type": {
            "anyOf": [
                { "$ref": "#/definitions/simpleTypes" },
                {
                    "type": "array",
                    "items": { "$ref": "#/definitions/simpleTypes" },
                    "minItems": 1,
                    "uniqueItems": true
                }
            ]
        },
        "format": { "type": "string" },
        "contentMediaType": { "type": "string" },
        "contentEncoding": { "type": "string" },
        "if": { "$ref": "#" },
        "then": { "$ref": "#" },
        "else": { "$ref": "#" },
        "allOf": { "$ref": "#/definitions/schemaArray" },
        "anyOf": { "$ref": "#/definitions/schemaArray" },
        "oneOf": { "$ref": "#/definitions/schemaArray" },
        "not": { "$ref": "#" }
    },
    "default": true
}
"##

    private static const TEST_DATA_2 = ##"
{
    "type": "object",
    "properties": {
        "name": {
            "type": "string"
        }
    }
}
"##
    // cjlint-ignore -end !G.OTH.03
}

// cjlint-ignore -start !G.ITF.04
class KeywordWalkListener <: JsonSchemaWalkListener {
    private let properties: HashSet<JsonNodePath>

    init(properties: HashSet<JsonNodePath>) {
        this.properties = properties
    }

    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        properties.add(
            walkEvent.getSchema().getEvaluationPath().append(StringCacheManager.intern(walkEvent.getKeyword())))
        return WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }
}

class PropertyWalkListener <: JsonSchemaWalkListener {
    private let properties: HashSet<JsonNodePath>

    init(properties: HashSet<JsonNodePath>) {
        this.properties = properties
    }

    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        properties.add(walkEvent.getSchema().getEvaluationPath())
        return WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }
}

/**
 * Example NOP walker
 */
class Walker <: JsonSchemaWalkListener {
    public func onWalkStart(_: WalkEvent): WalkFlow {
        return WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }
}
// cjlint-ignore -end !G.ITF.04
