# SchemaMapper

`SchemaMapper` is an interface for mapping a schema URI to another URI.

Used for custom schema resolution and URI remapping. Implementations can provide various mapping strategies such as prefix-based mapping, map-based mapping, or conditional mapping functions.

## Interface Methods

### `map(uri: AbsoluteIri): ?AbsoluteIri`

Map a source URI to a target URI.

**Parameters:**
- `uri: AbsoluteIri` - the source AbsoluteIri to map

**Returns:**
- `?AbsoluteIri` - the mapped AbsoluteIri if mapping exists, None if no mapping is available

**Description:**
This method attempts to map the provided source URI to a target URI based on the implementation's mapping strategy. If a mapping exists for the given URI, it returns the mapped AbsoluteIri. If no mapping is found or applicable, it returns None.

## Implementation Strategies

### Common Implementation Types

Different SchemaMapper implementations can support various mapping strategies:

- **Prefix-based Mapping**: Replace URI prefixes with alternative prefixes
- **Map-based Mapping**: Use static mappings from source to target URIs
- **Function-based Mapping**: Apply dynamic mapping functions
- **Conditional Mapping**: Apply mappings based on predicates or conditions
- **Composite Mapping**: Combine multiple mapping strategies

### Mapping Scenarios

SchemaMapper implementations are typically used for:
- **URI Redirection**: Redirecting remote schema URIs to local resources
- **Version Management**: Mapping between different schema versions
- **Environment-specific Resolution**: Different URI resolution for different environments
- **Protocol Translation**: Converting between different URI schemes
- **Namespace Handling**: Custom handling of schema namespaces

### Return Value Semantics

The optional return type `?AbsoluteIri` provides clear semantics:
- **Some(mappedUri)**: A mapping was found and successfully applied
- **None**: No mapping exists for the given URI, or the mapper doesn't handle this URI

## Integration

### Usage with SchemaMappers

SchemaMapper instances are typically managed by SchemaMappers collections:
- Multiple mappers can be chained for fallback resolution
- Order of mappers determines resolution priority
- Failed mappings (None results) allow fallback to next mapper

### Schema Resolution Process

During schema resolution, mappers are typically consulted in sequence:
1. **Primary Resolution**: First mapper attempts mapping
2. **Fallback Resolution**: Subsequent mappers handle unmapped URIs
3. **Default Resolution**: Original URI used if no mapping succeeds

## Implementation Details

SchemaMapper implementations provide URI mapping functionality through the `map()` method. Common implementation strategies include prefix-based mapping, map-based mapping, and function-based mapping for various URI redirection and resolution scenarios.

## See Also

- [`SchemaMappers`](SchemaMappers.md) - for managing collections of SchemaMapper instances
- [`SchemaMappersBuilder`](SchemaMappersBuilder.md) - for builder pattern construction
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for using SchemaMapper with schema factories
- [`AbsoluteIri`](SchemaLocation.md) - for URI handling
- `PrefixSchemaMapper` - for prefix-based mapping implementation
- `MapSchemaMapper` - for map-based mapping implementation
