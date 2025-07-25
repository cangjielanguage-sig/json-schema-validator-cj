package jsonschemavalidator

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.forEach
import std.collection.map
import std.fs.Path
import stdx.encoding.json.ToJson
import stdx.encoding.json.JsonValue

/**
 * An individual test case, containing multiple testSpecs of a single schema's
 * behavior
 */
public class TestCaseJson <: ToString {
    /**
     * The test case description (Required)
     */
    private let description: String

    /**
     * A valid JSON Schema (one written for the corresponding version directory that
     * the file sits within). (Required)
     */
    private let schema: JsonValue

    /**
     * A set of related tests all using the same schema (Required)
     */
    private let tests: Array<TestSpecJson>

    /**
     * Indicates whether this test-case should be executed
     * <p>
     * This is an extension of the schema used to describe tests in the
     * compliance suite
     * </p>
     */
    private let disabled: Bool

    private var source: ?TestSourceJson = None

    public func getDescription(): String {
        description
    }

    public func getSchema(): JsonValue {
        schema
    }

    public func getTestSpecs(): Array<TestSpecJson> {
        tests
    }

    public func isDisabled(): Bool {
        disabled
    }

    public func getSource(): TestSourceJson {
        source.getOrThrow()
    }

    public func getSpecification(): Path {
        source.getOrThrow().getPath()
    }

    public func setSource(source: TestSourceJson): Unit {
        this.source = source
    }

    public init(
        description: String,
        schema: JsonValue,
        disabled: Bool,
        tests: Array<TestSpecJson>
    ) {
        this.description = description
        this.schema = schema
        this.disabled = disabled
        this.tests = tests
    }

    public override func toString(): String {
        "TestCaseJson(description: ${description}, schema: ${schema}, tests: ${tests.size})"
    }
}
