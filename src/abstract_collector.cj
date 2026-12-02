package jsonschemavalidator

/**
 * Base collector.
 */
public interface AbstractCollector <: Collector {
    func combine(_: CollectorMapValue): Unit
}
