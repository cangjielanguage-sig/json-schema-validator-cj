package jsonschemavalidator

import stdx.encoding.json.{JsonArray, JsonFloat, JsonInt, JsonKind, JsonNull, JsonObject, JsonValue, JsonString}
import std.collection.{ArrayList, HashMap, HashSet, Set}
import std.math.numeric.Decimal

public class EnumValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => EnumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ENUM),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ENUM,
        NEW_INSTANCE
    )

    private static let NULLABLE_NODE_INSTANCE = BaseJsonNode.create(JsonNull())

    private let errorMessageArgument: String
    private let nodes = HashSet<BaseJsonNode>()

    /**
     * @throws IllegalArgumentException when enum contains unsupported JSON kinds for JsonValueWrapperNode
     */
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, VALIDATOR_KEYWORD,
            validationContext)
        if (schemaNode.kind() == JsonKind.JsArray) {
            let schemaNodeArray = schemaNode.asArray()
            let childrenAmount = schemaNodeArray.size()
            let sb = StringBuilder()
            sb.append("[")

            for (i in 0..childrenAmount) {
                if (i > 0) {
                    sb.append(", ")
                }
                if (let Some(childJsonValue) <- schemaNodeArray.get(i)) {
                    let baseJsonNode = BaseJsonNode.create(childJsonValue)
                    nodes.add(baseJsonNode)
                    sb.append(baseJsonNode.asText())
                }
            }

            if (validationContext.getConfig().isNullableKeywordEnabled() && let Some(parentSchemaValue) <- parentSchema) {
                if (let Some(rootObjectNode) <- parentSchemaValue.getSchemaNode().tryAsObject() && let Some(nullableNode) <- rootObjectNode
                    .get("nullable") && nullableNode.asBoolean()) {
                    nodes.add(NULLABLE_NODE_INSTANCE)
                    sb.append(", null")
                }
            }
            sb.append("]")

            errorMessageArgument = sb.toString()
        } else {
            errorMessageArgument = "[none]"
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        let result = LazyHashSet<ValidationMessage>()
        let baseJsonNode = BaseJsonNode.create(node)

        if (!nodes.contains(baseJsonNode) &&
            !(this.validationContext.getConfig().isTypeLoose() && isTypeLooseContainsInEnum(baseJsonNode))) { // cjlint-ignore !G.EXP.03 Right operand include side effect.
            result.add(
                message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setFailFast(executionContext.isFailFast())
                    .setArguments(errorMessageArgument)
                    .build())
        }
        return result
    }

    private func isTypeLooseContainsInEnum(baseJsonValue: BaseJsonNode): Bool {
        if (let Some(jsonValueWrapperNode) <- (baseJsonValue as JsonValueWrapperNode)) {
            if (TypeFactory.getValueNodeType(jsonValueWrapperNode.jsonValue) == JsonType.STRING) {
                // cjlint-ignore -start !G.VAR.02
                let textValue = jsonValueWrapperNode.asText()
                // cjlint-ignore -end !G.VAR.02
                for (_node in nodes) {
                    if (_node.equalsTypeLoose(textValue)) {
                        return true
                    }
                }
            }
        }

        return false
    }
}

interface BaseJsonNode <: Hashable & Equatable<BaseJsonNode> {
    func asText(): String
    func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }

    static func create(jsonValue: JsonValue): BaseJsonNode {
        return match (jsonValue.kind()) {
            case JsonKind.JsInt => DecimalValueNode.fromInt(jsonValue.asInt())
            case JsonKind.JsFloat => DecimalValueNode.fromFloat(jsonValue.asFloat())
            case JsonKind.JsArray => ArrayNode(jsonValue.asArray())
            case JsonKind.JsObject => ObjectNode(jsonValue.asObject())
            case _ => JsonValueWrapperNode(jsonValue)
        }
    }
}

class JsonValueWrapperNode <: BaseJsonNode {
    let jsonValue: JsonValue
    private var cachedHashCode: ?Int64 = Option.None
    private var asTextCache: ?String = Option.None

    /**
     * @throws IllegalArgumentException when created with unsupported JsonValue kinds
     */
    public init(jsonValue: JsonValue) {
        if (jsonValue.kind() == JsonKind.JsFloat || jsonValue.kind() == JsonKind.JsArray || jsonValue.kind() == JsonKind
            .JsObject) {
            throw IllegalArgumentException(
                "JsonValueWrapper is intented to use with other JsonValue kinds than JsFloat or JsArray or JsObject")
        }
        this.jsonValue = jsonValue
    }

    public func asText(): String {
        if (let Some(asText) <- asTextCache) {
            return asText
        }
        let asText = if (let Some(stringNode) <- (jsonValue as JsonString)) {
            stringNode.getValue()
        } else {
            jsonValue.toJsonString()
        }
        asTextCache = asText
        asText
    }

    public func hashCode(): Int64 {
        if (let Some(hashCode) <- cachedHashCode) {
            return hashCode
        }
        let hashCode = jsonValue.hashCode()
        cachedHashCode = hashCode
        hashCode
    }

    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as JsonValueWrapperNode)) {
            if (hashCode() != other.hashCode()) {
                return false
            }
            return asText() == other.asText()
        }
        return false
    }
}

class DecimalValueNode <: BaseJsonNode {
    private let strippedZeroesDecimalValue: Decimal
    private var cachedHashCode: ?Int64 = Option.None
    private var asTextCache: ?String = Option.None

    public init(decimal: Decimal) {
        strippedZeroesDecimalValue = decimal
    }

    public static func fromFloat(jsonFloat: JsonFloat): DecimalValueNode {
        return DecimalValueNode(getDecimalWithStrippedZeroes(jsonFloat))
    }

    public static func fromInt(jsonInt: JsonInt): DecimalValueNode {
        return DecimalValueNode(Decimal(jsonInt.getValue()))
    }

    public func asText(): String {
        if (let Some(asText) <- asTextCache) {
            return asText
        }
        let asText = strippedZeroesDecimalValue.toString()
        asTextCache = asText
        asText
    }

    public func hashCode(): Int64 {
        if (let Some(hashCode) <- cachedHashCode) {
            return hashCode
        }
        let hashCode = strippedZeroesDecimalValue.hashCode()
        cachedHashCode = hashCode
        hashCode
    }

    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as DecimalValueNode)) {
            return strippedZeroesDecimalValue == other.strippedZeroesDecimalValue
        }
        return false
    }
}

class ArrayNode <: BaseJsonNode {
    public let jsonArray: JsonArray
    private var cachedHashCode: ?Int64 = Option.None
    private var asTextCache: ?String = Option.None

    public init(jsonArray: JsonArray) {
        this.jsonArray = jsonArray
    }

    public func asText(): String {
        if (let Some(asText) <- asTextCache) {
            return asText
        }
        let asText = jsonArray.toString()
        asTextCache = asText
        asText
    }

    public func hashCode(): Int64 {
        if (let Some(hashCode) <- cachedHashCode) {
            return hashCode
        }
        var hasher = DefaultHasher(res: 0)
        if (!jsonArray.getItems().isEmpty()) {
            for (item in jsonArray.getItems()) {
                hasher.write(item.hashCode())
            }
        }
        let hashCode = hasher.finish()
        cachedHashCode = hashCode
        hashCode
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as ArrayNode)) {
            if (hashCode() != other.hashCode()) {
                return false
            }
            return this.jsonArray == other.jsonArray
        }
        return false
    }
}

class ObjectNode <: BaseJsonNode {
    public let jsonObject: JsonObject
    private var cachedHashCode: ?Int64 = Option.None
    private var asTextCache: ?String = Option.None

    public init(jsonObject: JsonObject) {
        this.jsonObject = jsonObject
    }

    public func asText(): String {
        if (let Some(asText) <- asTextCache) {
            return asText
        }
        let asText = jsonObject.toString()
        asTextCache = asText
        asText
    }

    public func hashCode(): Int64 {
        if (let Some(hashCode) <- cachedHashCode) {
            return hashCode
        }
        var hasher = DefaultHasher(res: 0)
        if (!jsonObject.getFields().isEmpty()) {
            for ((key, value) in jsonObject.getFields()) {
                hasher.write(key.hashCode())
                hasher.write(value.hashCode())
            }
        }
        let hashCode = hasher.finish()
        cachedHashCode = hashCode
        hashCode
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as ObjectNode)) {
            if (hashCode() != other.hashCode()) {
                return false
            }
            return this.jsonObject == other.jsonObject
        }
        return false
    }
    // cjlint-ignore -end !G.OPR.01
}

func getDecimalWithStrippedZeroes(jsonFloat: JsonFloat): Decimal {
    Decimal.parse(jsonFloat.toJsonString().trimEnd("0")).removeTrailingZeros()
}
