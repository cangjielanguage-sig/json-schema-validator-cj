package jsonschemavalidator

/**
 * Base collector.
 */
public abstract class AbstractCollector<E> <: Collector<E> {
    public func combine(_: E): Unit {
    }
}
