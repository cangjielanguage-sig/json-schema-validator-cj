package jsonschemavalidator

import std.collection.HashMap

/**
 * Context for holding the output returned by the {@link Collector}
 * implementations.
 */
public class CollectorContext {

    /**
     * Map for holding the name and {@link Collector} or a simple Object.
     */
    private var collectorMap: HashMap<String, Any>

    /**
     * Map for holding the name and {@link Collector} class collect method output.
     */
    private var collectorLoadMap: HashMap<String, Any>

    /**
     * Default constructor will use an unsynchronized HashMap to store data. This is
     * suitable if the collector context is not shared with multiple threads.
     */
    public init() {
        collectorMap = HashMap<String, Any>()
        collectorLoadMap = HashMap<String, Any>()
    }

    /**
     * Constructor that creates the context using the specified instances to store
     * data.
     */
    public init(collectorMap: HashMap<String, Any>, collectorLoadMap: HashMap<String, Any>) {
        this.collectorMap = collectorMap
        this.collectorLoadMap = collectorLoadMap
    }

    /**
     * Adds a collector with give name. Preserving this method for backward
     * compatibility.
     */
    public func add(name: String, collector: Collector<Any>): Unit {
        collectorMap[name] = collector
    }

    /**
     * Adds a collector or a simple object with give name.
     */
    public func add(name: String, object: Any): Unit {
        collectorMap[name] = object
    }

    /**
     * Gets the data associated with a given name. Please note if you are collecting
     * {@link Collector} instances you should wait till the validation is complete
     * to gather all data.
     */
    public func get(name: String): ?Any {
        // Check if collector was loaded first
        if (collectorLoadMap.contains(name)) {
            return collectorLoadMap.get(name)
        }
        // Otherwise return original object
        return collectorMap.get(name)
    }

    /**
     * Gets the collector map.
     */
    public func getCollectorMap(): HashMap<String, Any> {
        return collectorMap
    }

    /**
     * Returns all the collected data. Please look into {@link #get(String)} method for more details.
     */
    public func getAll(): HashMap<String, Any> {
        let mergedMap = HashMap<String, Any>()
        for ((key, value) in collectorMap) {
            mergedMap[key] = value
        }
        for ((key, value) in collectorLoadMap) {
            mergedMap[key] = value
        }
        return mergedMap
    }

    /**
     * Combines data with Collector identified by the given name.
     */
    public func combineWithCollector(name: String, _data: Any): Unit {
        if (let Some(obj) <- collectorMap.get(name) && let Some(collector) <- (obj as Collector<Any>)) {
            collector.combine(_data)
        }
    }

    /**
     * Loads data from all collectors.
     */
    public func loadCollectors(): Unit {
        for ((key, value) in collectorMap) {
            if (let Some(c) <- (value as Collector<Any>)) {
                collectorLoadMap[key] = c.collect()
            }
        }
    }
}
