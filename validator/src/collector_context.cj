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
    private var collectorMap: HashMap<String, CollectorMapValue>

    /**
     * Map for holding the name and {@link Collector} class collect method output.
     */
    private var collectorLoadMap: HashMap<String, CollectorMapValue>

    /**
     * Default constructor will use an unsynchronized HashMap to store data. This is
     * suitable if the collector context is not shared with multiple threads.
     */
    public init() {
        collectorMap = HashMap<String, CollectorMapValue>()
        collectorLoadMap = HashMap<String, CollectorMapValue>()
    }

    /**
     * Constructor that creates the context using the specified instances to store
     * data.
     */
    public init(collectorMap: HashMap<String, CollectorMapValue>, collectorLoadMap: HashMap<String, CollectorMapValue>) {
        this.collectorMap = collectorMap
        this.collectorLoadMap = collectorLoadMap
    }

    /**
     * Adds a collector with give name. Preserving this method for backward
     * compatibility.
     */
    public func add(name: String, collector: AbstractCollector): Unit {
        collectorMap[name] = CollectorValue(collector)
    }

    /**
     * Adds a collector or a simple object with give name.
     */
    public func add(name: String, object: CollectorMapValue): Unit {
        collectorMap[name] = object
    }

    /**
     * Gets the data associated with a given name. Please note if you are collecting
     * {@link Collector} instances you should wait till the validation is complete
     * to gather all data.
     */
    public func get(name: String): ?CollectorMapValue {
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
    public func getCollectorMap(): HashMap<String, CollectorMapValue> {
        return collectorMap
    }

    /**
     * Returns all the collected data. Please look into {@link #get(String)} method for more details.
     */
    public func getAll(): HashMap<String, CollectorMapValue> {
        let mergedMap = HashMap<String, CollectorMapValue>()
        for ((key, value) in collectorMap) {
            mergedMap[key] = value
        }
        for ((key, value) in collectorLoadMap) {
            mergedMap[key] = value
        }
        return mergedMap
    }

    /**
     * Loads data from all collectors.
     */
    public func loadCollectors(): Unit {
        for ((key, value) in collectorMap) {
            match (value) {
                case CollectorMapValue.CollectorValue(c) => collectorLoadMap[key] = c.collect()
                case CollectorMapValue.ArrayListValue(list) => collectorLoadMap[key] = CollectorMapValue
                    .ArrayListValue(list)
                case CollectorMapValue.AtomicInt32Value(count) => collectorLoadMap[key] = CollectorMapValue
                    .AtomicInt32Value(count)
                case CollectorMapValue.StringValue(str) => collectorLoadMap[key] = CollectorMapValue.StringValue(str)
                case CollectorMapValue.ArrayListValueOfWalkEvent(list) => collectorLoadMap[key] = CollectorMapValue
                    .ArrayListValueOfWalkEvent(list)
                case _ => ()
            }
        }
    }
}
