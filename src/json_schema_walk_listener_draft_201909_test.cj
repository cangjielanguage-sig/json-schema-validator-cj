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
import std.collection.HashMap
import stdxlocal.StringCacheManager
import jsonschemavalidator.walk.WalkFlow

@Test
public class JsonSchemaWalkListenerDraft201909Test {
    private let schemas = HashMap<String, String>()

    init() {
        setupSchemas()
    }

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func draft201909(): Unit {
        let factory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .schemaLoaders(SchemaLoaders.builder().schemas(schemas))
            .build()
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES, KeywordWalkEventCollector201909())
            .build()
        let schema = factory.getSchema(SchemaLocation.of(SchemaId.V201909), config)
        let inputData = ##"
{
  "$schema": "https://json-schema.org/draft/2019-09/schema",
  "type": "object",
  "properties": {
    "kebab-case": {
      "type": "string"
    },
    "snake_case": {
      "type": "string"
    },
    "a": {
      "type": "string"
    }
  }
}
"##
        let result = schema.walk(inputData, InputFormat.JSON, true)
        @Assert(true, result.getValidationMessages().isEmpty())

        if (let Some(CollectorMapValue.ArrayListValueOfWalkEvent(propertyKeywords)) <- result
            .getExecutionContext()
            .getCollectorContext()
            .getCollectorMap()
            .get("propertyKeywords")) {
            @Assert(28, propertyKeywords.size)

            @Assert("", propertyKeywords[0].getInstanceLocation().toString())
            @Assert("/properties", propertyKeywords[0].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[0].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/schema#/properties", propertyKeywords[0].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[0].getKeyword())).toString())

            @Assert("", propertyKeywords[1].getInstanceLocation().toString())
            @Assert("/allOf/0/$ref/properties", propertyKeywords[1].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[1].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/core#/properties", propertyKeywords[1].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[1].getKeyword())).toString())

            @Assert("", propertyKeywords[2].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties", propertyKeywords[2].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[2].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/applicator#/properties", propertyKeywords[2].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[2].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[3].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/properties", propertyKeywords[3].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[3].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/schema#/properties", propertyKeywords[3].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[3].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[4].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/0/$ref/properties", propertyKeywords[4].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[4].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/core#/properties", propertyKeywords[4].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[4].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[5].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/1/$ref/properties", propertyKeywords[5].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[5].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/applicator#/properties", propertyKeywords[5].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[5].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[6].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/2/$ref/properties", propertyKeywords[6].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[6].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/validation#/properties", propertyKeywords[6].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[6].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[7].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/3/$ref/properties", propertyKeywords[7].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[7].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/meta-data#/properties", propertyKeywords[7].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[7].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[8].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/4/$ref/properties", propertyKeywords[8].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[8].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/format#/properties", propertyKeywords[8].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[8].getKeyword())).toString())

            @Assert("/properties/kebab-case", propertyKeywords[9].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/5/$ref/properties", propertyKeywords[9].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[9].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/content#/properties", propertyKeywords[9].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[9].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[10].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/properties", propertyKeywords[10].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[10].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/schema#/properties", propertyKeywords[10].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[10].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[11].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/0/$ref/properties", propertyKeywords[11].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[11].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/core#/properties", propertyKeywords[11].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[11].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[12].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/1/$ref/properties", propertyKeywords[12].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[12].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/applicator#/properties", propertyKeywords[12].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[12].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[13].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/2/$ref/properties", propertyKeywords[13].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[13].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/validation#/properties", propertyKeywords[13].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[13].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[14].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/3/$ref/properties", propertyKeywords[14].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[14].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/meta-data#/properties", propertyKeywords[14].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[14].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[15].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/4/$ref/properties", propertyKeywords[15].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[15].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/format#/properties", propertyKeywords[15].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[15].getKeyword())).toString())

            @Assert("/properties/snake_case", propertyKeywords[16].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/5/$ref/properties", propertyKeywords[16].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[16].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/content#/properties", propertyKeywords[16].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[16].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[17].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/properties", propertyKeywords[17].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[17].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/schema#/properties", propertyKeywords[17].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[17].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[18].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/0/$ref/properties", propertyKeywords[18].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[18].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/core#/properties", propertyKeywords[18].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[18].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[19].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/1/$ref/properties", propertyKeywords[19].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[19].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/applicator#/properties", propertyKeywords[19].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[19].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[20].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/2/$ref/properties", propertyKeywords[20].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[20].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/validation#/properties", propertyKeywords[20].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[20].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[21].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/3/$ref/properties", propertyKeywords[21].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[21].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/meta-data#/properties", propertyKeywords[21].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[21].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[22].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/4/$ref/properties", propertyKeywords[22].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[22].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/format#/properties", propertyKeywords[22].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[22].getKeyword())).toString())

            @Assert("/properties/a", propertyKeywords[23].getInstanceLocation().toString())
            @Assert("/allOf/1/$ref/properties/properties/additionalProperties/$recursiveRef/allOf/5/$ref/properties", propertyKeywords[23].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[23].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/content#/properties", propertyKeywords[23].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[23].getKeyword())).toString())

            @Assert("", propertyKeywords[24].getInstanceLocation().toString())
            @Assert("/allOf/2/$ref/properties", propertyKeywords[24].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[24].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/validation#/properties", propertyKeywords[24].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[24].getKeyword())).toString())

            @Assert("", propertyKeywords[25].getInstanceLocation().toString())
            @Assert("/allOf/3/$ref/properties", propertyKeywords[25].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[25].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/meta-data#/properties", propertyKeywords[25].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[25].getKeyword())).toString())

            @Assert("", propertyKeywords[26].getInstanceLocation().toString())
            @Assert("/allOf/4/$ref/properties", propertyKeywords[26].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[26].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/format#/properties", propertyKeywords[26].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[26].getKeyword())).toString())

            @Assert("", propertyKeywords[27].getInstanceLocation().toString())
            @Assert("/allOf/5/$ref/properties", propertyKeywords[27].getSchema().getEvaluationPath().append(StringCacheManager.intern(propertyKeywords[27].getKeyword())).toString())
            @Assert("https://json-schema.org/draft/2019-09/meta/content#/properties", propertyKeywords[27].getSchema().getSchemaLocation().append(StringCacheManager.intern(propertyKeywords[27].getKeyword())).toString())
        } else {
            @Fail("propertyKeywords not found")
        }
    }

    func setupSchemas() {
        // Local schemas map to avoid network loading
        schemas["https://json-schema.org/draft/2019-09/schema"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/schema",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/core": true,
        "https://json-schema.org/draft/2019-09/vocab/applicator": true,
        "https://json-schema.org/draft/2019-09/vocab/validation": true,
        "https://json-schema.org/draft/2019-09/vocab/meta-data": true,
        "https://json-schema.org/draft/2019-09/vocab/format": false,
        "https://json-schema.org/draft/2019-09/vocab/content": true
    },
    "$recursiveAnchor": true,

    "title": "Core and Validation specifications meta-schema",
    "allOf": [
        {"$ref": "meta/core"},
        {"$ref": "meta/applicator"},
        {"$ref": "meta/validation"},
        {"$ref": "meta/meta-data"},
        {"$ref": "meta/format"},
        {"$ref": "meta/content"}
    ],
    "type": ["object", "boolean"],
    "properties": {
        "definitions": {
            "$comment": "While no longer an official keyword as it is replaced by $defs, this keyword is retained in the meta-schema to prevent incompatible extensions as it remains in common use.",
            "type": "object",
            "additionalProperties": { "$recursiveRef": "#" },
            "default": {}
        },
        "dependencies": {
            "$comment": "\"dependencies\" is no longer a keyword, but schema authors should avoid redefining it to facilitate a smooth transition to \"dependentSchemas\" and \"dependentRequired\"",
            "type": "object",
            "additionalProperties": {
                "anyOf": [
                    { "$recursiveRef": "#" },
                    { "$ref": "meta/validation#/$defs/stringArray" }
                ]
            }
        }
    }
}
"##

        schemas["https://json-schema.org/draft/2019-09/meta/core"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/meta/core",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/core": true
    },
    "$recursiveAnchor": true,
    "title": "Core vocabulary meta-schema",
    "type": ["object", "boolean"],
    "properties": {
        "$id": { "type": "string", "format": "uri-reference", "pattern": "^[^#]*#?$" },
        "$schema": { "type": "string", "format": "uri" },
        "$anchor": { "type": "string", "pattern": "^[A-Za-z][-A-Za-z0-9.:_]*$" },
        "$ref": { "type": "string", "format": "uri-reference" },
        "$recursiveRef": { "type": "string", "format": "uri-reference" },
        "$recursiveAnchor": { "type": "boolean", "default": false },
        "$vocabulary": {
            "type": "object",
            "propertyNames": { "type": "string", "format": "uri" },
            "additionalProperties": { "type": "boolean" }
        },
        "$comment": { "type": "string" },
        "$defs": {
            "type": "object",
            "additionalProperties": { "$recursiveRef": "#" },
            "default": {}
        }
    }
}
"##

        schemas["https://json-schema.org/draft/2019-09/meta/applicator"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/meta/applicator",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/applicator": true
    },
    "$recursiveAnchor": true,
    "title": "Applicator vocabulary meta-schema",
    "type": ["object", "boolean"],
    "properties": {
        "additionalItems": { "$recursiveRef": "#" },
        "unevaluatedItems": { "$recursiveRef": "#" },
        "items": { "$recursiveRef": "#" },
        "contains": { "$recursiveRef": "#" },
        "additionalProperties": { "$recursiveRef": "#" },
        "unevaluatedProperties": { "$recursiveRef": "#" },
        "properties": {
            "type": "object",
            "additionalProperties": { "$recursiveRef": "#" },
            "default": {}
        },
        "patternProperties": {
            "type": "object",
            "additionalProperties": { "$recursiveRef": "#" },
            "default": {}
        },
        "dependentSchemas": {
            "type": "object",
            "additionalProperties": { "$recursiveRef": "#" }
        },
        "propertyNames": { "$recursiveRef": "#" },
        "if": { "$recursiveRef": "#" },
        "then": { "$recursiveRef": "#" },
        "else": { "$recursiveRef": "#" },
        "allOf": { "type": "array", "items": { "$recursiveRef": "#" } },
        "anyOf": { "type": "array", "items": { "$recursiveRef": "#" } },
        "oneOf": { "type": "array", "items": { "$recursiveRef": "#" } },
        "not": { "$recursiveRef": "#" }
    }
}
"##

        schemas["https://json-schema.org/draft/2019-09/meta/validation"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/meta/validation",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/validation": true
    },
    "$recursiveAnchor": true,
    "title": "Validation vocabulary meta-schema",
    "type": ["object", "boolean"],
    "properties": {
        "multipleOf": { "type": "number", "exclusiveMinimum": 0 },
        "maximum": { "type": "number" },
        "exclusiveMaximum": { "type": "number" },
        "minimum": { "type": "number" },
        "exclusiveMinimum": { "type": "number" },
        "maxLength": { "type": "integer", "minimum": 0 },
        "minLength": { "type": "integer", "minimum": 0, "default": 0 },
        "pattern": { "type": "string", "format": "regex" },
        "maxItems": { "type": "integer", "minimum": 0 },
        "minItems": { "type": "integer", "minimum": 0, "default": 0 },
        "uniqueItems": { "type": "boolean", "default": false },
        "maxContains": { "type": "integer", "minimum": 0 },
        "minContains": { "type": "integer", "minimum": 0, "default": 1 },
        "maxProperties": { "type": "integer", "minimum": 0 },
        "minProperties": { "type": "integer", "minimum": 0, "default": 0 },
        "required": { "type": "array", "items": { "type": "string" }, "uniqueItems": true, "default": [] },
        "dependentRequired": {
            "type": "object",
            "additionalProperties": { "type": "array", "items": { "type": "string" }, "uniqueItems": true }
        },
        "const": true,
        "enum": { "type": "array", "items": true },
        "type": { "anyOf": [
            { "type": "string" },
            { "type": "array", "items": { "type": "string" }, "uniqueItems": true }
        ]}
    },
    "$defs": {
        "stringArray": {
            "type": "array",
            "items": { "type": "string" }
        }
    }
}
"##

        schemas["https://json-schema.org/draft/2019-09/meta/meta-data"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/meta/meta-data",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/meta-data": true
    },
    "$recursiveAnchor": true,
    "title": "Meta-data vocabulary meta-schema",
    "type": ["object", "boolean"],
    "properties": {
        "title": { "type": "string" },
        "description": { "type": "string" },
        "default": true,
        "deprecated": { "type": "boolean", "default": false },
        "readOnly": { "type": "boolean", "default": false },
        "writeOnly": { "type": "boolean", "default": false },
        "examples": { "type": "array", "items": true }
    }
}
"##

        schemas["https://json-schema.org/draft/2019-09/meta/format"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/meta/format",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/format": true
    },
    "$recursiveAnchor": true,
    "title": "Format vocabulary meta-schema",
    "type": ["object", "boolean"],
    "properties": {
        "format": { "type": "string" }
    }
}
"##

        schemas["https://json-schema.org/draft/2019-09/meta/content"] = ##"
{
    "$schema": "https://json-schema.org/draft/2019-09/schema",
    "$id": "https://json-schema.org/draft/2019-09/meta/content",
    "$vocabulary": {
        "https://json-schema.org/draft/2019-09/vocab/content": true
    },
    "$recursiveAnchor": true,
    "title": "Content vocabulary meta-schema",
    "type": ["object", "boolean"],
    "properties": {
        "contentMediaType": { "type": "string" },
        "contentEncoding": { "type": "string" },
        "contentSchema": { "$recursiveRef": "#" }
    }
}
"##
    }
    // cjlint-ignore -end !G.OTH.03
    // cjlint-ignore -end !G.FUN.01
}

class KeywordWalkEventCollector201909 <: JsonSchemaWalkListener {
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
