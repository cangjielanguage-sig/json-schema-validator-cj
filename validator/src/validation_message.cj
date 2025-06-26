package jsonschemavalidator

import stdx.encoding.json.ToJson
import std.unicode.UnicodeStringExtension
import std.collection.HashMap
import stdx.encoding.json.JsonValue
import stdx.serialization.serialization.field
import stdx.serialization.serialization.DataModel
import stdx.serialization.serialization.DataModelStruct
import stdx.serialization.serialization.Serializable

/**
 * The output format.
 */
public class ValidationMessage <: ToString & Hashable & Equatable<ValidationMessage> & Serializable<ValidationMessage> {
    private let mType: ?String

    private let code: ?String

    private let evaluationPath: ?JsonNodePath

    private let schemaLocation: ?SchemaLocation

    private let instanceLocation: ?JsonNodePath

    private let property: ?String

    private let arguments: ?Array<Any>

    private let messageKey: ?String

    private let messageSupplier: ?() -> String

    private let details: ?HashMap<String, Any>

    private let instanceNode: ?JsonValue

    private let schemaNode: ?JsonValue

    public init(
        mType: ?String,
        code: ?String,
        evaluationPath: ?JsonNodePath,
        schemaLocation: ?SchemaLocation,
        instanceLocation: ?JsonNodePath,
        property: ?String,
        arguments: ?Array<Any>,
        messageKey: ?String,
        messageSupplier: ?() -> String,
        details: ?HashMap<String, Any>,
        instanceNode: ?JsonValue,
        schemaNode: ?JsonValue
    ) {
        this.mType = mType
        this.code = code
        this.evaluationPath = evaluationPath
        this.schemaLocation = schemaLocation
        this.instanceLocation = instanceLocation
        this.property = property
        this.arguments = arguments
        this.messageKey = messageKey
        this.messageSupplier = messageSupplier
        this.details = details
        this.instanceNode = instanceNode
        this.schemaNode = schemaNode
    }

    public func getType(): ?String {
        this.mType
    }

    public func getCode(): ?String {
        this.code
    }

    public func getEvaluationPath(): ?JsonNodePath {
        this.evaluationPath
    }

    public func getSchemaLocation(): ?SchemaLocation {
        this.schemaLocation
    }

    public func getInstanceLocation(): ?JsonNodePath {
        this.instanceLocation
    }

    public func getProperty(): ?String {
        this.property
    }

    public func getArguments(): ?Array<Any> {
        this.arguments
    }

    public func getMessageKey(): ?String {
        this.messageKey
    }

    public func getMessage(): String {
        this.messageSupplier?() ?? String.empty
    }

    public func getDetails(): ?HashMap<String, Any> {
        this.details
    }

    public func getInstanceNode(): ?JsonValue {
        this.instanceNode
    }

    public func getSchemaNode(): ?JsonValue {
        this.schemaNode
    }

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

    public func toString(): String {
        this.getMessage()
    }

    public func toJsonString(): String {
        this.serialize().toJson().toString()
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: mType.hashCode())
        hasher.write(code.hashCode())
        hasher.write(evaluationPath?.hashCode() ?? 0)
        hasher.write(instanceLocation?.hashCode() ?? 0)
        hasher.write(arguments?.hashCode() ?? 0)
        hasher.write(details?.hashCode() ?? 0)
        hasher.write(messageKey?.hashCode() ?? 0)
        return hasher.finish()
    }

    // cjlint-ignore -start !G.FUN.01
    public operator func ==(other: ValidationMessage): Bool {
        if (this.hashCode() == other.hashCode()) {
            return true
        }
        if (mType != other.mType) {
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
        if (let Some(thisDetails) <- details && let Some(otherDetails) <- other.details) {
            if (thisDetails.hashCode() != otherDetails.hashCode()) {
                return false
            }
        } else if (details.isNone() && other.details.isSome()) {
            return false
        } else if (details.isSome() && other.details.isNone()) {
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
    // cjlint-ignore -end !G.FUN.01

    public func serialize(): DataModel {
        let dataModel = DataModelStruct()
        if (let Some(jsonType) <- this.mType) {
            dataModel.add(field<String>("type", jsonType))
        }
        if (let Some(jsonCode) <- this.code) {
            dataModel.add(field<String>("code", jsonCode))
        }
        dataModel.add(field<String>("message", this.getMessage()))
        if (let Some(jsonInstanceLocation) <- this.instanceLocation) {
            dataModel.add(field<String>("instanceLocation", jsonInstanceLocation.toString()))
        }
        if (let Some(jsonProperty) <- this.property) {
            dataModel.add(field<String>("property", jsonProperty))
        }
        if (let Some(jsonEvaluationPath) <- this.evaluationPath) {
            dataModel.add(field<String>("evaluationPath", jsonEvaluationPath.toString()))
        }
        if (let Some(jsonSchemaLocation) <- this.schemaLocation) {
            dataModel.add(field<String>("schemaLocation", jsonSchemaLocation.toString()))
        }
        if (let Some(jsonMessageKey) <- this.messageKey) {
            dataModel.add(field<String>("messageKey", jsonMessageKey))
        }
        // .add(field<Option<Array<Any>>>("arguments", this.arguments))
        // .add(field<Option<Map<String, Any>>>("details", this.details))
        dataModel
    }

    public static func deserialize(dataModel: DataModel): ValidationMessage {
        var dms = match (dataModel) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return ValidationMessageBuilder()
            .setType(String.deserialize(dms.get("type")))
            .setCode(String.deserialize(dms.get("code")))
            .setMessage(String.deserialize(dms.get("message")))
            .setMessageKey(String.deserialize(dms.get("messageKey")))
            .setProperty(String.deserialize(dms.get("property")))
            .build()
    }
}

public open class ValidationMessageBuilder {
    protected var mType: ?String = Option.None

    protected var code: ?String = Option.None

    protected var evaluationPath: ?JsonNodePath = Option.None

    protected var schemaLocation: ?SchemaLocation = Option.None

    protected var instanceLocation: ?JsonNodePath = Option.None

    protected var property: ?String = Option.None

    protected var arguments: ?Array<Any> = Option.None

    protected var details: ?HashMap<String, Any> = Option.None

    protected var message: ?String = Option.None

    protected var messageSupplier: ?() -> String = Option.None

    protected var messageFormatter: ?MessageFormatter = Option.None
    protected var messageFormat: ?MessageFormatter = Option.None

    protected var messageKey: ?String = Option.None

    protected var instanceNode: ?JsonValue = Option.None

    protected var schemaNode: ?JsonValue = Option.None

    public func setType(mType: String): ValidationMessageBuilder {
        this.mType = mType
        this
    }

    public func setCode(code: String): ValidationMessageBuilder {
        this.code = code
        this
    }
    public func setInstanceLocation(instanceLocation: JsonNodePath): ValidationMessageBuilder {
        this.instanceLocation = instanceLocation
        this
    }

    public func setSchemaLocation(schemaLocation: SchemaLocation): ValidationMessageBuilder {
        this.schemaLocation = schemaLocation
        this
    }

    public func setEvaluationPath(evaluationPath: JsonNodePath): ValidationMessageBuilder {
        this.evaluationPath = evaluationPath
        this
    }

    public func setProperty(property: String): ValidationMessageBuilder {
        this.property = property
        this
    }

    public func setArguments(arguments: Array<Any>): ValidationMessageBuilder {
        this.arguments = arguments
        this
    }

    public func setDetails(details: HashMap<String, Any>): ValidationMessageBuilder {
        this.details = details
        this
    }

    public func setMessage(message: String): ValidationMessageBuilder {
        this.message = message
        this
    }

    public func setMessageSupplier(messageSupplier: () -> String): ValidationMessageBuilder {
        this.messageSupplier = messageSupplier
        this
    }

    public func setMessageFormatter(messageFormatter: ?MessageFormatter): ValidationMessageBuilder {
        this.messageFormatter = messageFormatter
        this
    }

    public func setMessageFormat(messageFormat: ?MessageFormatter): ValidationMessageBuilder {
        this.messageFormat = messageFormat
        this
    }

    public func setMessageKey(messageKey: String): ValidationMessageBuilder {
        this.messageKey = messageKey
        this
    }

    public func setInstanceNode(instanceNode: JsonValue): ValidationMessageBuilder {
        this.instanceNode = instanceNode
        this
    }

    public func setSchemaNode(schemaNode: JsonValue): ValidationMessageBuilder {
        this.schemaNode = schemaNode
        this
    }

    public open func build(): ValidationMessage {
        // cjlint-ignore -start !G.VAR.02
        var msgSupplier = this.messageSupplier
        // cjlint-ignore -end !G.VAR.02

        if (let Some(msg) <- message) {
            if (!msg.isBlank()) {
                msgSupplier = {=> msg}
            } else if (msgSupplier.isNone()) {
                msgSupplier = {
                    // cjlint-ignore -start !G.EXP.03
                    // cjlint-ignore -start !G.ERR.01
                    => messageFormatter?(getMessageArguments()) ?? messageFormat?(getMessageArguments()) ?? throw IllegalStateException(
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
            this.details,
            this.instanceNode,
            this.schemaNode
        )
    }

    protected func getMessageArguments(): ?Array<Any> {
        let size = match (this.arguments) {
            case Some(args) => args.size
            case None => 0
        } + 1
        // cjlint-ignore -start !G.VAR.02
        let initElement = {
            i => match (i) {
                case 0 => this.instanceLocation as Any
                case _ => this.arguments?[i - 1]
            }
        }
        // cjlint-ignore -end !G.VAR.02
        Array<Any>(size, {i => initElement(i)})
    }
}
