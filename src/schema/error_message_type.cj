package jsonschemavalidator.schema

public interface ErrorMessageType {
    /**
     * Returns the unique error code associated with this error type.
     * <p>
     * Built-in error codes are represented as sequential numeric values. Custom error codes should be globally unique and
     * may include a prefix to indicate the namespace of user-defined keywords or error types.
     *
     * @return a globally unique error code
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
