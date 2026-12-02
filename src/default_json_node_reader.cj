package jsonschemavalidator

import std.io.InputStream
import std.io.StringReader
import stdx.log.Logger
import stdx.log.getGlobalLogger
import stdxlocal.encoding.json.JsonValue

/**
 * Default implementation of JsonNodeReader that supports JSON and YAML parsing.
 * Currently supports JSON parsing with placeholder for YAML support.
 */
public class DefaultJsonNodeReader <: JsonNodeReader {
    private static let LOGGER: Logger = getGlobalLogger()
    public static let INSTANCE: DefaultJsonNodeReader = DefaultJsonNodeReader()
    private let bufferSize: Int

    public init() {
        this.bufferSize = 8192
    }

    public init(bufferSize: Int) {
        this.bufferSize = bufferSize
    }

    /**
     * Deserialize content as a tree from a string.
     *
     * @param content     the content as a string
     * @param inputFormat the input format (JSON or YAML)
     * @return the JsonValue node
     * @throws IllegalArgumentException if parsing fails or unsupported input format
     */
    public override func readTree(content: String, inputFormat: InputFormat): JsonValue {
        // LOGGER.debug("DefaultJsonNodeReader#readTree: ${content}")
        match (inputFormat) {
            case InputFormat.JSON => return parseJsonString(content)
            case InputFormat.YAML => throw IllegalArgumentException("YAML parsing is not yet implemented")
        }
    }

    /**
     * Deserialize content as a tree from an input stream.
     *
     * @param content     input stream containing the content
     * @param inputFormat input format (JSON or YAML)
     * @return the JsonValue node
     * @throws IllegalArgumentException if parsing fails or I/O error occurs
     */
    public override func readTree(content: InputStream, inputFormat: InputFormat): JsonValue {
        let contentString = readInputStreamToString(content)
        // LOGGER.debug("DefaultJsonNodeReader#readTree: ${contentString}")
        return readTree(contentString, inputFormat)
    }

    /**
     * Parse JSON string into JsonValue.
     *
     * @param jsonString the JSON string to parse
     * @return the parsed JsonValue
     * @throws IllegalArgumentException if JSON parsing fails
     */
    private func parseJsonString(jsonString: String): JsonValue {
        return JsonValue.fromStr(jsonString)
    }

    /**
     * Read content from input stream and convert to string.
     *
     * @param inputStream the input stream to read from
     * @return the content as a string
     * @throws IllegalArgumentException if I/O error occurs
     */
    private func readInputStreamToString(inputStream: InputStream): String {
        return StringReader(inputStream).readToEnd()
    }
}
