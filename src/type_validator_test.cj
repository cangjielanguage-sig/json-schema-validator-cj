package jsonschemavalidator

import std.collection.ArrayList
import std.collection.Set
import std.collection.filter
import std.collection.count
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestSuite
import std.unittest.TestPackage
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase

@Test
public class TypeValidatorTest {
    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public func testTypeLoose(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"{
  "$schema": "http://json-schema.org/draft-07/schema",
  "$id": "http://example.com/example.json",
  "type": "object",
  "properties": {
    "array_of_integers": {
      "$id": "#/properties/array_of_integers",
      "type": "array",
      "items": {
        "type": "integer"
      }
    },
    "array_of_objects": {
      "$id": "#/properties/array_of_objects",
      "type": "array",
      "items": {
        "type": "object"
      }
    }
  }
}"##
        // cjlint-ignore -end !G.OTH.03

        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let schema = factory.getSchema(schemaData)

        let inputData = ##"{
  "array_of_integers": 1,
  "array_of_objects": {}
}"##
        let validTypeLooseInputData = ##"{
  "array_of_integers": ["1"],
  "array_of_objects": [{}]
}"##
        let invalidTypeLooseData = ##"{
  "array_of_integers": "a",
  "array_of_objects": {}
}"##

        var messages = schema.validate(inputData, InputFormat.JSON)
        @Assert(2, messages.size)
        var typeCount = 0
        for (m in messages) {
            if (m.getType() == "type") {
                typeCount++
            }
        }
        @Assert(2, typeCount)

        messages = schema.validate(validTypeLooseInputData, InputFormat.JSON)
        @Assert(1, messages.size)
        var typeCount2 = 0
        for (m in messages) {
            if (m.getType() == "type") {
                typeCount2++
            }
        }
        @Assert(1, typeCount2)

        let config = SchemaValidatorsConfig.builder().typeLoose(true).build()
        let typeLoose = factory.getSchema(schemaData, config)

        messages = typeLoose.validate(inputData, InputFormat.JSON)
        @Assert(0, messages.size)

        messages = typeLoose.validate(validTypeLooseInputData, InputFormat.JSON)
        @Assert(0, messages.size)

        messages = typeLoose.validate(invalidTypeLooseData, InputFormat.JSON)
        @Assert(1, messages.size)
    }

    @TestCase
    public func integer(): Unit {
        let schemaData = ##"{
  "type": "integer"
}"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        var messages = schema.validate("1", InputFormat.JSON)
        @Assert(0, messages.size)
        messages = schema.validate("2.0", InputFormat.JSON)
        @Assert(0, messages.size)
        messages = schema.validate("2.000001", InputFormat.JSON)
        @Assert(1, messages.size)
    }

    @TestCase
    public func integerDraft4(): Unit {
        let schemaData = ##"{
  "type": "integer"
}"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V4).getSchema(schemaData)
        var messages = schema.validate("1", InputFormat.JSON)
        @Assert(0, messages.size)
        messages = schema.validate("2.0", InputFormat.JSON)
        @Assert(1, messages.size)
        messages = schema.validate("2.000001", InputFormat.JSON)
        @Assert(1, messages.size)
    }

    @TestCase
    public func walkNull(): Unit {
        let schemaData = ##"{
  "type": "integer"
}"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V4).getSchema(schemaData)
        let result = schema.walk(NULL_NODE, true)
        @Assert(true, result.getValidationMessages().isEmpty())
    }

    @TestCase
    public func nullable(): Unit {
        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"{
  "$schema":"http://json-schema.org/draft-07/schema#",
  "type":"object",
  "properties":{
    "test":{
      "type":"object",
      "properties":{
        "nested":{
          "type":"string",
          "nullable":true,
          "format":"date"
        }
      }
    }
  }
}"##
        // cjlint-ignore -end !G.OTH.03
        let inputData = ##"{
  "test":{
    "nested":null
  }
}"##
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let validator = factory.getSchema(schemaData,
            SchemaValidatorsConfig.builder().nullableKeywordEnabled(false).build())
        let errors = validator.validate(inputData, InputFormat.JSON)
        @Assert(1, errors.size)
    }
    // cjlint-ignore -end !G.FUN.01
}
