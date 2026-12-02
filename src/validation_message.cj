package jsonschemavalidator

import stdxlocal.encoding.json.ToJson
import std.unicode.UnicodeStringExtension
import std.collection.ArrayList
import std.collection.concat
import std.collection.collectArray
import std.collection.map
import stdxlocal.encoding.json.JsonValue
import stdx.serialization.serialization.Field
import stdx.serialization.serialization.field
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Serializable

/**
 * @brief Represents validation error messages returned by the validator.
 *
 * This class contains detailed information about validation failures including
 * error codes, locations, and custom messages. It implements serialization
 * for output formatting and provides access to validation context information.
 *
 * @see JsonSchema
 * @see ValidationContext
 */
public class ValidationMessage <: ToString & Hashable & Equatable<ValidationMessage> & Serializable<ValidationMessage> {
    private let messageType: ?String

    private let code: ?String

    private let evaluationPath: ?JsonNodePath

    private let schemaLocation: ?SchemaLocation

    private let instanceLocation: ?JsonNodePath

    private let property: ?String

    private let arguments: ?Array<ToString>

    private let messageKey: ?String

    private let messageSupplier: ?() -> String

    private let instanceNode: ?JsonValue

    private let schemaNode: ?JsonValue

    private var cachedHashCode: ?Int64 = Option.None

    /**
     * @brief Creates a new ValidationMessage with all validation error details.
     *
     * @param messageType the validation error type (e.g., "required", "type", etc.)
     * @param code the specific error code for categorization
     * @param evaluationPath the evaluation path in the schema where the error occurred
     * @param schemaLocation the location of the schema that caused the error
     * @param instanceLocation the location in the instance data where the error occurred
     * @param property the property name associated with the error (if applicable)
     * @param arguments additional arguments for message formatting
     * @param messageKey the message key for internationalization
     * @param messageSupplier function to generate the error message text
     * @param instanceNode the JSON node from the instance that failed validation
     * @param schemaNode the JSON schema node that defined the constraint
     */
    public init(
        messageType: ?String,
        code: ?String,
        evaluationPath: ?JsonNodePath,
        schemaLocation: ?SchemaLocation,
        instanceLocation: ?JsonNodePath,
        property: ?String,
        arguments: ?Array<ToString>,
        messageKey: ?String,
        messageSupplier: ?() -> String,
        instanceNode: ?JsonValue,
        schemaNode: ?JsonValue
    ) {
        this.messageType = messageType
        this.code = code
        this.evaluationPath = evaluationPath
        this.schemaLocation = schemaLocation
        this.instanceLocation = instanceLocation
        this.property = property
        this.arguments = arguments
        this.messageKey = messageKey
        this.messageSupplier = messageSupplier
        this.instanceNode = instanceNode
        this.schemaNode = schemaNode
    }

    /**
     * @brief Gets the validation message type.
     *
     * @return the validation message type (e.g., "required", "type", etc.)
     */
    public func getType(): ?String {
        this.messageType
    }

    /**
     * @brief Gets the specific error code for categorization.
     *
     * @return the error code
     */
    public func getCode(): ?String {
        this.code
    }

    /**
     * @brief Gets the evaluation path in the schema where the error occurred.
     *
     * @return the evaluation path
     */
    public func getEvaluationPath(): ?JsonNodePath {
        this.evaluationPath
    }

    /**
     * @brief Gets the location of the schema that caused the error.
     *
     * @return the schema location
     */
    public func getSchemaLocation(): ?SchemaLocation {
        this.schemaLocation
    }

    /**
     * @brief Gets the location in the instance data where the error occurred.
     *
     * @return the instance location
     */
    public func getInstanceLocation(): ?JsonNodePath {
        this.instanceLocation
    }

    /**
     * @brief Gets the property name associated with the error.
     *
     * @return the property name if applicable
     */
    public func getProperty(): ?String {
        this.property
    }

    /**
     * @brief Gets additional arguments for message formatting.
     *
     * @return the arguments array
     */
    public func getArguments(): ?Array<ToString> {
        this.arguments
    }

    /**
     * @brief Gets the message key for internationalization.
     *
     * @return the message key
     */
    public func getMessageKey(): ?String {
        this.messageKey
    }

    /**
     * @brief Gets the formatted validation error message.
     *
     * @return the error message text, or empty string if no message supplier is set
     */
    public func getMessage(): String {
        this.messageSupplier?() ?? String.empty
    }

    /**
     * @brief Gets the JSON node from the instance that failed validation.
     *
     * @return the instance node
     */
    public func getInstanceNode(): ?JsonValue {
        this.instanceNode
    }

    /**
     * @brief Gets the JSON schema node that defined the constraint.
     *
     * @return the schema node
     */
    public func getSchemaNode(): ?JsonValue {
        this.schemaNode
    }

    /**
     * @brief Gets the error portion of the message, removing any location prefix.
     *
     * This method extracts the actual error text from the full message,
     * removing the location prefix (text before the first colon).
     *
     * @return the error text without location information
     */
    public func getError(): String {
        var message = this.getMessage()
        var index = message.indexOf(":")
        if (let Some(index) <- index) {
            var idx = index
            let size = message.size
            while (idx + 1 < size) {
                if (message[idx + 1] == b' ') {
                    idx += 1
                } else {
                    break
                }
            }
            return message[idx + 1..]
        }
        return message
    }

    /**
     * @brief Returns the string representation of this validation message.
     *
     * @return the formatted error message
     */
    public func toString(): String {
        this.getMessage()
    }

    /**
     * @brief Computes the hash code for this validation message.
     *
     * The hash code is computed based on type, code, evaluation path,
     * instance location, arguments, and message key.
     *
     * @return the hash code
     */
    public func hashCode(): Int64 {
        if (let Some(h) <- cachedHashCode) {
            return h
        }
        var hasher = DefaultHasher(res: messageType.hashCode())
        hasher.write(code.hashCode())
        hasher.write(evaluationPath?.hashCode() ?? 0)
        hasher.write(instanceLocation?.hashCode() ?? 0)
        hasher.write(arguments?.hashCode() ?? 0)
        hasher.write(messageKey?.hashCode() ?? 0)
        let h = hasher.finish()
        cachedHashCode = h
        return h
    }

    /**
     * @brief Compares this validation message with another for equality.
     *
     * Two validation messages are considered equal if they have the same
     * type, code, evaluation path, instance location, arguments, and message key.
     *
     * @param other the other validation message to compare with
     * @return true if the messages are equal, false otherwise
     */
    public operator func ==(other: ValidationMessage): Bool {
        if (this.hashCode() == other.hashCode()) {
            return true
        }
        if (messageType != other.messageType) {
            return false
        }
        if (code != other.code) {
            return false
        }
        if (evaluationPath != other.evaluationPath) {
            return false
        }
        if (instanceLocation != other.instanceLocation) {
            return false
        }
        if (let Some(thisArguments) <- arguments && let Some(otherArguments) <- other.arguments) {
            if (thisArguments.hashCode() != otherArguments.hashCode()) {
                return false
            }
        } else if (arguments.isNone() && other.arguments.isSome()) {
            return false
        } else if (arguments.isSome() && other.arguments.isNone()) {
            return false
        }
        if (let Some(thisMessageKey) <- messageKey && let Some(otherMessageKey) <- other.messageKey) {
            if (thisMessageKey != otherMessageKey) {
                return false
            }
        } else if (messageKey.isNone() && other.messageKey.isSome()) {
            return false
        } else if (messageKey.isSome() && other.messageKey.isNone()) {
            return false
        }
        return true
    }

    /**
     * @brief Serializes this validation message to a DataModel for JSON output.
     *
     * Creates a structured representation of the validation message including
     * type, code, message, locations, and other metadata. Only non-null fields
     * are included in the serialized output.
     *
     * @return the serialized DataModel representation
     */
    public func serialize(): DataModel {
        let dataModel = DataModelStruct()
        if (let Some(mType) <- messageType) {
            dataModel.add(field<String>("type", mType))
        }
        if (let Some(code) <- code) {
            dataModel.add(field<String>("code", code))
        }
        dataModel.add(field<String>("message", getMessage()))
        if (let Some(instanceLocation) <- instanceLocation) {
            dataModel.add(field<String>("instanceLocation", instanceLocation.toString()))
        }
        if (let Some(property) <- property) {
            dataModel.add(field<String>("property", property))
        }
        if (let Some(evaluationPath) <- evaluationPath) {
            dataModel.add(field<String>("evaluationPath", evaluationPath.toString()))
        }
        if (let Some(schemaLocation) <- schemaLocation) {
            dataModel.add(field<String>("schemaLocation", schemaLocation.toString()))
        }
        if (let Some(messageKey) <- messageKey) {
            dataModel.add(field<String>("messageKey", messageKey))
        }
        if (let Some(args) <- arguments) {
            if (!args.isEmpty()) {
                let list = ArrayList<String>()
                for (i in 0..args.size) {
                    list.add(args[i].toString())
                }
                dataModel.add(Field("arguments", list.toArray().serialize()))
            } else {
                dataModel.add(Field("arguments", Array<String>().serialize()))
            }
        }
        dataModel
    }

    /**
     * @brief Deserializes a ValidationMessage from a DataModel.
     *
     * Creates a ValidationMessage instance from a structured DataModel representation,
     * typically obtained from JSON parsing. Only basic fields are deserialized.
     *
     * @param dataModel the DataModel to deserialize from
     * @return the deserialized ValidationMessage
     * @throws Exception if the dataModel is not a DataModelStruct
     */
    public static func deserialize(dataModel: DataModel): ValidationMessage {
        match (dataModel) {
            case data: DataModelStruct => return ValidationMessageBuilder()
                .setType(String.deserialize(data.get("type")))
                .setCode(String.deserialize(data.get("code")))
                .setMessage(String.deserialize(data.get("message")))
                .setMessageKey(String.deserialize(data.get("messageKey")))
                .setProperty(String.deserialize(data.get("property")))
                .build()

            case _ => throw Exception("this data is not DataModelStruct")
        }
    }
}

/**
 * @brief Builder class for creating ValidationMessage instances.
 *
 * Provides a fluent API for constructing ValidationMessage objects with
 * various validation error details. Extends ValidationMessageBuilderSupport
 * for common builder functionality.
 */
public class ValidationMessageBuilder <: ValidationMessageBuilderSupport<ValidationMessageBuilder> {
    /**
     * @brief Returns this builder instance for method chaining.
     *
     * @return this ValidationMessageBuilder instance
     */
    public func self(): ValidationMessageBuilder {
        this
    }
}

/**
 * @brief Abstract base class providing common functionality for ValidationMessage builders.
 *
 * This class contains all the setter methods and build logic for creating ValidationMessage
 * instances. It uses a generic type parameter to support method chaining in subclasses.
 *
 * @param T the concrete builder type for proper method chaining
 */
public abstract class ValidationMessageBuilderSupport<T> {
    protected var mType: ?String = Option.None

    protected var code: ?String = Option.None

    protected var evaluationPath: ?JsonNodePath = Option.None

    protected var schemaLocation: ?SchemaLocation = Option.None

    protected var instanceLocation: ?JsonNodePath = Option.None

    protected var property: ?String = Option.None

    protected var arguments: ?Array<ToString> = Option.None

    protected var message: ?String = Option.None

    protected var messageSupplier: ?() -> String = Option.None

    protected var messageFormatter: ?MessageFormatter = Option.None

    protected var messageKey: ?String = Option.None

    protected var instanceNode: ?JsonValue = Option.None

    protected var schemaNode: ?JsonValue = Option.None

    /**
     * @brief Returns the concrete builder instance for method chaining.
     *
     * @return the concrete builder instance
     */
    public open func self(): T

    /**
     * @brief Sets the validation error type.
     *
     * @param mType the validation error type (e.g., "required", "type", etc.)
     * @return this builder instance for method chaining
     */
    public func setType(mType: String): T {
        this.mType = mType
        self()
    }

    /**
     * @brief Sets the specific error code for categorization.
     *
     * @param code the error code
     * @return this builder instance for method chaining
     */
    public func setCode(code: String): T {
        this.code = code
        self()
    }

    /**
     * @brief Sets the location in the instance data where the error occurred.
     *
     * @param instanceLocation the instance location
     * @return this builder instance for method chaining
     */
    public func setInstanceLocation(instanceLocation: JsonNodePath): T {
        this.instanceLocation = instanceLocation
        self()
    }

    /**
     * @brief Sets the location of the schema that caused the error.
     *
     * @param schemaLocation the schema location
     * @return this builder instance for method chaining
     */
    public func setSchemaLocation(schemaLocation: SchemaLocation): T {
        this.schemaLocation = schemaLocation
        self()
    }

    /**
     * @brief Sets the evaluation path in the schema where the error occurred.
     *
     * @param evaluationPath the evaluation path
     * @return this builder instance for method chaining
     */
    public func setEvaluationPath(evaluationPath: JsonNodePath): T {
        this.evaluationPath = evaluationPath
        self()
    }

    /**
     * @brief Sets the property name associated with the error.
     *
     * @param property the property name
     * @return this builder instance for method chaining
     */
    public func setProperty(property: String): T {
        this.property = property
        self()
    }

    /**
     * @brief Sets additional arguments for message formatting.
     *
     * @param arguments the arguments array
     * @return this builder instance for method chaining
     */
    public func setArguments(arguments: Array<ToString>): T {
        this.arguments = arguments
        self()
    }

    /**
     * @brief Sets the error message text directly.
     *
     * @param message the error message text
     * @return this builder instance for method chaining
     */
    public func setMessage(message: String): T {
        this.message = message
        self()
    }

    public func setMessageSupplier(messageSupplier: () -> String): T {
        this.messageSupplier = messageSupplier
        self()
    }

    public func setMessageFormatter(messageFormatter: ?MessageFormatter): T {
        this.messageFormatter = messageFormatter
        self()
    }

    /**
     * @brief Sets the message key for internationalization.
     *
     * @param messageKey the message key
     * @return this builder instance for method chaining
     */
    public func setMessageKey(messageKey: String): T {
        this.messageKey = messageKey
        self()
    }

    public func setInstanceNode(instanceNode: JsonValue): T {
        this.instanceNode = instanceNode
        self()
    }

    public func setSchemaNode(schemaNode: ?JsonValue): T {
        this.schemaNode = schemaNode
        self()
    }

    /**
     * @brief Builds a ValidationMessage instance from the configured values.
     *
     * Creates a ValidationMessage using all the values set on this builder.
     * If no message supplier is set, attempts to use the message formatter
     * with the provided arguments.
     *
     * @return the constructed ValidationMessage
     * @throws IllegalStateException if no message or message formatter is set
     */
    public open func build(): ValidationMessage {
        // cjlint-ignore -start !G.VAR.02
        var msgSupplier = this.messageSupplier
        // cjlint-ignore -end !G.VAR.02

        if (let Some(msg) <- message) {
            if (!msg.isBlank()) {
                msgSupplier = {
                    // 对齐上游：显式 message 为 MessageFormat 模板，须以
                    // getMessageArguments() 做 {i} 占位替换（RC9，此前原文返回导致 {0} 泄露字面）
                    => formatMessageTemplate(msg, getMessageArguments())
                }
            } else if (msgSupplier.isNone()) {
                msgSupplier = {
                    // cjlint-ignore -start !G.EXP.03
                    // cjlint-ignore -start !G.ERR.01
                    => messageFormatter?(getMessageArguments()) ?? throw IllegalStateException(
                        "message formatter is not set")
                    // cjlint-ignore -end !G.EXP.03, !G.ERR.01
                    // cjlint-ignore -end !G.ERR.01
                }
            }
        }
        return ValidationMessage(
            this.mType,
            this.code,
            this.evaluationPath,
            this.schemaLocation,
            this.instanceLocation,
            this.property,
            this.arguments,
            this.messageKey,
            msgSupplier,
            this.instanceNode,
            this.schemaNode
        )
    }

    protected func getMessageArguments(): Array<ToString> {
        let args = this.arguments ?? []
        if (let Some(instanceLocation) <- this.instanceLocation) {
            if (args.isEmpty()) {
                return [instanceLocation]
            }
            let arr = ArrayList<ToString>()
            arr.add(instanceLocation)
            for (i in 0..args.size) {
                arr.add(args[i])
            }
            return arr.toArray()
        }
        return args
    }
}
