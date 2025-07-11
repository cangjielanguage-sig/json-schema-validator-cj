package jsonschemavalidator

public class DefaultErrorMessageType <: ErrorMessageType {
    private let errorCode: String
    private let errorCodeValue: String

    private init(errorCode: String, errorCodeValue: String) {
        this.errorCode = errorCode
        this.errorCodeValue = errorCodeValue
    }

    /**
     * Creates a DefaultErrorMessageType with the specified error code.
     * <p>
     * This is the default implementation of ErrorMessageType that can be used
     * when a simple error message type is needed.
     *
     * @param errorCode the error code for this message type
     * @return a DefaultErrorMessageType instance
     */
    public static func of(errorCode: String): DefaultErrorMessageType {
        return DefaultErrorMessageType(errorCode, errorCode)
    }

    /**
     * Creates a DefaultErrorMessageType with the specified error code and error code value.
     * <p>
     * This allows for different error code and error code value when needed.
     *
     * @param errorCode the error code for this message type
     * @param errorCodeValue the error code value for this message type
     * @return a DefaultErrorMessageType instance
     */
    public static func of(errorCode: String, errorCodeValue: String): DefaultErrorMessageType {
        return DefaultErrorMessageType(errorCode, errorCodeValue)
    }

    /**
     * Returns the unique error code associated with this error type.
     *
     * @return the error code
     */
    public override func getErrorCode(): String {
        return this.errorCode
    }

    /**
     * Returns the error code value for this error type.
     *
     * @return the error code value
     */
    public override func getErrorCodeValue(): String {
        return this.errorCodeValue
    }
}
