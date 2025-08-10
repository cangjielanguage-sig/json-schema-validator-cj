package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.TestCase
import std.collection.HashSet
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase

@Test
public class OutputUnitDataTest {
    @TestCase
    public func testFormat(): Unit {
        match (OutputUnitData.formatMessage("hello:")) {
            case AsString(value) => @Assert(value, "")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello: ")) {
            case AsString(value) => @Assert(value, "")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello:     ")) {
            case AsString(value) => @Assert(value, "")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello:     world")) {
            case AsString(value) => @Assert(value, "world")
            case _ => @Fail("Not a string!")
        }

        match (OutputUnitData.formatMessage("hello, world!")) {
            case AsString(value) => @Assert(value, "hello, world!")
            case _ => @Fail("Not a string!")
        }
    }

    @TestCase
    public func testFromAnnotations(): Unit {
        let ctx = ExecutionContext()
        ctx.getExecutionConfig().setAnnotationCollectionEnabled(true)
        ctx.getExecutionConfig().setAnnotationCollectionFilter({_ => true})

        let annOk = JsonNodeAnnotation(
            JsonNodePath.fromString("/ok", PathType.JSON_POINTER),
            SchemaLocation.of("id.json", "#/ok"),
            JsonNodePath.fromString("/ok/eval", PathType.JSON_POINTER),
            "title",
            JsonNodeAnnotationValue.StringValue("v")
        )
        ctx.getAnnotations().add(annOk)

        let annDrop = JsonNodeAnnotation(
            JsonNodePath.fromString("/drop", PathType.JSON_POINTER),
            SchemaLocation.of("id.json", "#/drop"),
            JsonNodePath.fromString("/drop/eval", PathType.JSON_POINTER),
            "title",
            JsonNodeAnnotationValue.StringValue("v")
        )
        ctx.getAnnotations().add(annDrop)

        ctx
            .getResults()
            .add(
                JsonNodeResult(
                    JsonNodePath.fromString("/ok", PathType.JSON_POINTER),
                    SchemaLocation.of("id.json", "#/ok"),
                    JsonNodePath.fromString("/ok/eval", PathType.JSON_POINTER),
                    true
                )
            )
        ctx
            .getResults()
            .add(
                JsonNodeResult(
                    JsonNodePath.fromString("/drop", PathType.JSON_POINTER),
                    SchemaLocation.of("id.json", "#/drop"),
                    JsonNodePath.fromString("/drop/eval", PathType.JSON_POINTER),
                    false
                )
            )

        let out = OutputUnitData.from(
            HashSet<ValidationMessage>(),
            ctx,
            {vm => AssertionErrorValue.AsString(vm.getMessage())}
        )

        @Assert(false, out.getAnnotations().isEmpty())
        @Assert(false, out.getDroppedAnnotations().isEmpty())
    }

    @TestCase
    public func testErrorsAsListAccumulation(): Unit {
        let ctx = ExecutionContext()

        let evalPath = JsonNodePath.fromString("/a/b", PathType.JSON_POINTER)
        let instPath = JsonNodePath.fromString("/inst", PathType.JSON_POINTER)
        let schLoc = SchemaLocation.of("id.json", "#/sch/node")

        let vm1 = ValidationMessageBuilder()
            .setType("alpha")
            .setCode("c1")
            .setEvaluationPath(evalPath)
            .setInstanceLocation(instPath)
            .setSchemaLocation(schLoc)
            .setMessage("m1")
            .build()
        let vm2 = ValidationMessageBuilder()
            .setType("alpha")
            .setCode("c2")
            .setEvaluationPath(evalPath)
            .setInstanceLocation(instPath)
            .setSchemaLocation(schLoc)
            .setMessage("m2")
            .build()
        let vm3 = ValidationMessageBuilder()
            .setType("alpha")
            .setCode("c3")
            .setEvaluationPath(evalPath)
            .setInstanceLocation(instPath)
            .setSchemaLocation(schLoc)
            .setMessage("m3")
            .build()

        let msgs = HashSet<ValidationMessage>([vm1, vm2, vm3])
        let out = OutputUnitData.from(msgs, ctx, {v => AssertionErrorValue.AsString(v.getMessage())})

        var found = false
        for ((k, m) in out.getErrors()) {
            if (m.contains("alpha")) {
                match (m.get("alpha").getOrThrow()) {
                    case AsList(list) => @Assert(3, list.size)
                    case _ => @Fail("Expected AsList")
                }
                found = true
                break
            }
        }
        @Assert(true, found)
    }
}
