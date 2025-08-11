package jsonschemavalidator

/**
 * @brief Enumeration of input data formats.
 * 
 * This enum represents the different formats of input data that can be
 * validated by the JSON Schema validator.
 * 
 * @see JsonSchema
 * @see JsonSchemaFactory
 */
public enum InputFormat {
    /**
     * JSON data format.
     */
    | JSON

    /**
     * YAML data format. Not supported yet in Cangjie (as of Cangjie SDK 1.0.0).
     */
    | YAML
}
