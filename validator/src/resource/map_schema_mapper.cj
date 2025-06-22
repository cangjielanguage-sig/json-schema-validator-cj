package jsonschemavalidator.resource

import std.collection.HashMap
import jsonschemavalidator.AbsoluteIri

/**
 * MapSchemaMapper implements SchemaMapper using an internal map for URI remapping.
 * Uses String as the key if AbsoluteIri is not hashable.
 */
public class MapSchemaMapper <: SchemaMapper {
    private let mappings: HashMap<String, AbsoluteIri>

    public init() {
        this.mappings = HashMap<String, AbsoluteIri>()
    }

    /**
     * Add a mapping from source to target AbsoluteIri.
     */
    public func addMapping(source: AbsoluteIri, target: AbsoluteIri): Unit {
        this.mappings.add(source.toString(), target)
    }

    /**
     * Map a source URI to a target URI, or None if not found.
     */
    public override func map(uri: AbsoluteIri): ?AbsoluteIri {
        return this.mappings.get(uri.toString())
    }
} 