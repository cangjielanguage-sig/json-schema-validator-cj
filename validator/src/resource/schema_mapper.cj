package jsonschemavalidator.resource

import jsonschemavalidator.AbsoluteIri

/**
 * Interface for mapping a schema URI to another URI.
 * Used for custom schema resolution and URI remapping.
 */
public interface SchemaMapper {
    /**
     * Map a source URI to a target URI. Returns ?AbsoluteIri if mapping exists, or null if not.
     */
    func map(uri: AbsoluteIri): ?AbsoluteIri
} 