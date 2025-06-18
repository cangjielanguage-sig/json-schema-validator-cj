package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import jsonschemavalidator.exceptions.ValidationMessage

/**
 * The result of JSON schema validation containing validation messages and collector context
 */
public class ValidationResult {
    private let validationMessages: Set<ValidationMessage>
    private let collectorContext: CollectorContext

    public init(validationMessages: Set<ValidationMessage>, collectorContext: CollectorContext) {
        this.validationMessages = validationMessages
        this.collectorContext = collectorContext
    }

    public init() {
        this.validationMessages = HashSet<ValidationMessage>()
        this.collectorContext = CollectorContext()
    }

    public func getValidationMessages(): Set<ValidationMessage> {
        return this.validationMessages
    }

    public func getCollectorContext(): CollectorContext {
        return this.collectorContext
    }
}
