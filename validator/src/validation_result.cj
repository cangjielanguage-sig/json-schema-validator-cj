package jsonschemavalidator

import std.collection.HashSet
import std.collection.Set

/**
 * The result of JSON schema validation containing validation messages and collector context
 */
public class ValidationResult {
    private let validationMessages: Set<ValidationMessage>
    private let executionContext: ExecutionContext

    public init(validationMessages: Set<ValidationMessage>, executionContext: ExecutionContext) {
        this.validationMessages = validationMessages
        this.executionContext = executionContext
    }

    public init() {
        this.validationMessages = HashSet<ValidationMessage>()
        this.executionContext = ExecutionContext()
    }

    public func getValidationMessages(): Set<ValidationMessage> {
        return this.validationMessages
    }

    public func getExecutionContext(): ExecutionContext {
        return this.executionContext
    }

    public func getCollectorContext(): CollectorContext {
        return this.executionContext.getCollectorContext()
    }
}
