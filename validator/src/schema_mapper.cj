package jsonschemavalidator

/**
 * @brief Interface for mapping a schema URI to another URI.
 * 
 * Used for custom schema resolution and URI remapping. Implementations
 * can provide various mapping strategies such as prefix-based mapping,
 * map-based mapping, or conditional mapping functions.
 * 
 * @see SchemaMappers
 * @see AbsoluteIri
 */
public interface SchemaMapper {
    /**
     * @brief Map a source URI to a target URI.
     * @param uri the source AbsoluteIri to map
     * @return the mapped AbsoluteIri if mapping exists, None if no mapping is available
     */
    public func map(uri: AbsoluteIri): ?AbsoluteIri
} 