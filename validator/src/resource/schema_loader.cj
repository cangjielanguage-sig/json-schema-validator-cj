package jsonschemavalidator.resource

import std.collection.Map
import std.collection.HashMap
import std.io.InputStream
import jsonschemavalidator.AbsoluteIri

type InputStreamSource = () -> InputStream

/**
 * Interface for loading JSON Schemas from various sources (classpath, file, URL, etc.).
 * Implementations may support mapping retrieval URIs and custom loader hooks.
 */
public interface SchemaLoader {

    /**
     * Load a schema by URI, returning the schema content as a function that returns a stream of bytes if found.
     */
    func loadSchema(uri: AbsoluteIri): ?InputStreamSource
}
