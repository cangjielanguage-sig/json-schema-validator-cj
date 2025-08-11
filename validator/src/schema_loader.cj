package jsonschemavalidator

import std.collection.Map
import std.collection.HashMap
import std.io.InputStream

/**
 * @brief Type alias for a function that returns an InputStream.
 * 
 * InputStreamSource represents a factory function that can provide an InputStream
 * when called. This is used for deferred loading of schema content.
 */
public type InputStreamSource = () -> InputStream

/**
 * @brief Interface for loading JSON Schemas from various sources (classpath, file, URL, etc.).
 * 
 * Implementations may support mapping retrieval URIs and custom loader hooks.
 * This interface allows for flexible schema loading strategies including
 * file-based, network-based, and in-memory loading.
 * 
 * @see SchemaLoaders
 * @see JsonSchemaFactory
 */
public interface SchemaLoader {

    /**
     * @brief Load a schema by URI, returning the schema content as a function that returns a stream of bytes if found.
     * @param uri the absolute IRI of the schema to load
     * @return an InputStreamSource function if the schema is found, None if not found
     */
    public func loadSchema(iri: AbsoluteIri): ?InputStreamSource
}
