package jsonschemavalidator

import std.collection.ArrayStack as Stack

/**
 * Stores the execution context for the validation run.
 */
public class ExecutionContext {
    private var executionConfig: ExecutionConfig
    private var collectorContext: ?CollectorContext = None
    private var discriminatorContexts: ?Stack<DiscriminatorContext> = None
    private var annotations: ?JsonNodeAnnotations = None
    private var results: ?JsonNodeResults = None

    /**
     * This is used during the execution to determine if the validator should fail fast.
     */
    private var failFast: ?Bool = None

    /**
     * Creates an execution context.
     */
    public init() {
        this(ExecutionConfig(), None)
    }

    /**
     * Creates an execution context.
     */
    public init(collectorContext: CollectorContext) {
        this(ExecutionConfig(), Some(collectorContext))
    }

    /**
     * Creates an execution context.
     */
    public init(executionConfig: ExecutionConfig) {
        this(executionConfig, None)
    }

    /**
     * Creates an execution context.
     */
    public init(executionConfig: ExecutionConfig, collectorContext: ?CollectorContext) {
        this.executionConfig = executionConfig
        this.collectorContext = collectorContext
    }

    /**
     * Gets the collector context.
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
     * Sets the collector context.
     */
    public func setCollectorContext(collectorContext: CollectorContext): Unit {
        this.collectorContext = Some(collectorContext)
    }

    /**
     * Gets the execution configuration.
     *
     * @return the execution configuration
     */
    public func getExecutionConfig(): ExecutionConfig {
        return executionConfig
    }

    /**
     * Sets the execution configuration.
     */
    public func setExecutionConfig(executionConfig: ExecutionConfig): Unit {
        this.executionConfig = executionConfig
    }

    public func getAnnotations(): JsonNodeAnnotations {
        if (let Some(annot) <- annotations) {
            return annot
        }
        let newAnnotations = JsonNodeAnnotations()
        annotations = Some(newAnnotations)
        return newAnnotations
    }

    public func getResults(): JsonNodeResults {
        if (let Some(res) <- results) {
            return res
        }
        let newResults = JsonNodeResults()
        results = Some(newResults)
        return newResults
    }

    /**
     * Determines if the validator should immediately throw a fail fast exception if
     * an error has occurred.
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
     * Sets if the validator should immediately throw a fail fast exception if an error has occurred.
     */
    public func setFailFast(failFast: Bool): Unit {
        this.failFast = Some(failFast)
    }

    public func getCurrentDiscriminatorContext(): ?DiscriminatorContext {
        if (let Some(stack) <- discriminatorContexts) {
            if (stack.size > 0) {
                return stack.peek()
            }
        }
        return None
    }

    public func enterDiscriminatorContext(ctx: DiscriminatorContext, _: JsonNodePath): Unit {
        if (let Some(stack) <- discriminatorContexts) {
            discriminatorContexts = Stack<DiscriminatorContext>()
        }
        discriminatorContexts?.add(ctx)
    }

    public func leaveDiscriminatorContextImmediately(_: JsonNodePath): Unit {
        discriminatorContexts?.remove()
    }
}
