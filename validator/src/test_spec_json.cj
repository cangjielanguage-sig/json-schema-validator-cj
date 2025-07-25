package jsonschemavalidator

import stdx.encoding.json.JsonValue

/**
 * Represents a single test loaded from a JSON file.
 */
public class TestSpecJson <: ToString {
    private let description: String
    private let data: JsonValue
    private let config: ?JsonValue
    private let valid: Bool

    public func getDescription(): String {
        description
    }

    public func getData(): JsonValue {
        data
    }

    public func isValid(): Bool {
        valid
    }

    public func getConfig(): ?JsonValue {
        config
    }

    public init(
        description: String,
        data: JsonValue,
        config: ?JsonValue,
        valid: Bool
    ) {
        this.description = description
        this.data = data
        this.config = config
        this.valid = valid
    }

    public override func toString(): String {
        "TestSpecJson(description: ${description}, data: ${data.toString()}, valid: ${valid})"
    }
}
