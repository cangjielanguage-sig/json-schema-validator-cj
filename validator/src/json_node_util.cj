package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import jsonschemavalidator.utils.StringChecker

/**
 * Utility class for JSON node operations.
 * Provides utility methods for working with JsonValue objects.
 */
public class JsonNodeUtil {
    
    /**
     * Checks if a JsonValue represents a number (integer or float).
     * 
     * @param node the JsonValue to check
     * @param config the schema validators configuration
     * @return true if the node is a number, false otherwise
     */
    public static func isNumber(node: JsonValue, config: SchemaValidatorsConfig): Bool {
        if (node.isJsNumber()) {
            return true
        }
        if (config.isTypeLoose()) {
            return StringChecker.isNumeric(node.tryAsString())
        }
        return false
    }
} 