package jsonschemavalidator.schema

public class CustomErrorMessageType <: ErrorMessageType {
    private let errorCode: String

    private init(errorCode: String) {
        this.errorCode = errorCode
    }

    /**
     * Your error code. Please ensure global uniqueness. Builtin error codes are sequential numbers.
     * <p>
     * Customer error codes could have a prefix to denote the namespace of your custom keywords and errors.
     *
     * @return error code
     */
    public static func of(errorCode: String): CustomErrorMessageType {
        return CustomErrorMessageType(errorCode)
    }

    /**
     * Get the text representation of the error code.
     *
     * @return The error code value.
     */
    public override func getErrorCode(): String {
        return this.errorCode
    }
}
