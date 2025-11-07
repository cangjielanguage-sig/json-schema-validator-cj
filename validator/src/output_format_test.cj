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
import std.collection.ArrayList
import std.collection.HashSet
import std.collection.Set
import std.collection.collectArrayList
import std.collection.collectHashSet
import std.collection.map
import std.core.StringBuilder

// cjlint-ignore -start !G.ITF.04
@Test
public class OutputFormatTest {
    @TestCase
    public func customFormat(): Unit {
        let schemaData = ##"
{
  "properties": {
    "type": {
      "enum": [
        "book",
        "author"
      ]
    },
    "id": {
      "type": "string"
    }
  }
}
"##
        let schema = JsonSchemaFactory
            .getInstance(VersionFlag.V202012)
            .getSchema(schemaData, InputFormat.JSON, SchemaValidatorsConfig.builder().build())
        let inputData = ##"
{
  "type": "cat",
  "id": 1
}
"##
        let messagesSet = schema.validate(inputData, InputFormat.JSON, OutputFormatTestFormats.DETAILED)
        let messages = ArrayList<ValidationMessage>()
        for (m in messagesSet) {
            messages.add(m)
        }
        @Assert("[/type] with value 'cat' does not have a value in the enumeration [\"book\", \"author\"]", messages[0].getMessage())
        @Assert("[/id] with value '1' integer found, string expected", messages[1].getMessage())
    }

    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public func testInvalidJson(): Unit {
        let schemaData = ##"
{
  "$id": "https://example.com/polygon",
  "minItems": 3,
  "items": { "$ref": "#/$defs/point" },
  "$defs": {
    "point": {
      "type": "object",
      "required": ["x", "y"],
      "properties": {
        "x": {"type": "number"},
        "y": {"type": "number"}
      },
      "additionalProperties": false
    }
  }
}
"##
        let inputData = ##"
[
  {"x": 2, "y": 3},
  {"x": 5, "z": 7}
]
"##
        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData)
        let errors = schema.validate(inputData, InputFormat.JSON)
        @Assert(3, errors.size)

        let actual = HashSet<String>()
        for (m in errors) {
            let ep = m.getEvaluationPath().getOrThrow().toString()
            let sl = m.getSchemaLocation().getOrThrow().toString()
            let il = m.getInstanceLocation().getOrThrow().toString()
            let msg = m.getMessage()
            actual.add(ep + "|" + sl + "|" + il + "|" + msg)
        }

        let expected = HashSet<String>()
        expected.add("/minItems|https://example.com/polygon#/minItems||: must have at least 3 items but found 2")
        expected.add(
            "/items/$ref/additionalProperties|https://example.com/polygon#/$defs/point/additionalProperties|/1|/1: property 'z' is not defined in the schema and the schema does not allow additional properties")
        expected.add(
            "/items/$ref/required|https://example.com/polygon#/$defs/point/required|/1|/1: required property 'y' not found")

        @Assert(expected.size, actual.size)
        for (e in expected) {
            @Assert(true, actual.contains(e))
        }
    }
    // cjlint-ignore -end !G.OTH.03
}

public class OutputFormatDetailed <: OutputFormat<Set<ValidationMessage>> {
    public override func format(
        _: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        _: ExecutionContext,
        _: ValidationContext
    ): Set<ValidationMessage> {
        let result = HashSet<ValidationMessage>()
        for (message in validationMessages) {
            result.add(format(message))
        }
        result
    }

    private func format(message: ValidationMessage): ValidationMessage {
        var text = StringBuilder("[")
        text.append(message.getInstanceLocation().getOrDefault({
            => JsonNodePath.root(PathType.JsonPointer)
        }).toString())
        text.append("] ")
        if (let Some(v) <- message.getInstanceNode()) {
            if (!v.isJsObject() && !v.isJsArray()) {
                let inner = v.tryAsString() ?? v.toJsonString()
                text.append("with value '")
                text.append(inner)
                text.append("' ")
            }
        }
        text.append(message.getError())

        let builder = ValidationMessageBuilder().setMessage(text.toString()).setSchemaNode(message.getSchemaNode())
        if (let Some(ep) <- message.getEvaluationPath()) {
            builder.setEvaluationPath(ep)
        }
        if (let Some(il) <- message.getInstanceLocation()) {
            builder.setInstanceLocation(il)
        }
        if (let Some(sl) <- message.getSchemaLocation()) {
            builder.setSchemaLocation(sl)
        }
        if (let Some(inst) <- message.getInstanceNode()) {
            builder.setInstanceNode(inst)
        }
        if (let Some(args) <- message.getArguments()) {
            builder.setArguments(args)
        }
        builder.build()
    }
}

public class OutputFormatTestFormats {
    public static let DETAILED: OutputFormat<Set<ValidationMessage>> = OutputFormatDetailed()
}
// cjlint-ignore -end !G.ITF.04
