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
import stdxlocal.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashMap
import jsonschemavalidator.walk.WalkFlow
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

@Test
public class JsonSchemaWalkListenerGenerateDataWithWalkerTest {
    @TestCase
    public func generateDataWithWalker(): Unit {
        let generators = HashMap<String, String>(
            [
                // cjlint-ignore -start !G.OTH.03
                ("name.findName", "John Doe"),
                ("internet.email", "john.doe@gmail.com")
                // cjlint-ignore -end !G.OTH.03
            ]
        )

        // cjlint-ignore -start !G.OTH.03
        let schemaData = ##"
{
  "type": "object",
  "properties": {
    "name": {
      "$ref": "#/$defs/Name"
    },
    "email": {
      "type": "string",
      "faker": "internet.email"
    }
  },
  "required": [
    "name",
    "email"
  ],
  "$defs": {
    "Name": {
      "type": "string",
      "faker": "name.findName"
    }
  }
}
"##
        // cjlint-ignore -end !G.OTH.03

        let config = SchemaValidatorsConfig
            .builder()
            .propertyWalkListener(DataGeneratingWalkListener(generators))
            .build()

        let schema = JsonSchemaFactory.getInstance(VersionFlag.V202012).getSchema(schemaData, config)
        let inputNode = JsonValue.fromStr("{}")
        let result = schema.walk(inputNode, true)
        // cjlint-ignore -start !G.OTH.03
        @Assert(##"{"name":"John Doe","email":"john.doe@gmail.com"}"##, inputNode.toString())
        // cjlint-ignore -end !G.OTH.03
        @Assert(true, result.getValidationMessages().isEmpty())
    }
}

class DataGeneratingWalkListener <: JsonSchemaWalkListener {
    private let generators: HashMap<String, String>

    public init(generators: HashMap<String, String>) {
        this.generators = generators
    }

    // cjlint-ignore -start !G.ITF.04
    // cjlint-ignore -start !G.FUN.01
    public func onWalkStart(walkEvent: WalkEvent): WalkFlow {
        if (refEq(walkEvent.getInstanceNode(), NULL_NODE)) {
            if (generators.isEmpty()) {
                return WalkFlow.CONTINUE
            }

            var schema = walkEvent.getSchema()
            var schemaRef: ?JsonSchemaRef = None

            do {
                schemaRef = JsonSchemaRefs.from(schema)
                if (let Some(ref) <- schemaRef) {
                    if (let Some(resolvedSchema) <- ref.getSchema()) {
                        schema = resolvedSchema
                    }
                }
            } while (schemaRef.isSome())

            let fakerNode = schema.getSchemaNode().tryNestedField("faker")
            if (let Some(fakerValue) <- fakerNode) {
                if (let Some(faker) <- fakerValue.tryAsString()) {
                    if (let Some(fakeData) <- generators.get(faker)) {
                        let fakeDataNode = JsonValue.fromStr("\"${fakeData}\"")
                        let parentPath = walkEvent.getInstanceLocation().parent()
                        if (let Some(parentNode) <- JsonNodeUtil.get(walkEvent.getRootNode(), parentPath)) {
                            if (let Some(parentObj) <- parentNode.tryAsObject()) {
                                let propertyName = walkEvent.getInstanceLocation().last()
                                parentObj.put(StringCacheManager.intern(propertyName), fakeDataNode)
                            }
                        }
                    }
                }
            }
        }
        WalkFlow.CONTINUE
    }
    // cjlint-ignore -end !G.FUN.01

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
    }
    // cjlint-ignore -end !G.ITF.04
}
