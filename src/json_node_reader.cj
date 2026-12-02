package jsonschemavalidator

import std.io.InputStream
import stdxlocal.encoding.json.JsonValue

/**
 * Interface for reading JSON content and deserializing it as a tree structure.
 * Provides methods to parse content from strings and input streams.
 */
public interface JsonNodeReader {

    /**
     * Deserialize content as a tree.
     *
     * @param content     the content as a string
     * @param inputFormat the input format (JSON or YAML)
     * @return the JsonValue node
     * @throws IOException if an I/O error occurs during parsing
     */
    func readTree(content: String, inputFormat: InputFormat): JsonValue

    /**
     * Deserialize content as a tree.
     *
     * @param content     input stream containing the content
     * @param inputFormat input format (JSON or YAML)
     * @return the JsonValue node
     * @throws IOException if an I/O error occurs during parsing
     */
    func readTree(content: InputStream, inputFormat: InputFormat): JsonValue
}
