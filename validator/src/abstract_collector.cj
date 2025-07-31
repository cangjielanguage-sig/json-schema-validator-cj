package jsonschemavalidator

/**
 * Base collector.
 */
public abstract class AbstractCollector <: Collector {
    public open func combine(_: CollectorMapValue): Unit {
    }
}
