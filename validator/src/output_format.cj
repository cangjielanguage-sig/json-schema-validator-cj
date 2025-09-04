package jsonschemavalidator

import std.collection.Set
import jsonschemavalidator.output.OutputFlag

/**
 * @brief Formats the validation results.
 *
 * OutputFormat is a generic interface for formatting validation results
 * into different output types. Implementations can customize execution
 * context and format validation messages according to specific needs.
 *
 * @param <T> the result type
 * @see ValidationMessage
 * @see ExecutionContext
 * @see ValidationContext
 */
public interface OutputFormat<T> {
    /**
     * @brief Customize the execution context before validation.
     *
     * The validation context should only be used for reference as it is shared.
     *
     * @param executionContext the execution context to customize
     * @param validationContext the validation context for reference
     */
    func customize(_: ExecutionContext, _: ValidationContext): Unit {
        // Default implementation - empty
    }

    /**
     * @brief Formats the validation results.
     *
     * @param jsonSchema the schema used for validation
     * @param validationMessages the validation messages from validation
     * @param executionContext the execution context
     * @param validationContext the validation context
     * @return the formatted result of type T
     */
    func format(
        jsonSchema: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        validationContext: ValidationContext
    ): T
}

/**
 * @brief The Default output format.
 *
 * DefaultOutputFormat returns validation messages as-is without any
 * transformation. It disables annotation collection for performance.
 *
 * @see OutputFormat
 * @see ValidationMessage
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
 * @brief The Boolean output format.
 *
 * BooleanOutputFormat returns a boolean indicating whether validation
 * passed (true) or failed (false). It enables fail-fast mode and
 * disables annotation collection for optimal performance.
 *
 * @see OutputFormat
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
 * @brief The List output format.
 *
 * ListOutputFormat formats validation results as a list-based OutputUnit.
 * It uses an assertion mapper to transform validation messages into
 * assertion error values.
 *
 * @see OutputFormat
 * @see OutputUnit
 * @see AssertionErrorValue
 */
public class ListOutputFormat <: OutputFormat<OutputUnit> {
    private let assertionMapper: (ValidationMessage) -> AssertionErrorValue

    /**
     * @brief Creates a ListOutputFormat with default assertion mapper.
     */
    public init() {
        assertionMapper = {validationMessage => OutputUnitData.formatAssertion(validationMessage)}
    }

    /**
     * @brief Creates a ListOutputFormat with custom assertion mapper.
     * @param assertionMapper function to map validation messages to assertion error values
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
 * @brief The Hierarchical output format.
 *
 * HierarchicalOutputFormat formats validation results as a hierarchical
 * OutputUnit structure. It uses an assertion mapper to transform validation
 * messages and organizes them in a tree-like structure.
 *
 * @see OutputFormat
 * @see OutputUnit
 * @see AssertionErrorValue
 */
public class HierarchicalOutputFormat <: OutputFormat<OutputUnit> {
    private let assertionMapper: (ValidationMessage) -> AssertionErrorValue

    /**
     * @brief Creates a HierarchicalOutputFormat with default assertion mapper.
     */
    public init() {
        assertionMapper = {validationMessage => OutputUnitData.formatAssertion(validationMessage)}
    }

    /**
     * @brief Creates a HierarchicalOutputFormat with custom assertion mapper.
     * @param assertionMapper function to map validation messages to assertion error values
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
 * @brief The Result output format.
 *
 * ResultOutputFormat wraps validation messages and execution context
 * into a ValidationResult object. This format is currently not exposed
 * to consumers and is used internally.
 *
 * @see OutputFormat
 * @see ValidationResult
 * @see ValidationMessage
 * @see ExecutionContext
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
 * @brief Formats for validation output.
 *
 * This class provides static instances of different output formats for validation
 * results including default, boolean, list, hierarchical, and result formats.
 *
 * @see OutputFormat
 * @see ValidationMessage
 * @see JsonSchema
 */
public class OutputFormats {
    /**
     * @brief The Default output format instance.
     *
     * Returns validation messages as-is without transformation.
     */
    public static let DEFAULT: DefaultOutputFormat = DefaultOutputFormat()

    /**
     * @brief The Boolean output format instance.
     *
     * Returns true if validation passed, false if validation failed.
     */
    public static let BOOLEAN: BooleanOutputFormat = BooleanOutputFormat()

    /**
     * @brief The Flag output format instance.
     *
     * Formats validation results as a list-based OutputUnit structure.
     */
    public static let FLAG: FlagOutputFormat = FlagOutputFormat()

    /**
     * @brief The List output format instance.
     *
     * Formats validation results as a list-based OutputUnit structure.
     */
    public static let LIST: ListOutputFormat = ListOutputFormat()

    /**
     * @brief The Hierarchical output format instance.
     *
     * Formats validation results as a hierarchical OutputUnit structure.
     */
    public static let HIERARCHICAL: HierarchicalOutputFormat = HierarchicalOutputFormat()

    /**
     * @brief The Result output format instance.
     *
     * Wraps validation messages and execution context into ValidationResult.
     * This is currently not exposed to consumers.
     */
    public static let RESULT: ResultOutputFormat = ResultOutputFormat()
}
