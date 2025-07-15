package jsonschemavalidator

import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Skip
import std.collection.HashMap
import stdx.encoding.json.ToJson
import stdx.log.LogLevel
import stdx.log.setGlobalLogger
import stdx.logger.SimpleLogger
import std.env.getStdOut

@Skip[true]
@Test
public class OutputUnitTest {
    public init() {
        let logger = SimpleLogger(getStdOut())
        logger.level = LogLevel.DEBUG
        setGlobalLogger(logger)
    }

    public static let FORMAT_INPUTS: Array<FormatInput> = [
        FormatInput.DateTime,
        FormatInput.Date,
        FormatInput.Time,
        FormatInput.Duration,
        FormatInput.Email,
        FormatInput.IdnEmail,
        FormatInput.Hostname,
        FormatInput.IdnHostname,
        FormatInput.Ipv4,
        FormatInput.Ipv6,
        FormatInput.Uri,
        FormatInput.UriReference,
        FormatInput.Iri,
        FormatInput.IriReference,
        FormatInput.Uuid,
        FormatInput.JsonPointer,
        FormatInput.RelativeJsonPointer,
        FormatInput.Regex
    ]

    //cjlint-ignore -start !G.FUN.01
    //cjlint-ignore -start !G.OTH.03
    private static let SCHEMA_DATA = ##"{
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

    private static let INPUT_DATA1 = ##"{
  "foo": { "foo-prop": "not 1", "other-prop": false },
  "bar": { "bar-prop": 2 }
}"##

    private static let INPUT_DATA2 = ##"{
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
            executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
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
            executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
        }

        let output = outputUnit.toString()
        println(">>>> output = ${output}")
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
            executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
        }

        let output = outputUnit.toString()
        let expected = ##"{"valid":true,"evaluationPath":"","schemaLocation":"https://json-schema.org/schemas/example#","instanceLocation":"","annotations":{"properties":["foo","bar"],"title":"root"},"details":[{"valid":true,"evaluationPath":"/properties/foo/allOf/1","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1","instanceLocation":"/foo","annotations":{"properties":["foo-prop"],"title":"foo-title","additionalProperties":["foo-prop","unspecified-prop"]},"details":[{"valid":true,"evaluationPath":"/properties/foo/allOf/1/properties/foo-prop","schemaLocation":"https://json-schema.org/schemas/example#/properties/foo/allOf/1/properties/foo-prop","instanceLocation":"/foo/foo-prop","annotations":{"title":"foo-prop-title"}}]},{"valid":true,"evaluationPath":"/properties/bar/$ref","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar","instanceLocation":"/bar","annotations":{"properties":["bar-prop"],"title":"bar-title"},"details":[{"valid":true,"evaluationPath":"/properties/bar/$ref/properties/bar-prop","schemaLocation":"https://json-schema.org/schemas/example#/$defs/bar/properties/bar-prop","instanceLocation":"/bar/bar-prop","annotations":{"title":"bar-prop-title"}}]}]}"##
        @Assert(output, expected)
    }

    @TestCase
    public func formatAnnotation(): Unit {
        for (formatInput in FORMAT_INPUTS) {
            let formatSchema = ##"{
  "type": "string",
  "format": "${formatInput.getFormat()}"
}"##

            let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
            let config = SchemaValidatorsConfig.builder().build()
            let schema = factory.getSchema(formatSchema, config)

            let outputUnit = schema.validate("\"inval!i:d^(abc]\"", InputFormat.JSON, OutputFormats.LIST) {
                executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
            }

            @Assert(outputUnit.isValid(), true)
            if (let Some(details) <- outputUnit.getDetails()) {
                if (let Some(annotations) <- details[0].getAnnotations()) {
                    if (let Some(annotation) <- annotations.get("format")) {
                        match (annotation) {
                            case JsonNodeAnnotationValue.StringValue(value) => @Assert(value, formatInput.getFormat())
                            case _ => @Fail("Invalid annotation")
                        }
                    } else {
                        @Fail("No annotation")
                    }
                } else {
                    @Fail("No annotations")
                }
            } else {
                @Fail("No details")
            }
        }
    }

    @TestCase
    public func formatAssertion(): Unit {
        for (formatInput in FORMAT_INPUTS) {
            let formatSchema = ##"{
  "type": "string",
  "format": "${formatInput.getFormat()}"
}"##

            let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
            let config = SchemaValidatorsConfig.builder().build()
            let schema = factory.getSchema(formatSchema, config)

            let outputUnit = schema.validate("\"inval!i:d^(abc]\"", InputFormat.JSON, OutputFormats.LIST) {
                executionConfiguration: ExecutionContext =>
                executionConfiguration.getExecutionConfig().setAnnotationCollectionEnabled(true)
                executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
                executionConfiguration.getExecutionConfig().setFormatAssertionsEnabled(true)
            }

            @Assert(outputUnit.isValid(), false)
            if (let Some(details) <- outputUnit.getDetails()) {
                if (let Some(droppedAnnotations) <- details[0].getDroppedAnnotations()) {
                    if (let Some(droppedAnnotation) <- droppedAnnotations.get("format")) {
                        match (droppedAnnotation) {
                            case JsonNodeAnnotationValue.StringValue(value) => @Assert(value, formatInput.getFormat())
                            case _ => @Fail("Invalid annotation")
                        }
                    } else {
                        @Fail("No dropped annotation")
                    }
                } else {
                    @Fail("No dropped annotations")
                }
                if (let Some(errors) <- details[0].getErrors()) {
                    @Assert(errors.get("format").isSome())
                } else {
                    @Fail("No errors")
                }
            } else {
                @Fail("No details")
            }
        }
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
            executionConfiguration.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
        }

        @Assert(outputUnit.isValid(), false)
        if (let Some(details) <- outputUnit.getDetails()) {
            if (let Some(errors) <- details[0].getErrors()) {
                @Assert(errors.get("type").isSome())
            } else {
                @Fail("No errors")
            }
        } else {
            @Fail("No details")
        }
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

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012,
            {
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
                .setAnnotationCollectionFilter({keyword => true})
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
            executionContext.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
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

        let outputUnit = schema.validate("1234", InputFormat.JSON, OutputFormats.LIST) {
            executionContext: ExecutionContext =>
            executionContext.getExecutionConfig().setAnnotationCollectionEnabled(true)
            executionContext.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
        }
        @Assert(outputUnit.isValid(), false)
        if (let Some(details) <- outputUnit.getDetails()) {
            if (let Some(assertion) <- details[0].getErrors()) {
                @Assert(assertion.get("type").isSome())
            } else {
                @Fail("No assertion")
            }
        } else {
            @Fail("No details")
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

        let outputUnit = schema.validate("1234", InputFormat.JSON, OutputFormats.HIERARCHICAL) {
            executionContext: ExecutionContext =>
            executionContext.getExecutionConfig().setAnnotationCollectionEnabled(true)
            executionContext.getExecutionConfig().setAnnotationCollectionFilter({keyword => true})
        }
        @Assert(outputUnit.isValid(), false)
        if (let Some(details) <- outputUnit.getDetails()) {
            if (let Some(assertion) <- details[0].getErrors()) {
                @Assert(assertion.get("type").isSome())
            } else {
                @Fail("No assertion")
            }
        } else {
            @Fail("No details")
        }
    }
    // cjlint-ignore -end !G.OTH.03
    // cjlint-ignore -end !G.FUN.01
}
