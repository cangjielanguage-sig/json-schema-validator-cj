# SchemaLocation

`SchemaLocation` represents the location/URI of a schema.

The schema location is the canonical IRI of the schema object plus a JSON Pointer fragment indicating the subschema that produced a result. In contrast with the evaluation path, the schema location MUST NOT include by-reference applicators such as `$ref` or `$dynamicRef`.

SchemaLocation implements the `Hashable`, `Equatable`, and `ToString` interfaces, making it suitable for use in collections and comparisons.

## Constructor

```cangjie
public init(absoluteIri: AbsoluteIri, jsonPointer: JsonNodePath)
```

Creates a new SchemaLocation with the given absolute IRI and JSON pointer.

**Parameters:**
- `absoluteIri: AbsoluteIri` - the absolute IRI for the schema location
- `jsonPointer: JsonNodePath` - the JSON pointer fragment

## Constants

### `DOCUMENT`

```cangjie
public static let DOCUMENT: SchemaLocation
```

Document schema location constant representing the root document location.

## Information Methods

### `getAbsoluteIri(): AbsoluteIri`

Returns the canonical IRI (without fragment).

**Returns:**
- `AbsoluteIri` - the absolute IRI of this schema location

### `getJsonPointer(): JsonNodePath`

Returns the JSON Pointer fragment.

**Returns:**
- `JsonNodePath` - the JSON pointer fragment of this schema location

### `getFragment(): String`

Returns the fragment as a string (without leading '#').

**Returns:**
- `String` - the fragment string representation

### `toString(): String`

Returns the full schema location as an IRI with fragment.

**Returns:**
- `String` - the complete schema location as a string

## Navigation Methods

### `append(segment: String): SchemaLocation`

Returns a new SchemaLocation with the given segment appended to the pointer.

**Parameters:**
- `segment: String` - the string segment to append to the JSON pointer

**Returns:**
- `SchemaLocation` - a new SchemaLocation with the appended segment

### `append(index: Int64): SchemaLocation`

Returns a new SchemaLocation with the given index appended to the pointer.

**Parameters:**
- `index: Int64` - the array index to append to the JSON pointer

**Returns:**
- `SchemaLocation` - a new SchemaLocation with the appended index

### `parent(): SchemaLocation`

Returns the parent SchemaLocation (removes last segment from pointer).

**Returns:**
- `SchemaLocation` - a new SchemaLocation representing the parent location

## Resolution Methods

### `resolve(absoluteIriReferenceOrFragment: String): SchemaLocation`

Resolves a reference string (IRI and/or fragment) against this SchemaLocation.

If the reference contains a '#', splits into IRI and fragment. If the IRI is relative, resolves it against the current absolute IRI. If the fragment is missing, uses the current fragment.

**Parameters:**
- `absoluteIriReferenceOrFragment: String` - the reference string

**Returns:**
- `SchemaLocation` - the resolved SchemaLocation

### `resolveStatic(schemaLocation: SchemaLocation, absoluteIriReferenceOrFragment: String): String` (static)

Resolves against a absolute IRI reference or fragment.

**Parameters:**
- `schemaLocation: SchemaLocation` - the location to resolve against
- `absoluteIriReferenceOrFragment: String` - to resolve

**Returns:**
- `String` - the resolved schema location as a string

## Factory Methods

### `of(iri: String, pointer: String): SchemaLocation` (static)

Returns a new SchemaLocation from an IRI string and a JSON Pointer string.

**Parameters:**
- `iri: String` - the IRI string for the schema location
- `pointer: String` - the JSON pointer string

**Returns:**
- `SchemaLocation` - a new SchemaLocation instance

### `of(iriWithFragment: String): SchemaLocation` (static)

Returns a new SchemaLocation from a single string containing both IRI and fragment.

**Parameters:**
- `iriWithFragment: String` - the complete IRI string with fragment (e.g., 'http://example.com/schema#/foo/bar')

**Returns:**
- `SchemaLocation` - a new SchemaLocation instance parsed from the input string

## Comparison & Hashing

### `operator ==(other: SchemaLocation): Bool`

Compares this SchemaLocation with another for equality.

**Parameters:**
- `other: SchemaLocation` - the other SchemaLocation to compare with

**Returns:**
- `Bool` - true if both absolute IRI and JSON pointer are equal, false otherwise

### `hashCode(): Int64`

Computes the hash code for this SchemaLocation.

**Returns:**
- `Int64` - the hash code based on absolute IRI and JSON pointer

## Implementation Details

### Schema Location Features

SchemaLocation instances are immutable and provide navigation, resolution, and comparison capabilities. The class supports JSON Pointer fragments and URI reference fragments, with all operations returning new instances to maintain immutability.

## See Also

- [`JsonSchema`](JsonSchema.md) - for schema validation
- [`JsonSchemaFactory`](JsonSchemaFactory.md) - for creating schemas
- `AbsoluteIri` - for IRI handling
- `JsonNodePath` - for JSON path representation
