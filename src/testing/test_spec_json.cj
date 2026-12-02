package jsonschemavalidator.testing

import stdxlocal.encoding.json.JsonValue

/**
 * Represents a single test loaded from a JSON file.
 */
public class TestSpecJson <: ToString {
    /**
     * The test description, briefly explaining which behavior it exercises
     * (Required)
     */
    private let description: String

    /**
     * The instance which should be validated against the schema in "schema".
     * (Required)
     */
    private let data: JsonValue

    /**
     * Config information to be provided for {@link SchemaValidatorsConfig} with which schema can be validated
     * <p>
     * This is an extension of the schema used to describe tests in the
     * compliance suite
     */
    private let config: ?JsonValue

    /**
     * Indicates whether this test should be executed
     * <p>
     * This is an extension of the schema used to describe tests in the
     * compliance suite
     * </p>
     */
    private let disabled: Bool

    /**
     * Whether the validation process of this instance should consider the instance
     * valid or not (Required)
     */
    private let valid: Bool

    public func getDescription(): String {
        description
    }

    public func getData(): JsonValue {
        data
    }

    public func isDisabled(): Bool {
        disabled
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
        disabled: Bool,
        valid: Bool
    ) {
        this.description = description
        this.data = data
        this.config = config
        this.valid = valid
        this.disabled = disabled
    }

    public override func toString(): String {
        "TestSpecJson(description: ${description}, data: ${data.toString()}, valid: ${valid})"
    }
}
