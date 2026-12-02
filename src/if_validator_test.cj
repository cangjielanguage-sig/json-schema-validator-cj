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
import stdxlocal.encoding.json.JsonNull
import stdxlocal.encoding.json.JsonValue
import jsonschemavalidator.walk.WalkFlow

@Test
public class IfValidatorTest {
    @TestCase
    public func walkValidateThen(): Unit {
        let schemaData = ###"
{
  "if": {
    "const": "false"
  },
  "then": {
    "type": "object"
  },
  "else": {
    "type": "number"
  }
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.TYPE, ValidatorTestCollectorWalkListener("types"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk("\"false\"", InputFormat.JSON, true)
        @Assert(result.getValidationMessages().isEmpty(), false)

        match (result.getExecutionContext().getCollectorContext().get("types").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(types) =>
                @Assert(types.size, 1)
                @Assert(types[0].getInstanceLocation().toString(), "")
                @Assert(types[0].getSchema().getEvaluationPath().toString(), "/then")
            case _ => @Fail("Unexpected collector map value")
        }
    }

    @TestCase
    public func walkValidateElse(): Unit {
        let schemaData = ###"
{
  "if": {
    "const": "false"
  },
  "then": {
    "type": "object"
  },
  "else": {
    "type": "number"
  }
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.TYPE, ValidatorTestCollectorWalkListener("types"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk("\"hello\"", InputFormat.JSON, true)
        @Assert(result.getValidationMessages().isEmpty(), false)

        match (result.getExecutionContext().getCollectorContext().get("types").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(types) =>
                @Assert(types.size, 1)
                @Assert(types[0].getInstanceLocation().toString(), "")
                @Assert(types[0].getSchema().getEvaluationPath().toString(), "/else")
            case _ => @Fail("Unexpected collector map value")
        }
    }

    @TestCase
    public func walkValidateNull(): Unit {
        let schemaData = ###"
{
  "if": {
    "const": "false"
  },
  "then": {
    "type": "object"
  },
  "else": {
    "type": "number"
  }
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.TYPE, ValidatorTestCollectorWalkListener("types"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk(NULL_NODE, true)
        @Assert(result.getValidationMessages().isEmpty(), true)

        match (result.getExecutionContext().getCollectorContext().get("types").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(types) => @Assert(types.size, 2)
            case _ => @Fail("Unexpected collector map value")
        }
    }

    @TestCase
    public func walkNoValidate(): Unit {
        let schemaData = ###"
{
  "if": {
    "const": "false"
  },
  "then": {
    "type": "object"
  },
  "else": {
    "type": "number"
  }
}
"###
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012)
        let config = SchemaValidatorsConfig
            .builder()
            .keywordWalkListener(ValidatorTypeCodeValues.TYPE, ValidatorTestCollectorWalkListener("types"))
            .build()
        let schema = factory.getSchema(schemaData, config)
        let result = schema.walk("\"false\"", InputFormat.JSON, false)
        @Assert(result.getValidationMessages().isEmpty(), true)

        match (result.getExecutionContext().getCollectorContext().get("types").getOrThrow()) {
            case CollectorMapValue.ArrayListValueOfWalkEvent(types) => @Assert(types.size, 2)
            case _ => @Fail("Unexpected collector map value")
        }
    }
}

class ValidatorTestCollectorWalkListener <: JsonSchemaWalkListener {
    private let key: String

    public init(key: String) {
        this.key = key
    }

    public func onWalkStart(_: WalkEvent): WalkFlow {
        WalkFlow.CONTINUE
    }

    // cjlint-ignore -start !G.ITF.04
    public func onWalkEnd(walkEvent: WalkEvent, _: Set<ValidationMessage>): Unit {
        let collectorMap = walkEvent.getExecutionContext().getCollectorContext().getCollectorMap()
        if (let Some(items) <- collectorMap.get(key)) {
            if (let CollectorMapValue.ArrayListValueOfWalkEvent(items) <- items) {
                items.add(walkEvent)
            }
        } else {
            let items = ArrayList<WalkEvent>()
            collectorMap.add(key, CollectorMapValue.ArrayListValueOfWalkEvent(items))
            items.add(walkEvent)
        }
    }
    // cjlint-ignore -end !G.ITF.04
}
