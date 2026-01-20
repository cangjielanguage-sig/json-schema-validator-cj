package jsonschemavalidator

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.unicode.UnicodeStringExtension
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import stdx.FCMPString
import stdx.StringCacheManager
import jsonschemavalidator.walk.WalkFlow

@Test
public class JsonWalkTest {
    private var jsonSchema: JsonSchema
    private var jsonSchema1: JsonSchema
    public static const SAMPLE_WALK_COLLECTOR_TYPE: String = "sampleWalkCollectorType"
    public static const CUSTOM_KEYWORD: String = "custom-keyword"

    init() {
        // Initialize member variables first
        this.jsonSchema = JsonSchemaFactory.getInstance(VersionFlag.V7).getSchema("{}")
        this.jsonSchema1 = JsonSchemaFactory.getInstance(VersionFlag.V7).getSchema("{}")
        setupSchema()
    }

    private func setupSchema(): Unit {
        let metaSchema = getJsonMetaSchema()
        // Create Schema.
        let schemaValidatorsConfigBuilder = SchemaValidatorsConfig.builder()
        schemaValidatorsConfigBuilder.keywordWalkListener(AllKeywordListener())
        schemaValidatorsConfigBuilder.keywordWalkListener(ValidatorTypeCodeValues.REF, RefKeywordListener())
        schemaValidatorsConfigBuilder.keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES,
            PropertiesKeywordListener())
        let schemaFactory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .metaSchema(metaSchema)
            .build()
        this.jsonSchema = schemaFactory.getSchema(WALK_SCHEMA_1, schemaValidatorsConfigBuilder.build())
        // Create another Schema.
        let schemaValidatorsConfig1Builder = SchemaValidatorsConfig.builder()
        schemaValidatorsConfig1Builder.keywordWalkListener(ValidatorTypeCodeValues.REF, RefKeywordListener())
        schemaValidatorsConfig1Builder.keywordWalkListener(ValidatorTypeCodeValues.PROPERTIES,
            PropertiesKeywordListener())
        this.jsonSchema1 = schemaFactory.getSchema(WALK_SCHEMA_1, schemaValidatorsConfig1Builder.build())
    }

    // cjlint-ignore -start !G.OTH.03
    private func getJsonMetaSchema(): JsonMetaSchema {
        return JsonMetaSchema
            .builder("https://github.com/networknt/json-schema-validator/tests/schemas/example01",
                JsonMetaSchema.getV201909())
            .keyword(WalkCustomKeyword())
            .build()
    }
    // cjlint-ignore -end !G.OTH.03

    @TestCase
    public func testWalk(): Unit {
        let result = jsonSchema.walk(WALK_DATA, false)
        if (let CollectorMapValue.JsonValue(node) <- result
            .getCollectorContext()
            .get(SAMPLE_WALK_COLLECTOR_TYPE)
            .getOrThrow()) {
            @Assert(JsonValue.fromStr(
                ##"
{
  "PROPERTY1" : "sample1",
  "PROPERTY2" : "sample2",
  "property3" : {
    "street_address" : "test-address",
    "phone_number" : {
      "country-code" : "091",
      "number" : "123456789"
    }
  }
}"##).toString(), node.toString())
        } else {
            @Fail("Collector not found")
        }
    }

    @TestCase
    public func testWalkWithDifferentListeners(): Unit {
        // This instance of schema contains all listeners.
        let result = jsonSchema.walk(WALK_DATA, false)
        if (let CollectorMapValue.JsonValue(node) <- result
            .getCollectorContext()
            .get(SAMPLE_WALK_COLLECTOR_TYPE)
            .getOrThrow()) {
            @Assert(node.toString(), JsonValue.fromStr(
                ##"
{
  "PROPERTY1" : "sample1",
  "PROPERTY2" : "sample2",
  "property3" : {
    "street_address" : "test-address",
    "phone_number" : {
      "country-code" : "091",
      "number" : "123456789"
    }
  }
}
"##).toString())
        } else {
            @Fail("Collector not found")
        }
        // This instance of schema contains one listener removed.
        let result1 = jsonSchema1.walk(WALK_DATA, false)
        if (let CollectorMapValue.JsonValue(node) <- result1
            .getExecutionContext()
            .getCollectorContext()
            .get(SAMPLE_WALK_COLLECTOR_TYPE)
            .getOrThrow()) {
            @Assert(JsonValue.fromStr(
                ##"
{
  "property3" : {
    "street_address" : "test-address",
    "phone_number" : {
      "country-code" : "091",
      "number" : "123456789"
    }
  }
}
"##).toString(), node.toString())
        } else {
            @Fail("Collector not found")
        }
    }

    @TestCase
    public func testWalkMissingNodeWithPropertiesSchemaShouldNotThrow(): Unit {
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V7)
        let schema = factory.getSchema(WALK_SCHEMA_2)
        schema.walk(NULL_NODE, true)
    }

    // cjlint-ignore -start !G.OTH.03
    private static const WALK_SCHEMA_1 = ##"
{
    "definitions": {
        "phone-number": {
            "country-code": {
                "title": "country code",
                "type": "string"
            },
            "number": {
                "title": "number",
                "type": "number"
            }
        },
        "address": {
            "type": "object",
            "title": "Address",
            "properties": {
                "street_address": {
                    "title": "StreetAddress",
                    "type": "string"
                },
                "city": {
                    "title": "City",
                    "type": "string"
                },
                "state": {
                    "title": "State",
                    "type": "string"
                },
                "phone_number": {
                    "title": "PhoneNumber",
                    "type": "object",
                    "$ref": "#/definitions/phone-number"
                }
            },
            "required": [
                "city",
                "state"
            ]
        }
    },
    "$schema": "https://github.com/networknt/json-schema-validator/tests/schemas/example01",
    "title": "Sample test schema ",
    "description": "Sample schema definition",
    "type": " object",
    "properties": {
        "property1": {
            "title": "Property1",
            "type": "string",
            "custom-keyword": [
                
            ]
        },
        "property2": {
            "title": "Property2",
            "type ": "string",
            "custom-keyword": [
                
            ]
        },
        "property3": {
            "title": "Property3",
            "$ref": "#/definitions/address",
            "properties": {
                "property3.1": {
                    "title": "Property3.1",
                    "type ": "string"
                }
            }
        }
    },
    "additionalProperties": false,
    "required": [
        "property1"
    ]
}"##
    // cjlint-ignore -end !G.OTH.03

    private static const WALK_SCHEMA_2 = ##"
{
    "type": "object",
    "properties": {
        "field": {
            "anyOf": [
                {
                    "type": "string"
                }
            ]
        }
    }
}"##

    private static let WALK_DATA = JsonValue.fromStr(
        ##"
{
    "property1": "sample1",
    "property2": "sample2", 
    "property3": {
        "street_address": "test-address",
        "phone_number": {
            "country-code": "091",
            "number": "123456789"
        }
    }
}
"##)
}

// cjlint-ignore -start !G.ITF.04 - The type of parameter '...' is interface, please avoid directly using interface as type parameter
class WalkCustomKeyword <: Keyword {
    public func getValue(): String {
        return "custom-keyword"
    }

    public override func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
        schemaNode: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        if (schemaNode.isJsArray()) {
            return WalkCustomValidator(schemaLocation, evaluationPath, schemaNode)
        }
        return Option<JsonValidator>.None
    }
}

class WalkCustomValidator <: AbstractJsonValidator {
    init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue) {
        super(schemaLocation, evaluationPath, schemaNode, WalkCustomKeyword())
    }

    public override func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Unit {
        // Walk custom validator doesn't produce validation errors
    }

    public override func walk(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath, _: Bool): Unit {
        // Walk custom validator doesn't produce validation errors
    }
}

class AllKeywordListener <: JsonSchemaWalkListener {
    // cjlint-ignore -start !G.VAR.02
    public func onWalkStart(keywordWalkEvent: WalkEvent): WalkFlow {
        let keyWordName = keywordWalkEvent.getKeyword()
        let schemaNode = keywordWalkEvent.getSchema().getSchemaNode()
        let collectorContext = keywordWalkEvent.getExecutionContext().getCollectorContext()
        if (collectorContext.get(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE).isNone()) {
            collectorContext.add(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE, CollectorMapValue.JsonValue(JsonObject()))
        }
        if (keyWordName == JsonWalkTest.CUSTOM_KEYWORD &&
            schemaNode.tryNestedField(JsonWalkTest.CUSTOM_KEYWORD).getOrThrow().isJsArray()) {
            let collector = getCollector(keywordWalkEvent.getExecutionContext())
            let title = schemaNode.tryNestedField("title").getOrThrow().asString().getValue().toUpper()
            collector.put(StringCacheManager.intern(title), keywordWalkEvent.getInstanceNode())
        }
        return WalkFlow.CONTINUE
    }
    // cjlint-ignore -end !G.VAR.02

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }

    private func getCollector(executionContext: ExecutionContext): JsonObject {
        let collector = executionContext.getCollectorContext().get(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE)
        if (let Some(existingCollector) <- collector) {
            match (existingCollector) {
                case CollectorMapValue.JsonValue(node) => return (node as JsonObject).getOrThrow()
                case _ =>
                    let newCollector = JsonObject()
                    executionContext
                        .getCollectorContext()
                        .add(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE, CollectorMapValue.JsonValue(newCollector))
                    newCollector
            }
        } else {
            let newCollector = JsonObject()
            executionContext
                .getCollectorContext()
                .add(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE, CollectorMapValue.JsonValue(newCollector))
            return newCollector
        }
    }
}

class RefKeywordListener <: JsonSchemaWalkListener {
    public func onWalkStart(keywordWalkEvent: WalkEvent): WalkFlow {
        let collectorContext = keywordWalkEvent.getExecutionContext().getCollectorContext()
        let schemaNode = keywordWalkEvent.getSchema().getSchemaNode()
        if (collectorContext.get(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE).isNone()) {
            collectorContext.add(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE, CollectorMapValue.JsonValue(JsonObject()))
        }
        let collector = getCollector(keywordWalkEvent.getExecutionContext())
        let title = schemaNode.tryNestedField("title").getOrThrow().asString().getValue().toLower()
        collector.put(StringCacheManager.intern(title), keywordWalkEvent.getInstanceNode())
        WalkFlow.SKIP
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }

    private func getCollector(executionContext: ExecutionContext): JsonObject {
        let collector = executionContext.getCollectorContext().get(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE)
        if (let Some(existingCollector) <- collector) {
            match (existingCollector) {
                case CollectorMapValue.JsonValue(node) => return (node as JsonObject).getOrThrow()
                case _ =>
                    let newCollector = JsonObject()
                    executionContext
                        .getCollectorContext()
                        .add(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE, CollectorMapValue.JsonValue(newCollector))
                    newCollector
            }
        } else {
            let newCollector = JsonObject()
            executionContext
                .getCollectorContext()
                .add(JsonWalkTest.SAMPLE_WALK_COLLECTOR_TYPE, CollectorMapValue.JsonValue(newCollector))
            return newCollector
        }
    }
}

class PropertiesKeywordListener <: JsonSchemaWalkListener {
    public func onWalkStart(keywordWalkEvent: WalkEvent): WalkFlow {
        let schemaNode = keywordWalkEvent.getSchema().getSchemaNode()
        if (schemaNode.tryNestedField("title").getOrThrow().asString().getValue() == "Property3") {
            return WalkFlow.SKIP
        }
        return WalkFlow.CONTINUE
    }

    public func onWalkEnd(_: WalkEvent, _: Set<ValidationMessage>): Unit {
        // Do nothing
    }
}
// cjlint-ignore -end !G.ITF.04 
