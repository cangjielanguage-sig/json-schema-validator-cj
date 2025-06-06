package jsonschemavalidator.schema

public interface ErrorMessageType {
    /**
     * Your error code. Please ensure global uniqueness. Builtin error codes are sequential numbers.
     * <p>
     * Customer error codes could have a prefix to denote the namespace of your custom keywords and errors.
     *
     * @return error code
     */
    func getErrorCode(): String

    /**
     * Get the text representation of the error code.
     *
     * @return The error code value.
     */
    func getErrorCodeValue(): String {
        return getErrorCode();
    }
}