package jsonschemavalidator

/**
 * Basic interface that allows the implementers to collect the information and return it.
 *
 * @param <E> element
 */
public interface Collector {

    /**
     * This method should be called by the intermediate touch points that want to
     * combine the data being collected by this collector.
     */
    func combine(object: CollectorMapValue): Unit

    /**
     * Final method called by the framework that returns the actual collected data.
     */
    func collect(): CollectorMapValue
}
