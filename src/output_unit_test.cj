package jsonschemavalidator

import std.collection.HashMap
import std.collection.ArrayList
import std.collection.map
import std.env.getStdOut
import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.ToJson
import stdx.log.LogLevel
import stdx.log.setGlobalLogger
import stdx.logger.SimpleLogger
import stdx.serialization.serialization.DataModel

@Test
public class OutputUnitTest {
    public init() {
        let logger = SimpleLogger(getStdOut())
        logger.level = LogLevel.ERROR
        setGlobalLogger(logger)
    }

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.OTH.03
    private static const SCHEMA_DATA = ##"{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$id": "https://json-schema.org/schemas/example",
  "type": "object",
  "title": "root",
  "properties": {
    "foo": {
      "allOf": [
        { "required": ["unspecified-prop"] },
        {
          "type": "object",
          "title": "foo-title",
          "properties": {
            "foo-prop": {
              "const": 1,
              "title": "foo-prop-title"
            }
          },
          "additionalProperties": { "type": "boolean" }
        }
      ]
    },
    "bar": { "$ref": "#/$defs/bar" }
  },
  "$defs": {
    "bar": {
      "type": "object",
      "title": "bar-title",
      "properties": {
        "bar-prop": {
          "type": "integer",
          "minimum": 10,
          "title": "bar-prop-title"
        }
      }
    }
  }
}"##

    private static const INPUT_DATA1 = ##"{
  "foo": { "foo-prop": "not 1", "other-prop": false },
  "bar": { "bar-prop": 2 }
}"##

    private static const INPUT_DATA2 = ##"{
  "foo": {
    "foo-prop": 1,
    "unspecified-prop": true
  },
  "bar": { "bar-prop": 20 }
}"##

    @TestCase
    public func annotationCollectionList(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(SCHEMA_DATA, config)

        let inputData = INPUT_DATA1

        let outputUnit = schema.validate(inputData, InputFormat.JSON, OutputFormats.LIST) {
            executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }

        let output = outputUnit.toString()
        let expected = ##"{"valid":false,"details":[{"valid":false,"evaluationPath":"/properties/foo/allOf/0","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/0","instanceLocation":"/foo","errors":{"required":"required property 'unspecified-prop' not found"}},{"valid":false,"evaluationPath":"/properties/foo/allOf/1/properties/foo-prop","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1/properties/foo-prop","instanceLocation":"/foo/foo-prop","errors":{"const":"must be the constant value '1'"},"droppedAnnotations":{"title":"foo-prop-title"}},{"valid":false,"evaluationPath":"/properties/bar/$ref/properties/bar-prop","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar/properties/bar-prop","instanceLocation":"/bar/bar-prop","errors":{"minimum":"must have a minimum value of 10"},"droppedAnnotations":{"title":"bar-prop-title"}},{"valid":false,"evaluationPath":"/properties/foo/allOf/1","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1","instanceLocation":"/foo","droppedAnnotations":{"properties":["foo-prop"],"title":"foo-title","additionalProperties":["foo-prop","other-prop"]}},{"valid":false,"evaluationPath":"/properties/bar/$ref","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar","instanceLocation":"/bar","droppedAnnotations":{"properties":["bar-prop"],"title":"bar-title"}},{"valid":false,"evaluationPath":"","schemaLocation":"https://json-schema.org/schemas/example#","instanceLocation":"","droppedAnnotations":{"properties":["foo","bar"],"title":"root"}}]}"##
        @Assert(output, expected)
    }

    @TestCase
    public func annotationCollectionHierarchical(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(SCHEMA_DATA, config)

        let outputUnit = schema.validate(INPUT_DATA1, InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }

        let output = outputUnit.toString()
        let expected = ##"{"valid":false,"evaluationPath":"","schemaLocation":"https://json-schema.org/schemas/example#","instanceLocation":"","droppedAnnotations":{"properties":["foo","bar"],"title":"root"},"details":[{"valid":false,"evaluationPath":"/properties/foo/allOf/0","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/0","instanceLocation":"/foo","errors":{"required":"required property 'unspecified-prop' not found"}},{"valid":false,"evaluationPath":"/properties/foo/allOf/1","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1","instanceLocation":"/foo","droppedAnnotations":{"properties":["foo-prop"],"title":"foo-title","additionalProperties":["foo-prop","other-prop"]},"details":[{"valid":false,"evaluationPath":"/properties/foo/allOf/1/properties/foo-prop","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1/properties/foo-prop","instanceLocation":"/foo/foo-prop","errors":{"const":"must be the constant value '1'"},"droppedAnnotations":{"title":"foo-prop-title"}}]},{"valid":false,"evaluationPath":"/properties/bar/$ref","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar","instanceLocation":"/bar","droppedAnnotations":{"properties":["bar-prop"],"title":"bar-title"},"details":[{"valid":false,"evaluationPath":"/properties/bar/$ref/properties/bar-prop","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar/properties/bar-prop","instanceLocation":"/bar/bar-prop","errors":{"minimum":"must have a minimum value of 10"},"droppedAnnotations":{"title":"bar-prop-title"}}]}]}"##
        @Assert(output, expected)
    }

    @TestCase
    public func annotationCollectionHierarchical2(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(SCHEMA_DATA, config)

        let outputUnit = schema.validate(INPUT_DATA2, InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }

        let output = outputUnit.toString()
        let expected = ##"{"valid":true,"evaluationPath":"","schemaLocation":"https://json-schema.org/schemas/example#","instanceLocation":"","annotations":{"properties":["foo","bar"],"title":"root"},"details":[{"valid":true,"evaluationPath":"/properties/foo/allOf/1","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1","instanceLocation":"/foo","annotations":{"properties":["foo-prop"],"title":"foo-title","additionalProperties":["foo-prop","unspecified-prop"]},"details":[{"valid":true,"evaluationPath":"/properties/foo/allOf/1/properties/foo-prop","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1/properties/foo-prop","instanceLocation":"/foo/foo-prop","annotations":{"title":"foo-prop-title"}}]},{"valid":true,"evaluationPath":"/properties/bar/$ref","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar","instanceLocation":"/bar","annotations":{"properties":["bar-prop"],"title":"bar-title"},"details":[{"valid":true,"evaluationPath":"/properties/bar/$ref/properties/bar-prop","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar/properties/bar-prop","instanceLocation":"/bar/bar-prop","annotations":{"title":"bar-prop-title"}}]}]}"##
        @Assert(output, expected)
    }

    @TestCase[formatInput in FORMAT_INPUTS]
    public func formatAnnotation(formatInput: FormatInput): Unit {
        let formatSchema = ##"{
  "type": "string",
  "format": ""## + formatInput.toString() + ##""
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)

        let outputUnit = schema.validate("\"inval!i:d^(abc]\"", InputFormat.JSON, OutputFormats.LIST) {
            executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
                executionConfiguration.getExecutionConfig().setFormatAssertionsEnabled(false)
        }

        @Assert(outputUnit.isValid(), true)

        let details: OutputUnit = outputUnit.getDetails().getOrThrow().get(0).getOrThrow()
        let annotation: JsonNodeAnnotationValue = details.getAnnotations().getOrThrow().get("format").getOrThrow()
        match (annotation) {
            case JsonNodeAnnotationValue.ValueOfString(value) => @Assert(formatInput.getFormat(), value)
            case _ => @Fail("Invalid annotation")
        }
    }

    @TestCase[formatInput in FORMAT_INPUTS]
    public func formatAssertion(formatInput: FormatInput): Unit {
        let formatSchema = ##"{
  "type": "string",
  "format": ""## + formatInput.toString() + ##""
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)

        let outputUnit = schema.validate("\"inval!i:d^(abc]\"", InputFormat.JSON, OutputFormats.LIST) {
            executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
                executionConfiguration.getExecutionConfig().setFormatAssertionsEnabled(true)
        }

        @Assert(outputUnit.isValid(), false)

        let details = outputUnit.getDetails().getOrThrow().get(0).getOrThrow()
        let annotation = details.getDroppedAnnotations().getOrThrow().get("format").getOrThrow()

        match (annotation) {
            case JsonNodeAnnotationValue.ValueOfString(value) => @Assert(formatInput.getFormat(), value)
            case _ => @Fail("Invalid annotation")
        }

        @Assert(details.getErrors().getOrThrow().get("format").isSome())
    }

    @TestCase
    public func typeUnion(): Unit {
        let typeSchema = ##"{
  "type": ["string","array"]
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(typeSchema, config)

        let outputUnit = schema.validate("1", InputFormat.JSON, OutputFormats.LIST) {
            executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }

        @Assert(outputUnit.isValid(), false)

        let details = outputUnit.getDetails().getOrThrow().get(0)
        @Assert(details.isSome())
    }

    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func unevaluatedProperties(): Unit {
        let externalMap = HashMap<String, String>()

        let externalSchemaData = ##"{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "$id": "https://www.example.org/point.json",
  "type": "object",
  "required": [
    "type",
    "coordinates"
  ],
  "properties": {
    "type": {
      "type": "string",
      "enum": [
        "Point"
      ]
    },
    "coordinates": {
      "type": "array",
      "minItems": 2,
      "items": {
        "type": "number"
      }
    }
  }
}"##

        externalMap["https://www.example.org/point.json"] = externalSchemaData

        let schemaData = ##"{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$ref": "https://www.example.org/point.json",
  "unevaluatedProperties": false
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012, {
            builder => builder.schemaLoaders(SchemaLoadersBuilder().schemas(externalMap))
        })
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)

        let inputData = ##"{
  "type": "Point",
  "hello": "Point",
  "world": "Point",
  "coordinates": [1, 1]
}"##

        let outputUnit = schema.validate(inputData, InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionContext: ExecutionContext => executionContext
                .getExecutionConfig()
                .setAnnotationCollectionFilter({_ => true})
        }

        let output = outputUnit.toString()
        let expected = ##"{"valid":false,"evaluationPath":"","schemaLocation":"#","instanceLocation":"","errors":{"unevaluatedProperties":["property 'hello' is not evaluated and the schema does not allow unevaluated properties","property 'world' is not evaluated and the schema does not allow unevaluated properties"]},"droppedAnnotations":{"unevaluatedProperties":["hello","world"]},"details":[{"valid":false,"evaluationPath":"/$ref","schemaLocation":"https://www.example.org/point.json#","instanceLocation":"","droppedAnnotations":{"properties":["type","coordinates"]}}]}"##
        @Assert(output, expected)
    }
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public func anyOf(): Unit {
        let schemaData = ##"{
  "type": "object",
  "anyOf": [
    {
      "properties": {
        "foo": {
          "type": "string"
        }
      }
    },
    {
      "properties": {
        "bar": {
          "type": "integer"
        }
      }
    }
  ]
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(schemaData, config)

        let inputData = ##"{
    "foo": "hello",
    "bar": 1
}"##

        let outputUnit = schema.validate(inputData, InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionContext: ExecutionContext =>
                executionContext.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionContext.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }

        let output = outputUnit.toString()
        let expected = ##"{"valid":true,"evaluationPath":"","schemaLocation":"#","instanceLocation":"","details":[{"valid":true,"evaluationPath":"/anyOf/0","schemaLocation":"#/anyOf/0","instanceLocation":"","annotations":{"properties":["foo"]}},{"valid":true,"evaluationPath":"/anyOf/1","schemaLocation":"#/anyOf/1","instanceLocation":"","annotations":{"properties":["bar"]}}]}"##
        @Assert(output, expected)
    }

    @TestCase
    public func listAssertionMapper(): Unit {
        let formatSchema = ##"{
  "type": "string"
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)

        let outputUnit = schema.validate("1234", InputFormat.JSON, ListOutputFormat {
            v => AsValidationMessage(v)
        }) {
            executionContext: ExecutionContext =>
                executionContext.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionContext.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }
        @Assert(outputUnit.isValid(), false)

        let details = outputUnit.getDetails().getOrThrow().get(0)
        let assertion = details.getOrThrow().getErrors().getOrThrow().get("type").getOrThrow()
        match (assertion) {
            case AsValidationMessage(v) => ()
            case _ => @Fail("Not a validation message!")
        }
    }

    @TestCase
    public func hierarchicalAssertionMapper(): Unit {
        let formatSchema = ##"{
  "type": "string"
}"##

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig.builder().build()
        let schema = factory.getSchema(formatSchema, config)

        let outputUnit = schema.validate("1234", InputFormat.JSON, HierarchicalOutputFormat {
            v => AsValidationMessage(v)
        }) {
            executionContext: ExecutionContext =>
                executionContext.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionContext.getExecutionConfig().setAnnotationCollectionFilter({_ => true})
        }
        @Assert(outputUnit.isValid(), false)

        let assertion = outputUnit.getErrors().getOrThrow().get("type").getOrThrow()
        match (assertion) {
            case AsValidationMessage(v) => ()
            case _ => @Fail("Not a validation message!")
        }
    }
    // cjlint-ignore -end !G.OTH.03
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public func outputUnitEqualsAndHashCode(): Unit {
        let unit1 = OutputUnit()
        unit1.setValid(false)
        unit1.setEvaluationPath("/path")
        unit1.setSchemaLocation("#/loc")
        unit1.setInstanceLocation("/inst")

        let errs1 = HashMap<String, AssertionErrorValue>([("type", AssertionErrorValue.AsString("bad"))])
        unit1.setErrors(errs1)

        let ann1 = HashMap<String, JsonNodeAnnotationValue>([("k", JsonNodeAnnotationValue.ValueOfString("v"))])
        unit1.setAnnotations(ann1)

        let dropped1 = HashMap<String, JsonNodeAnnotationValue>([("dk", JsonNodeAnnotationValue.ValueOfString("dv"))])
        unit1.setDroppedAnnotations(dropped1)

        let child = OutputUnit()
        child.setValid(false)
        child.setEvaluationPath("/child")
        child.setSchemaLocation("#/child")
        child.setInstanceLocation(Option.Some("/childInst"))
        let details = ArrayList<OutputUnit>([child])
        unit1.setDetails(details)

        let unit2 = OutputUnit()
        unit2.setValid(false)
        unit2.setEvaluationPath("/path")
        unit2.setSchemaLocation("#/loc")
        unit2.setInstanceLocation("/inst")
        unit2.setErrors(errs1)
        unit2.setAnnotations(ann1)
        unit2.setDroppedAnnotations(dropped1)
        unit2.setDetails(details)

        @Assert(true, unit1 == unit2)
        @Assert(unit1.hashCode(), unit2.hashCode())

        unit2.setInstanceLocation("/inst2")
        @Assert(false, unit1 == unit2)
    }

    @TestCase
    public func outputUnitSerialize(): Unit {
        @Assert(##"{"valid":false}"##, OutputUnit().toString())

        let unit = OutputUnit()
        unit.setValid(false)
        unit.setEvaluationPath("/p")
        unit.setSchemaLocation("#")
        unit.setInstanceLocation(Option.Some("/i"))

        @Assert(##"{
  "valid": false,
  "evaluationPath": "/p",
  "schemaLocation": "#",
  "instanceLocation": "/i"
}"##, unit.serialize().toJson().toJsonString())
    }

    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func outputUnitDeserializeSerialize(): Unit {
        let json = JsonValue.fromStr(
            ##"
{
  "valid": false,
  "evaluationPath": "",
  "schemaLocation": "https://json-schema.org/schemas/example#",
  "instanceLocation": "",
  "annotations": {
    "properties": [
      "foo",
      "bar"
    ],
    "title": "root"
  },
  "droppedAnnotations": {
    "properties": [
      "foo",
      "bar"
    ],
    "title": "root"
  },
  "errors": {
    "required": "required property 'unspecified-prop' not found"
  },
  "details": [
    {
      "valid": false,
      "evaluationPath": "/properties/foo/allOf/0",
      "schemaLocation": "https://json-schema.org/schemas/example#/properties/foo/allOf/0",
      "instanceLocation": "/foo",
      "errors": {
        "required": "required property 'unspecified-prop' not found"
      }
    },
    {
      "valid": false,
      "evaluationPath": "/properties/bar/$ref",
      "schemaLocation": "https://json-schema.org/schemas/example#/$defs/bar",
      "instanceLocation": "/bar",
      "droppedAnnotations": {
        "properties": [
          "bar-prop"
        ],
        "title": "bar-title"
      },
      "details": [
        {
          "valid": false,
          "evaluationPath": "/properties/bar/$ref/properties/bar-prop",
          "schemaLocation": "https://json-schema.org/schemas/example#/$defs/bar/properties/bar-prop",
          "instanceLocation": "/bar/bar-prop",
          "errors": {
            "minimum": "must have a minimum value of 10"
          },
          "droppedAnnotations": {
            "title": "bar-prop-title"
          }
        }
      ]
    }
  ]
}
"##)
        let dm = DataModel.fromJson(json)
        let deserialized = OutputUnit.deserialize(dm)
        let serialized = deserialized.serialize().toJson().toString()
        println(">>>> serialized = ${serialized}")
        let expected = ##"{"valid":false,"evaluationPath":"","schemaLocation":"https://json-schema.org/schemas/example#","instanceLocation":"","errors":{"required":"required property 'unspecified-prop' not found"},"annotations":{"properties":["foo","bar"],"title":"root"},"droppedAnnotations":{"properties":["foo","bar"],"title":"root"},"details":[{"valid":false,"evaluationPath":"/properties/foo/allOf/0","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/0","instanceLocation":"/foo","errors":{"required":"required property 'unspecified-prop' not found"}},{"valid":false,"evaluationPath":"/properties/bar/$ref","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar","instanceLocation":"/bar","droppedAnnotations":{"properties":["bar-prop"],"title":"bar-title"},"details":[{"valid":false,"evaluationPath":"/properties/bar/$ref/properties/bar-prop","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar/properties/bar-prop","instanceLocation":"/bar/bar-prop","errors":{"minimum":"must have a minimum value of 10"},"droppedAnnotations":{"title":"bar-prop-title"}}]}]}"##
        @Assert(expected, serialized)
    }
    // cjlint-ignore -end !G.OTH.03
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public func outputUnitDeserializeInvalidShouldThrow(): Unit {
        @AssertThrows[Exception]({
          OutputUnit.deserialize(DataModel.fromJson(JsonValue.fromStr(##""bad""##)))
        })

        @AssertThrows[Exception]({
          OutputUnit.deserialize(DataModel.fromJson(JsonValue.fromStr(##"{"badField": "value""##)))
        })
    }
}
