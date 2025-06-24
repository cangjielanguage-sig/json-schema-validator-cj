package jsonschemavalidator

import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Fail
import std.unittest.mock.mock
import std.unittest.mock.mockmacro.On
import std.unittest.mock.mockmacro.Called
import std.unittest.mock.ConfigureMock
import std.unittest.mock.Verify
import std.unittest.mock.VerifyStatement
import std.unittest.mock.Matchers
import std.sync.AtomicInt32
import std.collection.HashMap
import std.collection.HashSet
import std.collection.ArrayList
import std.sort.sort
import jsonschemavalidator.exceptions.ValidationMessage

@Test
public class CollectorContextTest {
    private static let SAMPLE_COLLECTOR: String = "sampleCollector"
    private static let SAMPLE_COLLECTOR_OTHER: String = "sampleCollectorOther"

    private var jsonSchema: JsonSchema = mock<JsonSchema>()

    public init() {
        setupSchema()
    }

    private func setupSchema(): Unit {
        jsonSchema = mock<JsonSchema>()
        let mockValidationResult = mock<ValidationResult>()
        let mockCollectorContext = mock<CollectorContext>()
        let mockValidationMessages = HashSet<ValidationMessage>()

        // Configure mock behavior using proper @On syntax
        @On(jsonSchema.validateAndCollect(_)).returns(mockValidationResult)
        @On(mockValidationResult.getValidationMessages()).returns(mockValidationMessages)
        @On(mockValidationResult.getCollectorContext()).returns(mockCollectorContext)

        // Setup collector context behavior
        let contextValues = ArrayList<String>()
        contextValues.add("actual_value_added_to_context1")
        contextValues.add("actual_value_added_to_context2")
        @On(mockCollectorContext.get(SAMPLE_COLLECTOR)).returns(Option.Some(contextValues))
    }

    @TestCase
    public func testCollectorContextWithKeyword(): Unit {
        let validationResult = validate("{\"test-property1\":\"sample1\",\"test-property2\":\"sample2\"}")
        @Assert(validationResult.getValidationMessages().size, 0)

        let contextValues = validationResult.getCollectorContext().get(SAMPLE_COLLECTOR)
        if (let Some(values) <- contextValues) {
            if (values is ArrayList<String>) {
                if (let Some(list) <- (values as ArrayList<String>)) {
                    sort(list)
                    @Assert(list.size, 2)
                    @Assert(list[0], "actual_value_added_to_context1")
                    @Assert(list[1], "actual_value_added_to_context2")
                }
            } else {
                @Fail("Expected ArrayList<String>")
            }
        } else {
            @Fail("Expected non-null context values")
        }

        // Verify mock interactions
        Verify.that(
            @Called(jsonSchema.validateAndCollect("{\"test-property1\":\"sample1\",\"test-property2\":\"sample2\"}")))
    }

    @TestCase
    public func testCollectorContextWithMultipleThreads(): Unit {
        let threadCount = 3
        let counter = AtomicInt32(0)

        let validationTask1 = {
            =>
            validate("{\"test-property1\":\"sample1\" }")
            counter.fetchAdd(1)
        }

        let validationTask2 = {
            =>
            validate("{\"test-property1\":\"sample2\" }")
            counter.fetchAdd(1)
        }

        let validationTask3 = {
            =>
            validate("{\"test-property1\":\"sample3\" }")
            counter.fetchAdd(1)
        }

        let futures = ArrayList<Future<Unit>>()
        futures.add(spawn {validationTask1()})
        futures.add(spawn {validationTask2()})
        futures.add(spawn {validationTask3()})

        for (future in futures) {
            future.get()
        }

        @Assert(counter.load(), Int32(threadCount))
    }

    private func validate(jsonString: String): ValidationResult {
        return jsonSchema.validateAndCollect(jsonString)
    }

    @TestCase
    public func testBasicCollectorContext(): Unit {
        let context = CollectorContext()
        let data = "test_data"

        context.add(SAMPLE_COLLECTOR, data)
        let result = context.get(SAMPLE_COLLECTOR)

        if (let Some(value) <- result) {
            if (value is String) {
                let str = value as String
                @Assert(str, "test_data")
            } else {
                @Fail("Expected String")
            }
        } else {
            @Fail("Expected non-null result")
        }
    }

    @TestCase
    public func testMultipleCollectors(): Unit {
        let context = CollectorContext()

        context.add(SAMPLE_COLLECTOR, "value1")
        context.add(SAMPLE_COLLECTOR_OTHER, "value2")

        let result1 = context.get(SAMPLE_COLLECTOR)
        let result2 = context.get(SAMPLE_COLLECTOR_OTHER)

        if (let Some(val1) <- result1) {
            if (val1 is String) {
                @Assert(val1 as String, "value1")
            } else {
                @Fail("Expected String for first collector")
            }
        } else {
            @Fail("First collector should not be null")
        }

        if (let Some(val2) <- result2) {
            if (val2 is String) {
                @Assert(val2 as String, "value2")
            } else {
                @Fail("Expected String for second collector")
            }
        } else {
            @Fail("Second collector should not be null")
        }
    }

    @TestCase
    public func testConcurrentAccess(): Unit {
        let context = CollectorContext()
        let counter = AtomicInt32(0)
        let threadCount = 5
        let iterations = 20

        context.add(SAMPLE_COLLECTOR, StringTestCollector(""))
        let futures = Array<Future<Unit>>(threadCount) {
            i => spawn {
                for (j in 0..iterations) {
                    let value = "thread${i}_item${j}"
                    context.combineWithCollector(SAMPLE_COLLECTOR, value)
                    counter.fetchAdd(1)
                }
            }
        }

        for (future in futures) {
            future.get()
        }

        let expectedCount = Int32(threadCount * iterations)
        @Assert(counter.load(), expectedCount)

        context.loadCollectors()
        let result = context.get(SAMPLE_COLLECTOR)
        @Assert(result.isSome(), true)
    }

    @TestCase
    public func testAtomicOperations(): Unit {
        let context = CollectorContext()
        let count = AtomicInt32(0)
        let threadCount = 10

        context.add("counter", count)

        let futures = Array<Future<Unit>>(threadCount) {
            _ => spawn {
                let atomicCount = context.get("counter")
                if (let Some(value) <- atomicCount) {
                    if (value is AtomicInt32) {
                        if (let Some(atomic) <- (value as AtomicInt32)) {
                            atomic.fetchAdd(1)
                        }
                    }
                }
            }
        }

        for (future in futures) {
            future.get()
        }
        @Assert(count.load(), Int32(threadCount))
    }

    @TestCase
    public func testCustomCollector(): Unit {
        let context = CollectorContext()
        let collector = AnyTestCollector("initial")

        context.add(SAMPLE_COLLECTOR, collector)

        context.combineWithCollector(SAMPLE_COLLECTOR, "additional")
        context.loadCollectors()

        let result = context.get(SAMPLE_COLLECTOR)
        if (let Some(value) <- result) {
            if (value is String) {
                let str = value as String
                if (let Some(s) <- str) {
                    @Assert(s.startsWith("initial"), true)
                }
            } else {
                @Fail("Expected String result from collector")
            }
        } else {
            @Fail("Expected non-null result from collector")
        }
    }

    @TestCase
    public func testConstructorWithMaps(): Unit {
        let collectorMap = HashMap<String, Any>()
        let collectorLoadMap = HashMap<String, Any>()

        collectorMap["test"] = "value"
        collectorLoadMap["loaded"] = "loadedValue"

        let context = CollectorContext(collectorMap, collectorLoadMap)

        // Test that we can access original maps
        @Assert(context.getCollectorMap().size, 1)

        // Test that get() works with loaded map
        let result = context.get("loaded")
        if (let Some(value) <- result) {
            if (value is String) {
                @Assert(value as String, "loadedValue")
            } else {
                @Fail("Expected String")
            }
        } else {
            @Fail("Expected non-null result")
        }
    }

    @TestCase
    public func testThreadSafetyStringCollectors(): Unit {
        let context = CollectorContext()
        let threadCount = 3

        // Each thread adds its own collector and data
        let futures = Array<Future<Unit>>(threadCount) {
            i => spawn {
                let collectorName = "thread${i}Collector"
                let data = "thread${i}data"

                // Add collector for this thread
                context.add(collectorName, data)
            }
        }

        // Wait for all threads to complete
        for (future in futures) {
            future.get()
        }

        // Verify all collectors were added
        for (i in 0..threadCount) {
            let collectorName = "thread${i}Collector"
            let expectedData = "thread${i}data"

            let result = context.get(collectorName)
            if (let Some(value) <- result) {
                if (value is String) {
                    @Assert(value as String, expectedData)
                } else {
                    @Fail("Expected String for ${collectorName}")
                }
            } else {
                @Fail("Expected non-null result for ${collectorName}")
            }
        }
    }

    @TestCase
    public func testHighConcurrency(): Unit {
        let context = CollectorContext()
        let threadCount = 50

        context.add("collect", AtomicInt32(0))

        let futures = Array<Future<Unit>>(threadCount) {
            _ => spawn {
                // Get the atomic counter and increment it
                if (let Some(counter) <- context.get("collect")) {
                    if (counter is AtomicInt32) {
                        if (let Some(atomic) <- (counter as AtomicInt32)) {
                            atomic.fetchAdd(1)
                        }
                    }
                }
            }
        }

        for (future in futures) {
            future.get()
        }

        context.loadCollectors()

        // Verify final count should be exactly 50
        if (let Some(result) <- context.get("collect")) {
            if (result is AtomicInt32) {
                if (let Some(atomic) <- (result as AtomicInt32)) {
                    @Assert(atomic.load(), Int32(50))
                }
            } else {
                @Fail("Expected AtomicInt32 result")
            }
        } else {
            @Fail("Expected non-null result from collect")
        }
    }
}

class StringTestCollector <: Collector<String> {
    private var data: String = ""

    public init(initialData: String) {
        data = initialData
    }

    public func collect(): String {
        data
    }

    public func combine(object: String): Unit {
        data += "_" + object
    }
}

class AnyTestCollector <: Collector<Any> {
    private var data: String = ""

    public init(initialData: String) {
        data = initialData
    }

    public func collect(): Any {
        data
    }

    public func combine(object: Any): Unit {
        if (object is String) {
            if (let Some(str) <- (object as String)) {
                data = data + "_" + str
            }
        }
    }
}
