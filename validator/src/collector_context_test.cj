package jsonschemavalidator

import std.collection.ArrayList
import std.collection.HashMap
import std.collection.HashSet
import std.collection.Set
import std.sort.sort
import std.sync.AtomicInt32
import std.sync.ReentrantMutex
import std.unittest.Configuration
import std.unittest.DataStrategyProcessor
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.BeforeEach
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind

@Test
public class CollectorContextTest {
    public static let SAMPLE_COLLECTOR: String = "sampleCollector"
    public static let SAMPLE_COLLECTOR_OTHER: String = "sampleCollectorOther"

    private var jsonSchema: ?JsonSchema = Option<JsonSchema>.None
    private var jsonSchemaForCombine: ?JsonSchema = Option<JsonSchema>.None

    @BeforeEach
    public func setup(): Unit {
        setupSchema()
    }

    private func getJsonMetaSchema(uri: String): JsonMetaSchema {
        JsonMetaSchema
            .builder(uri, JsonMetaSchema.getV201909())
            .keyword(CustomKeyword())
            .keyword(CustomKeyword1())
            .format(SampleFormat())
            .build()
    }

    //cjlint-ignore -start !G.OTH.03
    private func setupSchema() {
        let metaSchema = getJsonMetaSchema("https://github.com/networknt/json-schema-validator/tests/schemas/example01")

        let schemaFactory = JsonSchemaFactory
            .builder(JsonSchemaFactory.getInstance(VersionFlag.V201909))
            .metaSchema(metaSchema)
            .build()

        let schemaValidatorsConfig = SchemaValidatorsConfig.builder().build()
        jsonSchema = schemaFactory.getSchema(getSchemaString(), schemaValidatorsConfig)
        jsonSchemaForCombine = schemaFactory.getSchema(getSchemaStringMultipleProperties(), schemaValidatorsConfig)
    }

    private func getSchemaString(): String {
        ##"{
            "$schema": "https://github.com/networknt/json-schema-validator/tests/schemas/example01",
            "title": "Sample test schema",
            "description": "Sample schema definition",
            "type": "object",
            "properties": {
                "test-property1": {
                    "title": "Test Property1",
                    "type": "string",
                    "custom-keyword": ["x", "y"]
                },
                "test-property2": {
                    "title": "Test Property2",
                    "type": "string",
                    "custom-keyword": ["x", "y"]
                }
            },
            "additionalProperties": false,
            "required": ["test-property1"]
        }"##
    }
    private func getSchemaStringMultipleProperties(): String {
        ##"{
            "$schema": "https://github.com/networknt/json-schema-validator/tests/schemas/example01",
            "title": "Sample test schema",
            "description": "Sample schema definition",
            "type": "object",
            "properties": {
                "property1": {
                    "title": "Property1",
                    "type": "string",
                    "custom-keyword1": ["x", "y"],
                    "format": "sample-format"
                },
                "property2": {
                    "title": "Property2",
                    "type": "string",
                    "custom-keyword1": ["x", "y"]
                },
                "property3": {
                    "title": "Property3",
                    "type": "string",
                    "custom-keyword1": ["x", "y"]
                }
            }
        }"##
    }
    //cjlint-ignore -end !G.OTH.03

    @TestCase
    public func testCollectorContextWithKeyword(): Unit {
        let validationResult = validate("{\"test-property1\":\"sample1\",\"test-property2\":\"sample2\"}")
        @Assert(validationResult.getValidationMessages().size, 0)

        match (validationResult.getCollectorContext().get(SAMPLE_COLLECTOR).getOrThrow()) {
            case CollectorMapValue.ArrayListValue(contextValues) =>
                @Assert(contextValues.size, 2)
                sort(contextValues)
                @Assert(contextValues[0], "actual_value_added_to_context1")
                @Assert(contextValues[1], "actual_value_added_to_context2")
            case CollectorMapValue.CollectorValue(collector) => @Fail("CollectorMapValue is CollectorValue")
            case CollectorMapValue.StringValue(str) => @Fail("CollectorMapValue is StringValue")
            case CollectorMapValue.AtomicInt32Value(count) => @Fail("CollectorMapValue is AtomicInt32Value")
            case CollectorMapValue.ArrayListValueOfWalkEvent(list) => @Fail("CollectorMapValue is ArrayListValueOfWalkEvent")
        }
    }

    @TestCase
    public func testCollectorContextWithMultipleThreads(): Unit {
        let validationTask1 = {
            => validate("{\"test-property1\":\"sample1\" }")
        }

        let validationTask2 = {
            => validate("{\"test-property1\":\"sample2\" }")
        }

        let validationTask3 = {
            => validate("{\"test-property1\":\"sample3\" }")
        }

        let futures = ArrayList<Future<ValidationResult>>()
        futures.add(spawn {validationTask1()})
        futures.add(spawn {validationTask2()})
        futures.add(spawn {validationTask3()})

        let validationResult1 = futures[0].get()
        let validationResult2 = futures[1].get()
        let validationResult3 = futures[2].get()

        @Assert(validationResult1.getValidationMessages().size, 0)
        @Assert(validationResult2.getValidationMessages().size, 0)
        @Assert(validationResult3.getValidationMessages().size, 0)

        let contextValue1 = validationResult1.getCollectorContext().get(SAMPLE_COLLECTOR)
        let contextValue2 = validationResult2.getCollectorContext().get(SAMPLE_COLLECTOR)
        let contextValue3 = validationResult3.getCollectorContext().get(SAMPLE_COLLECTOR)

        match (contextValue1.getOrThrow()) {
            case CollectorMapValue.ArrayListValue(list) => @Assert(list[0], "actual_value_added_to_context1")
            case _ => @Fail("CollectorMapValue is not ArrayListValue")
        }
        match (contextValue2.getOrThrow()) {
            case CollectorMapValue.ArrayListValue(list) => @Assert(list[0], "actual_value_added_to_context2")
            case _ => @Fail("CollectorMapValue is not ArrayListValue")
        }
        match (contextValue3.getOrThrow()) {
            case CollectorMapValue.ArrayListValue(list) => @Assert(list[0], "actual_value_added_to_context3")
            case _ => @Fail("CollectorMapValue is not ArrayListValue")
        }
    }

    @TestCase
    public func testCollectorGetAll(): Unit {
        let executionContext = jsonSchemaForCombine.getOrThrow().createExecutionContext()
        executionContext.getExecutionConfig().setFormatAssertionsEnabled(true)
        let messages = jsonSchemaForCombine
            .getOrThrow()
            .validate(executionContext,
                JsonValue.fromStr("{\"property1\":\"sample1\",\"property2\":\"sample2\",\"property3\":\"sample3\"}"))
        let validationResult = ValidationResult(messages, executionContext)
        let collectorContext = validationResult.getCollectorContext()
        collectorContext.loadCollectors()

        let sampleCollectorResult = collectorContext.get(SAMPLE_COLLECTOR)
        let sampleCollectorOtherResult = collectorContext.get(SAMPLE_COLLECTOR_OTHER)

        match (sampleCollectorResult.getOrThrow()) {
            case CollectorMapValue.ArrayListValue(list) => @Assert(list.size, 1)
            case _ => @Fail("CollectorMapValue is not ArrayListValue")
        }
        match (sampleCollectorOtherResult.getOrThrow()) {
            case CollectorMapValue.ArrayListValue(list) => @Assert(list.size, 3)
            case _ => @Fail("CollectorMapValue is not ArrayListValue")
        }
    }

    private func validate(jsonString: String): ValidationResult {
        let js = jsonSchema.getOrThrow()
        let executionContext = js.createExecutionContext()
        let messages = js.validate(executionContext, JsonValue.fromStr(jsonString))
        executionContext.getCollectorContext().loadCollectors()
        return ValidationResult(messages, executionContext)
    }

    @TestCase
    public func testConstructor(): Unit {
        let context = CollectorContext()
        @Assert(context.getCollectorMap().isEmpty(), true)
        @Assert(context.getAll().isEmpty(), true)
    }

    @TestCase
    public func testConstructorWithMap(): Unit {
        let collectorMap = HashMap<String, CollectorMapValue>()
        let collectorLoadMap = HashMap<String, CollectorMapValue>()
        let context = CollectorContext(collectorMap, collectorLoadMap)
        @Assert(context.getCollectorMap().size, collectorMap.size)
    }

    @TestCase
    public func testConcurrency(): Unit {
        let collectorContext = CollectorContext()
        let metaSchema = JsonMetaSchema.builder(JsonMetaSchema.getV202012()).keyword(CollectKeyword()).build()
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012, {builder => builder.metaSchema(metaSchema)})
        let schema = factory.getSchema(##"{
    "collect": true
}"##)

        let futures = Array<Future<Unit>>(50) {
            _ => spawn {
                schema.validate("1", InputFormat.JSON,
                    {executionContext: ExecutionContext => executionContext.setCollectorContext(collectorContext)})
            }
        }

        for (future in futures) {
            future.get()
        }

        collectorContext.loadCollectors()
        match (collectorContext.get("collect").getOrThrow()) {
            case CollectorMapValue.AtomicInt32Value(count) => @Assert(count.load(), Int32(50))
            case _ => @Fail("CollectorMapValue is not AtomicInt32Value")
        }
    }

    @TestCase
    public func testIterate(): Unit {
        let collectorContext = CollectorContext()
        let metaSchema = JsonMetaSchema.builder(JsonMetaSchema.getV202012()).keyword(CollectKeyword()).build()
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012, {builder => builder.metaSchema(metaSchema)})
        let schema = factory.getSchema(##"{
    "collect": true
}"##)

        for (i in 0..50) {
            schema.validate("1", InputFormat.JSON,
                {executionContext: ExecutionContext => executionContext.setCollectorContext(collectorContext)})
        }

        collectorContext.loadCollectors()
        match (collectorContext.get("collect").getOrThrow()) {
            case CollectorMapValue.AtomicInt32Value(count) => @Assert(count.load(), Int32(50))
            case _ => @Fail("CollectorMapValue is not AtomicInt32Value")
        }
    }

    @TestCase
    public func testIterateWalk(): Unit {
        let collectorContext = CollectorContext()
        let metaSchema = JsonMetaSchema.builder(JsonMetaSchema.getV202012()).keyword(CollectKeyword()).build()
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012, {builder => builder.metaSchema(metaSchema)})
        let schema = factory.getSchema(##"{
    "collect": true
}"##)

        for (i in 0..50) {
            schema.walk("1", InputFormat.JSON, false,
                {executionContext: ExecutionContext => executionContext.setCollectorContext(collectorContext)})
        }

        collectorContext.loadCollectors()
        match (collectorContext.get("collect").getOrThrow()) {
            case CollectorMapValue.AtomicInt32Value(count) => @Assert(count.load(), Int32(50))
            case _ => @Fail("CollectorMapValue is not AtomicInt32Value")
        }
    }

    @TestCase
    public func testIterateWalkValidate(): Unit {
        let collectorContext = CollectorContext()
        let metaSchema = JsonMetaSchema.builder(JsonMetaSchema.getV202012()).keyword(CollectKeyword()).build()
        let factory = JsonSchemaFactory.getInstance(VersionFlag.V202012, {builder => builder.metaSchema(metaSchema)})
        let schema = factory.getSchema(##"{
    "collect": true
}"##)

        for (i in 0..50) {
            schema.walk("1", InputFormat.JSON, true,
                {executionContext: ExecutionContext => executionContext.setCollectorContext(collectorContext)})
        }

        collectorContext.loadCollectors()
        match (collectorContext.get("collect").getOrThrow()) {
            case CollectorMapValue.AtomicInt32Value(count) => @Assert(count.load(), Int32(50))
            case _ => @Fail("CollectorMapValue is not AtomicInt32Value")
        }
    }
}

class CustomKeyword <: AbstractKeyword {
    public init() {
        super("custom-keyword")
    }

    public override func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
        schemaNode: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        if (schemaNode.isJsArray()) {
            return CustomValidator(schemaLocation, evaluationPath, schemaNode)
        }
        return Option<JsonValidator>.None
    }
}

// cjlint-ignore -start !G.ITF.04
class CustomValidator <: AbstractJsonValidator {
    public init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue) {
        super(schemaLocation, evaluationPath, schemaNode, CustomKeyword())
    }

    public override func validate(executionContext: ExecutionContext, node: JsonValue, _: JsonValue, _: JsonNodePath): Set<ValidationMessage> {
        let collectorContext = executionContext.getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()
        if (let Some(existingCollector) <- collectorMap.get(CollectorContextTest.SAMPLE_COLLECTOR)) {
            match (existingCollector) {
                case CollectorMapValue.CollectorValue(collector) => collector.combine(
                    CollectorMapValue.StringValue(node.tryAsString().getOrThrow()))
                case _ => ()
            }
        } else {
            let customCollector = CustomCollector()
            collectorMap[CollectorContextTest.SAMPLE_COLLECTOR] = CollectorMapValue.CollectorValue(customCollector)
            customCollector.combine(CollectorMapValue.StringValue(node.tryAsString().getOrThrow()))
        }
        return HashSet<ValidationMessage>()
    }

    public override func walk(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath, _: Bool): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
}

class CustomCollector <: AbstractCollector {
    private var returnList: ArrayList<String> = ArrayList<String>()
    private var referenceMap: HashMap<String, String> = HashMap<String, String>()

    public init() {
        referenceMap = HashMap<String, String>()
        referenceMap["sample1"] = "actual_value_added_to_context1"
        referenceMap["sample2"] = "actual_value_added_to_context2"
        referenceMap["sample3"] = "actual_value_added_to_context3"
    }

    public override func collect(): CollectorMapValue {
        CollectorMapValue.ArrayListValue(returnList)
    }

    public func combine(object: CollectorMapValue): Unit {
        match (object) {
            // cjlint-ignore -start !G.ERR.03
            case CollectorMapValue.StringValue(str) => returnList.add(referenceMap.get(str).getOrThrow())
            // cjlint-ignore -end !G.ERR.03
            case _ => @Fail("Not a string!")
        }
    }
}

class CustomKeyword1 <: AbstractKeyword {
    public init() {
        super("custom-keyword1")
    }

    public override func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
        schemaNode: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        if (schemaNode.isJsArray()) {
            return CustomValidator1(schemaLocation, evaluationPath, schemaNode)
        }
        return Option<JsonValidator>.None
    }
}

class CustomValidator1 <: AbstractJsonValidator {
    public init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue) {
        super(schemaLocation, evaluationPath, schemaNode, CustomKeyword1())
    }

    public override func validate(executionContext: ExecutionContext, node: JsonValue, _: JsonValue, _: JsonNodePath): Set<ValidationMessage> {
        let collectorContext = executionContext.getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()

        if (let Some(existingList) <- collectorMap.get(CollectorContextTest.SAMPLE_COLLECTOR_OTHER)) {
            match (existingList) {
                case CollectorMapValue.ArrayListValue(list) => list.add(node.tryAsString().getOrThrow())
                case _ => ()
            }
        } else {
            let newList = ArrayList<String>()
            newList.add(node.tryAsString().getOrThrow())
            collectorMap[CollectorContextTest.SAMPLE_COLLECTOR_OTHER] = CollectorMapValue.ArrayListValue(newList)
        }

        return HashSet<ValidationMessage>()
    }

    public override func walk(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath, _: Bool): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }
}

class CollectKeyword <: AbstractKeyword {
    public init() {
        super("collect")
    }

    public override func newValidator(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath,
        schemaNode: JsonValue, _: ?JsonSchema, _: ValidationContext): ?JsonValidator {
        if (schemaNode.isJsBool()) {
            return CollectValidator(schemaLocation, evaluationPath, schemaNode)
        }
        return Option<JsonValidator>.None
    }
}

class CollectValidator <: AbstractJsonValidator {
    private static let lock = ReentrantMutex()
    
    public init(schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue) {
        super(schemaLocation, evaluationPath, schemaNode, CollectKeyword())
    }

    public override func validate(executionContext: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Set<ValidationMessage> {
        let collectorContext = executionContext.getCollectorContext()
        let collectorMap = collectorContext.getCollectorMap()
        
        synchronized(CollectValidator.lock) {
            if (let Some(existingCount) <- collectorMap.get("collect")) {
                match (existingCount) {
                    case CollectorMapValue.AtomicInt32Value(count) => count.fetchAdd(1)
                    case _ => ()
                }
            } else {
                let count = AtomicInt32(0)
                count.fetchAdd(1)
                collectorMap["collect"] = CollectorMapValue.AtomicInt32Value(count)
            }
        }

        return HashSet<ValidationMessage>()
    }

    public override func walk(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath, shouldValidateSchema: Bool): Set<ValidationMessage> {
        if (!shouldValidateSchema) {
            let collectorContext = executionContext.getCollectorContext()
            let collectorMap = collectorContext.getCollectorMap()
            
            synchronized(CollectValidator.lock) {
                if (let Some(existingCount) <- collectorMap.get("collect")) {
                    match (existingCount) {
                        case CollectorMapValue.AtomicInt32Value(count) => count.fetchAdd(1)
                        case _ => ()
                    }
                } else {
                    let count = AtomicInt32(0)
                    count.fetchAdd(1)
                    collectorMap["collect"] = CollectorMapValue.AtomicInt32Value(count)
                }
            }
        }
        super.walk(executionContext, node, rootNode, instanceLocation, shouldValidateSchema)
    }
}
// cjlint-ignore -end !G.ITF.04

class SampleFormat <: Format {
    // cjlint-ignore -start !G.VAR.02
    public override func matches(executionContext: ExecutionContext, value: ?String): Bool {
        if (let Some(str) <- value) {
            let collectorContext = executionContext.getCollectorContext()
            if (let Some(collector) <- collectorContext.get(CollectorContextTest.SAMPLE_COLLECTOR)) {
                match (collector) {
                    case CollectorMapValue.ArrayListValue(list) => list.add(str)
                    case _ => ()
                }
            } else {
                let list = ArrayList<String>()
                list.add(str)
                collectorContext.add(CollectorContextTest.SAMPLE_COLLECTOR, CollectorMapValue.ArrayListValue(list))
            }
        }
        return true
    }
    // cjlint-ignore -end !G.VAR.02

    public override func getName(): String {
        return "sample-format"
    }

    public override func getErrorMessageDescription(): String {
        return ""
    }
}
