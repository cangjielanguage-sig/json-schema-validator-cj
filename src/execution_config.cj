package jsonschemavalidator

/**
 * Configuration per execution.
 */
public class ExecutionConfig {

    /**
     * Determines if annotation collection is enabled.
     */
    private var annotationCollectionEnabled: Bool = false

    /**
     * If annotation collection is enabled, determine which annotations to collect.
     */
    private var annotationCollectionFilter: (String) -> Bool = {_ => false}

    /**
     * Since Draft 2019-09 format assertions are not enabled by default.
     */
    private var formatAssertionsEnabled: ?Bool = None

    /**
     * Determine if the validation execution can fail fast.
     */
    private var failFast: Bool = false

    /**
     * Determine if debugging features such that logging are switched on.
     */
    private var debugEnabled: Bool = false

    /**
     * Gets the format assertion enabled flag.
     */
    public func getFormatAssertionsEnabled(): ?Bool {
        return formatAssertionsEnabled
    }

    /**
     * Sets the format assertion enabled flag.
     */
    public func setFormatAssertionsEnabled(formatAssertionsEnabled: ?Bool): Unit {
        this.formatAssertionsEnabled = formatAssertionsEnabled
    }

    /**
     * Return if fast fail is enabled.
     */
    public func isFailFast(): Bool {
        return failFast
    }

    /**
     * Sets whether fast fail is enabled.
     */
    public func setFailFast(failFast: Bool): Unit {
        this.failFast = failFast
    }

    /**
     * Return if annotation collection is enabled.
     */
    public func isAnnotationCollectionEnabled(): Bool {
        return annotationCollectionEnabled
    }

    /**
     * Sets whether the annotation collection is enabled.
     */
    public func setAnnotationCollectionEnabled(annotationCollectionEnabled: Bool): Unit {
        this.annotationCollectionEnabled = annotationCollectionEnabled
    }

    /**
     * Gets the predicate to determine if annotation collection is allowed for a
     * particular keyword. This only has an effect if annotation collection is
     * enabled.
     */
    public func getAnnotationCollectionFilter(): (String) -> Bool { // TODO: Return Predicate when ported
        return annotationCollectionFilter
    }

    /**
     * Predicate to determine if annotation collection is allowed for a particular
     * keyword. This only has an effect if annotation collection is enabled.
     *
     * @throws IllegalStateException if annotationCollectionFilter is null
     */
    public func setAnnotationCollectionFilter(annotationCollectionFilter: ?(String) -> Bool): Unit {
        match (annotationCollectionFilter) {
            case Option<(String) -> Bool>.Some(filter) => this.annotationCollectionFilter = filter
            case _ => throw IllegalStateException("annotationCollectionFilter must not be null")
        }
    }

    /**
     * Gets if debugging features such as logging is switched on.
     */
    public func isDebugEnabled(): Bool {
        return debugEnabled
    }

    /**
     * Sets if debugging features such as logging is switched on.
     */
    public func setDebugEnabled(debugEnabled: Bool): Unit {
        this.debugEnabled = debugEnabled
    }
}
