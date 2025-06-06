package jsonschemavalidator.schema


/**
    TODO: implement ValidationMessage and related functions
*/
public class JsonSchemaException <: Exception {
    
    public JsonSchemaException(message: String) {
        super(message)
    }
}