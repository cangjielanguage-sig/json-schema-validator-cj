package jsonschemavalidator

import std.collection.Set

/**
 * Formats the validation results.
 *
 * @param <T> the result type
 */
public interface OutputFormat<T> {
    /**
     * Customize the execution context before validation.
     *
     * The validation context should only be used for reference as it is shared.
     *
     * @param executionContext  the execution context
     * @param validationContext the validation context for reference
     */
    func customize(_: ExecutionContext, _: ValidationContext): Unit {
        // Default implementation - empty
    }

    /**
     * Formats the validation results.
     *
     * @param jsonSchema         the schema
     * @param validationMessages the validation messages
     * @param executionContext   the execution context
     * @param validationContext  the validation context
     *
     * @return the result
     */
    func format(
        jsonSchema: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        validationContext: ValidationContext
    ): T
}

/**
 * The Default output format.
 */
public class DefaultOutputFormat <: OutputFormat<Set<ValidationMessage>> {
    public override func customize(executionContext: ExecutionContext, _: ValidationContext): Unit {
        executionContext.getExecutionConfig().setAnnotationCollectionEnabled(false)
    }

    public override func format(
        _: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        _: ExecutionContext,
        _: ValidationContext
    ): Set<ValidationMessage> {
        validationMessages
    }
}

/**
 * The Boolean output format.
 */
public class BooleanOutputFormat <: OutputFormat<Bool> {
    public override func customize(executionContext: ExecutionContext, _: ValidationContext): Unit {
        executionContext.getExecutionConfig().setAnnotationCollectionEnabled(false)
        executionContext.getExecutionConfig().setFailFast(true)
    }

    public override func format(
        _: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        _: ExecutionContext,
        _: ValidationContext
    ): Bool {
        validationMessages.isEmpty()
    }
}

/**
 * The Flag output format.
 */
public class FlagOutputFormat <: OutputFormat<OutputFlag> {
    public override func customize(executionContext: ExecutionContext, _: ValidationContext): Unit {
        executionContext.getExecutionConfig().setAnnotationCollectionEnabled(false)
        executionContext.getExecutionConfig().setFailFast(true)
    }

    public override func format(
        _: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        _: ExecutionContext,
        _: ValidationContext
    ): OutputFlag {
        OutputFlag(validationMessages.isEmpty())
    }
}

/**
 * The List output format.
 */
public class ListOutputFormat <: OutputFormat<OutputUnit> {
    private let assertionMapper: (ValidationMessage) -> AssertionErrorValue

    public init() {
        assertionMapper = {validationMessage => OutputUnitData.formatAssertion(validationMessage)}
    }

    /**
     * Constructor.
     *
     * @param assertionMapper to map the assertion
     */
    public init(assertionMapper: (ValidationMessage) -> AssertionErrorValue) {
        this.assertionMapper = assertionMapper
    }

    public override func customize(_: ExecutionContext, _: ValidationContext): Unit {
        // Default implementation - empty
    }

    public override func format(
        _: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        validationContext: ValidationContext
    ): OutputUnit {
        ListOutputUnitFormatter.format(
            validationMessages,
            executionContext,
            validationContext,
            assertionMapper
        )
    }
}

/**
 * The Hierarchical output format.
 */
public class HierarchicalOutputFormat <: OutputFormat<OutputUnit> {
    private let assertionMapper: (ValidationMessage) -> AssertionErrorValue

    public init() {
        assertionMapper = {validationMessage => OutputUnitData.formatAssertion(validationMessage)}
    }

    /**
     * Constructor.
     *
     * @param assertionMapper to map the assertion
     */
    public init(assertionMapper: (ValidationMessage) -> AssertionErrorValue) {
        this.assertionMapper = assertionMapper
    }

    public override func customize(_: ExecutionContext, _: ValidationContext): Unit {
        // Default implementation - empty
    }

    public override func format(
        jsonSchema: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        validationContext: ValidationContext
    ): OutputUnit {
        HierarchicalOutputUnitFormatter.format(
            jsonSchema,
            validationMessages,
            executionContext,
            validationContext,
            assertionMapper
        )
    }
}

/**
 * The Result output format.
 *
 * This is currently not exposed to consumers.
 */
public class ResultOutputFormat <: OutputFormat<ValidationResult> {
    public override func customize(_: ExecutionContext, _: ValidationContext): Unit {
        // Default implementation - empty
    }

    public override func format(
        _: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        _: ValidationContext
    ): ValidationResult {
        ValidationResult(validationMessages, executionContext)
    }
}

/**
 * Static instances of output formats
 */
public class OutputFormats {
    /**
     * The Default output format.
     */
    public static let DEFAULT: DefaultOutputFormat = DefaultOutputFormat()

    /**
     * The Boolean output format.
     */
    public static let BOOLEAN: BooleanOutputFormat = BooleanOutputFormat()

    /**
     * The Flag output format.
     */
    public static let FLAG: FlagOutputFormat = FlagOutputFormat()

    /**
     * The List output format.
     */
    public static let LIST: ListOutputFormat = ListOutputFormat()

    /**
     * The Hierarchical output format.
     */
    public static let HIERARCHICAL: HierarchicalOutputFormat = HierarchicalOutputFormat()

    /**
     * The Result output format.
     *
     * This is currently not exposed to consumers.
     */
    public static let RESULT: ResultOutputFormat = ResultOutputFormat()
}
