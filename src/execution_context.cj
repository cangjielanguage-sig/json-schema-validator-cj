package jsonschemavalidator

import std.collection.ArrayStack as Stack
import std.collection.HashSet
import std.collection.Set

/**
 * @brief Context for validation execution, provides configuration options.
 *
 * This class stores the execution context for validation runs including
 * configuration settings, collector context, and validation results.
 * It provides access to execution configuration and manages validation state.
 *
 * @see JsonSchema
 * @see ExecutionConfig
 * @see CollectorContext
 */
public class ExecutionContext {
    private var executionConfig: ExecutionConfig
    private var collectorContext: ?CollectorContext = None
    private var discriminatorContexts: ?Stack<DiscriminatorContext> = None
    private var annotations: ?JsonNodeAnnotations = None
    private var results: ?JsonNodeResults = None
    private var error: LazyHashSet<ValidationMessage> = LazyHashSet<ValidationMessage>()

    /**
     * This is used during the execution to determine if the validator should fail fast.
     */
    private var failFast: ?Bool = None

    /**
     * Depth of the currently evaluating $ref chain. A schema-graph cycle that
     * re-enters the same schema through $ref drives unbounded recursion during
     * validation; RefValidator uses this counter to break such cycles.
     */
    private var refEvaluationDepth: Int64 = 0

    /**
     * Identity keys of the (schemaLocation, instanceLocation) pairs currently
     * on the active $ref evaluation chain. Re-entering an identical pair is a
     * genuine circular $ref; counting only the chain depth would misclassify
     * legal deep nesting under recursive schemas (ref depth approximates the
     * instance depth) as a cycle.
     */
    private var refEvaluationChain: ?HashSet<String> = None

    /**
     * @brief Marks entering one level of $ref evaluation.
     * @param chainKey identity of the (schemaLocation, instanceLocation) pair
     * @return true when chainKey is already on the active chain, i.e. a
     *         circular $ref; the pair is then not recorded and the depth is
     *         not incremented. Otherwise the pair is recorded, the depth is
     *         incremented and false is returned.
     */
    public func enterRefEvaluation(chainKey: String): Bool {
        var chain: HashSet<String>
        if (let Some(existing) <- refEvaluationChain) {
            chain = existing
        } else {
            chain = HashSet<String>()
            refEvaluationChain = Some(chain)
        }
        if (chain.contains(chainKey)) {
            return true
        }
        chain.add(chainKey)
        refEvaluationDepth = refEvaluationDepth + 1
        return false
    }

    /**
     * @brief Marks leaving one level of $ref evaluation.
     * @param chainKey the identity passed to the matching enterRefEvaluation call
     */
    public func leaveRefEvaluation(chainKey: String): Unit {
        refEvaluationDepth = refEvaluationDepth - 1
        if (let Some(chain) <- refEvaluationChain) {
            chain.remove(chainKey)
        }
    }

    /**
     * @brief Gets the current $ref evaluation depth.
     * @return the current depth
     */
    public func getRefEvaluationDepth(): Int64 {
        return refEvaluationDepth
    }

    /**
     * @brief Creates an execution context with default configuration.
     */
    public init() {
        this(ExecutionConfig(), None)
    }

    /**
     * @brief Creates an execution context with a collector context.
     * @param collectorContext the collector context to use
     */
    public init(collectorContext: CollectorContext) {
        this(ExecutionConfig(), Some(collectorContext))
    }

    /**
     * @brief Creates an execution context with an execution configuration.
     * @param executionConfig the execution configuration to use
     */
    public init(executionConfig: ExecutionConfig) {
        this(executionConfig, None)
    }

    /**
     * @brief Creates an execution context with execution configuration and optional collector context.
     * @param executionConfig the execution configuration to use
     * @param collectorContext the collector context to use, or None for default
     */
    public init(executionConfig: ExecutionConfig, collectorContext: ?CollectorContext) {
        this.executionConfig = executionConfig
        this.collectorContext = collectorContext
    }

    /**
     * @brief Gets the collector context.
     * @return the collector context, creating a new one if none exists
     */
    public func getCollectorContext(): CollectorContext {
        if (let Some(context) <- collectorContext) {
            return context
        }
        let newContext = CollectorContext()
        collectorContext = Some(newContext)
        return newContext
    }

    /**
     * @brief Sets the collector context.
     * @param collectorContext the collector context to set
     */
    public func setCollectorContext(collectorContext: CollectorContext): Unit {
        this.collectorContext = Some(collectorContext)
    }

    /**
     * @brief Gets the execution configuration.
     * @return the execution configuration
     */
    public func getExecutionConfig(): ExecutionConfig {
        return executionConfig
    }

    /**
     * @brief Sets the execution configuration.
     * @param executionConfig the execution configuration to set
     */
    public func setExecutionConfig(executionConfig: ExecutionConfig): Unit {
        this.executionConfig = executionConfig
    }

    /**
     * @brief Gets the JSON node annotations.
     * @return the JSON node annotations, creating new ones if none exist
     */
    public func getAnnotations(): JsonNodeAnnotations {
        if (let Some(annot) <- annotations) {
            return annot
        }
        let newAnnotations = JsonNodeAnnotations()
        annotations = Some(newAnnotations)
        return newAnnotations
    }

    /**
     * @brief Gets the JSON node results.
     * @return the JSON node results, creating new ones if none exist
     */
    public func getResults(): JsonNodeResults {
        if (let Some(res) <- results) {
            return res
        }
        let newResults = JsonNodeResults()
        results = Some(newResults)
        return newResults
    }

    public func restoreState(executionContext: ExecutionContext): Unit {
        this.annotations = executionContext.annotations
        this.collectorContext = executionContext.collectorContext
        this.discriminatorContexts = executionContext.discriminatorContexts
        this.results = executionContext.results
        this.refEvaluationDepth = executionContext.refEvaluationDepth
    }

    /**
     * @brief Gets the validation errors.
     * @return the set of validation errors
     */
    public func getValidationErrors(): Set<ValidationMessage> {
        return error
    }

    public func hasErrors(): Bool {
        return !error.isEmpty()
    }

    public func hasNoErrors(): Bool {
        return error.isEmpty()
    }

    /**
     * @brief Determines if the validator should immediately throw a fail fast exception if an error has occurred.
     * @return true if fail fast is enabled, false otherwise
     */
    public func isFailFast(): Bool {
        if (let Some(isFailFast) <- failFast) {
            return isFailFast
        }
        let newFailFast = getExecutionConfig().isFailFast()
        failFast = newFailFast
        return newFailFast
    }

    /**
     * @brief Sets if the validator should immediately throw a fail fast exception if an error has occurred.
     * @param failFast true to enable fail fast, false to disable
     */
    public func setFailFast(failFast: Bool): Unit {
        this.failFast = Some(failFast)
    }

    /**
     * @brief Gets the current discriminator context from the stack.
     * @return the current discriminator context, or None if stack is empty
     */
    public func getCurrentDiscriminatorContext(): ?DiscriminatorContext {
        if (let Some(stack) <- discriminatorContexts) {
            if (stack.size > 0) {
                return stack.peek()
            }
        }
        return None
    }

    /**
     * @brief Enters a new discriminator context by pushing it onto the stack.
     * @param ctx the discriminator context to enter
     * @param _ the JSON node path (unused parameter)
     */
    public func enterDiscriminatorContext(ctx: DiscriminatorContext, _: JsonNodePath): Unit {
        if (discriminatorContexts.isNone()) {
            discriminatorContexts = Some(Stack<DiscriminatorContext>())
        }
        discriminatorContexts?.add(ctx)
    }

    /**
     * @brief Leaves the current discriminator context by popping it from the stack.
     * @param _ the JSON node path (unused parameter)
     */
    public func leaveDiscriminatorContextImmediately(_: JsonNodePath): Unit {
        discriminatorContexts?.remove()
    }

    /**
     * @brief Creates a shallow copy of this execution context.
     *
     * Creates a new ExecutionContext with references to the same objects
     * (executionConfig, collectorContext, discriminatorContexts, annotations,
     * results, and failFast) as this context. This is a shallow copy,
     * so changes to shared objects will be visible in both contexts.
     *
     * @return a new ExecutionContext that is a shallow copy of this one
     */
    public func copy(): ExecutionContext {
        let newContext = ExecutionContext(executionConfig, collectorContext)
        newContext.discriminatorContexts = discriminatorContexts
        newContext.annotations = annotations
        newContext.results = results
        newContext.error = LazyHashSet<ValidationMessage>()
        newContext.failFast = failFast
        newContext.refEvaluationDepth = refEvaluationDepth
        newContext.refEvaluationChain = refEvaluationChain
        return newContext
    }

    public func resetFrom(source: ExecutionContext): Unit {
        this.executionConfig = source.executionConfig
        this.collectorContext = source.collectorContext
        this.discriminatorContexts = source.discriminatorContexts
        this.annotations = source.annotations
        this.results = source.results
        this.failFast = source.failFast
        this.refEvaluationDepth = source.refEvaluationDepth
        this.refEvaluationChain = source.refEvaluationChain
        this.error.clear()
    }
}
