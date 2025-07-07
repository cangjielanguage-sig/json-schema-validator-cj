package jsonschemavalidator.resource

import std.collection.HashMap
import std.collection.Map
import jsonschemavalidator.AbsoluteIri

/**
 * MapSchemaMapper implements SchemaMapper using an internal map for URI remapping.
 * Supports both static maps and dynamic functions for URI mapping.
 */
public class MapSchemaMapper <: SchemaMapper {
    private let mappingFunction: (String) -> ?String

    /**
     * Constructor with a static map of source to target URIs.
     */
    public init(mappings: Map<String, String>) {
        this.mappingFunction = {iri => mappings.get(iri)}
    }

    /**
     * Constructor with a function that maps URIs.
     */
    public init(mappingFunction: (String) -> ?String) {
        this.mappingFunction = mappingFunction
    }

    /**
     * Constructor with a predicate and mapping function.
     * Only applies the mapping if the predicate returns true.
     */
    public init(test: (String) -> Bool, mappingFunction: (String) -> ?String) {
        this.mappingFunction = {
            uri => if (test(uri)) {
                mappingFunction(uri)
            } else {
                Option<String>.None
            }
        }
    }

    /**
     * Map a source URI to a target URI, or None if not found.
     */
    public override func map(uri: AbsoluteIri): ?AbsoluteIri {
        let uriString = uri.toString()
        if (let Some(mappedUri) <- this.mappingFunction(uriString)) {
            return AbsoluteIri.of(mappedUri)
        }
        return None
    }
}
