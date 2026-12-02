package jsonschemavalidator.testing

import std.collection.ArrayList
import std.collection.collectArray
import std.collection.forEach
import std.collection.map
import std.fs.Path
import stdxlocal.encoding.json.ToJson
import stdxlocal.encoding.json.JsonValue

/**
 * An individual test case, containing multiple testSpecs of a single schema's
 * behavior
 */
public class TestCaseJson <: ToString {
    private let fileName: String
    private let description: String
    private let schema: JsonValue
    private let tests: Array<TestSpecJson>
    private let disabled: Bool
    private var source: ?TestSourceJson = None

    /*
     * JSON file name where this test case resides.
     */
    public func getFileName(): String {
        fileName
    }

    /**
     * Test case description.
     */
    public func getDescription(): String {
        description
    }

    /**
     * A valid JSON Schema. One written for the corresponding version directory that the file sits within.
     */
    public func getSchema(): JsonValue {
        schema
    }

    /**
     * A set of related tests all using the same schema.
     */
    public func getTestSpecs(): Array<TestSpecJson> {
        tests
    }

    /**
     * Indicates whether this test-case should be executed.
     * This is an extension of the schema used to describe tests
     * in the compliance suite.
     *
     * @throws IllegalStateException when source is not set
     */
    public func isDisabled(): Bool {
        disabled
    }

    /**
     * @throws IllegalStateException when source is not set
     */
    public func getSource(): TestSourceJson {
        source.getOrDefault({=> throw IllegalStateException("Source is not set")})
    }

    /**
     * @throws IllegalStateException when source is not set
     */
    public func getSpecification(): Path {
        source.getOrDefault({=> throw IllegalStateException("Source is not set")}).getPath()
    }

    public func setSource(source: TestSourceJson): Unit {
        this.source = source
    }

    public init(
        fileName: String,
        description: String,
        schema: JsonValue,
        disabled: Bool,
        tests: Array<TestSpecJson>
    ) {
        this.fileName = fileName
        this.description = description
        this.schema = schema
        this.disabled = disabled
        this.tests = tests
    }

    public override func toString(): String {
        "TestCaseJson(description: ${description}, schema: ${schema}, tests: ${tests.size})"
    }
}
