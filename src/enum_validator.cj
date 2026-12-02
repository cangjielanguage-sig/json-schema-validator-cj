package jsonschemavalidator

import stdxlocal.encoding.json.{JsonArray, JsonFloat, JsonInt, JsonKind, JsonNull, JsonObject, JsonValue, JsonString}
import std.collection.{ArrayList, HashMap, HashSet}
import std.math.numeric.Decimal
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager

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
    private var singleNodesType: ?JsonType = Option.None
    private var hasNullableNode = false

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
            var isSingleNodes = true
            for (i in 0..childrenAmount) {
                if (i > 0) {
                    sb.append(", ")
                }
                if (let Some(childJsonValue) <- schemaNodeArray.get(i)) {
                    let baseJsonNode = BaseJsonNode.create(childJsonValue)
                    nodes.add(baseJsonNode)
                    // 上游以 JsonNode.toString() 渲染枚举元素（字符串带引号的 JSON 文本，RC1）；
                    // asText() 为端口自定义裸文本语义，字符串元素会丢引号。
                    // 浮点元素 JsonValue.toString 为 stdxlocal %f 定点方言（3.500000），
                    // 上游为 Java Double.toString 最短表示（3.5），改用去零 Decimal 文本
                    sb.append(enumElementText(childJsonValue))
                    var nodeType = TypeFactory.getValueNodeType(childJsonValue)
                    if (nodeType == JsonType.INTEGER) {
                        nodeType = JsonType.NUMBER
                    }
                    if (isSingleNodes) {
                        if (let Some(singleNodesType) <- singleNodesType) {
                            if (nodeType != singleNodesType) {
                                isSingleNodes = false
                            }
                        } else {
                            singleNodesType = nodeType
                        }
                    }
                }
            }
            if (!isSingleNodes) {
                singleNodesType = Option.None
            }

            if (validationContext.getConfig().isNullableKeywordEnabled() && let Some(parentSchemaValue) <- parentSchema) {
                if (let Some(rootObjectNode) <- parentSchemaValue.getSchemaNode().tryAsObject() && let Some(nullableNode) <- rootObjectNode
                    .get(NULLABLE_WRAPPER) && nullableNode.asBoolean()) {
                    nodes.add(NULLABLE_NODE_INSTANCE)
                    sb.append(", null")
                    singleNodesType = Option.None
                    hasNullableNode = true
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
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)
        if (hasNullableNode && node.isJsNull()) {
            return
        }
        if (!this.validationContext.getConfig().isTypeLoose() && let Some(singleNodesType) <- singleNodesType) {
            var nodeType = TypeFactory.getValueNodeType(node)
            if (nodeType == JsonType.INTEGER) {
                nodeType = JsonType.NUMBER
            }
            if (nodeType != singleNodesType) {
                executionContext
                    .getValidationErrors()
                    .add(
                        message()
                            .setInstanceNode(node)
                            .setInstanceLocation(instanceLocation)
                            .setFailFast(executionContext.isFailFast())
                            .setArguments(errorMessageArgument)
                            .build())
                return
            }
        }
        let baseJsonNode = BaseJsonNode.create(node)
        if (!nodes.contains(baseJsonNode) &&
            !(this.validationContext.getConfig().isTypeLoose() && isTypeLooseContainsInEnum(baseJsonNode))) { // cjlint-ignore !G.EXP.03 Right operand include side effect.
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments(errorMessageArgument)
                        .build())
        }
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
    private var items: ?ArrayList<BaseJsonNode> = Option.None
    private var cachedHashCode: ?Int64 = Option.None
    private var asTextCache: ?String = Option.None

    public init(jsonArray: JsonArray) {
        let jsonItems = jsonArray.getItems()
        if (jsonItems.isEmpty()) {
            return
        }
        for (i in 0..jsonItems.size) {
            let jsonValue = jsonItems[i]
            if (let Some(itemsLocal) <- items) {
                itemsLocal.add(BaseJsonNode.create(jsonValue))
            } else {
                items = ArrayList<BaseJsonNode>()
                if (let Some(itemsLocal) <- items) {
                    itemsLocal.add(BaseJsonNode.create(jsonValue))
                }
            }
        }
    }

    public func asText(): String {
        if (let Some(asText) <- asTextCache) {
            return asText
        }
        let sb = StringBuilder("[")
        if (let Some(itemsLocal) <- items) {
            for (i in 0..itemsLocal.size) {
                if (i > 0) {
                    sb.append(",")
                }
                sb.append(itemsLocal[i].asText())
            }
        }
        sb.append("]")
        let asText = sb.toString()
        asTextCache = asText
        asText
    }

    public func hashCode(): Int64 {
        if (let Some(hashCode) <- cachedHashCode) {
            return hashCode
        }
        var hasher = DefaultHasher(res: 0)
        if (let Some(itemsLocal) <- items) {
            for (i in 0..itemsLocal.size) {
                hasher.write(itemsLocal[i].hashCode())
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
            return asText() == other.asText()
        }
        return false
    }
    // cjlint-ignore -end !G.OPR.01
}

class ObjectNode <: BaseJsonNode {
    private var items: ?HashMap<FCMPString, BaseJsonNode> = Option.None
    private var cachedHashCode: ?Int64 = Option.None
    private var asTextCache: ?String = Option.None

    public init(jsonObject: JsonObject) {
        let fields = jsonObject.getFields()
        if (fields.isEmpty()) {
            return
        }
        for ((fieldName, fieldValue) in fields) {
            if (let Some(itemsLocal) <- items) {
                itemsLocal.add(fieldName, BaseJsonNode.create(fieldValue))
            } else {
                items = HashMap<FCMPString, BaseJsonNode>()
                if (let Some(itemsLocal) <- items) {
                    itemsLocal.add(fieldName, BaseJsonNode.create(fieldValue))
                }
            }
        }
    }

    public func asText(): String {
        if (let Some(asText) <- asTextCache) {
            return asText
        }
        let sb = StringBuilder("{")
        // cjlint-ignore -start !G.VAR.02
        var nonFirstItem = false
        // cjlint-ignore -end !G.VAR.02
        if (let Some(itemsLocal) <- items) {
            for ((key, value) in itemsLocal) {
                if (nonFirstItem) {
                    sb.append(",")
                } else {
                    nonFirstItem = true
                }
                sb.append("\"")
                sb.append(key.value)
                sb.append("\":")
                sb.append(value.asText())
            }
        }
        sb.append("}")
        let asText = sb.toString()
        asTextCache = asText
        asText
    }

    public func hashCode(): Int64 {
        if (let Some(hashCode) <- cachedHashCode) {
            return hashCode
        }
        var hasher = DefaultHasher(res: 0)
        if (let Some(itemsLocal) <- items) {
            for ((key, value) in itemsLocal) {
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
            return asText() == other.asText()
        }
        return false
    }
    // cjlint-ignore -end !G.OPR.01
}

func getDecimalWithStrippedZeroes(jsonFloat: JsonFloat): Decimal {
    Decimal.parse(jsonFloat.toJsonString().trimEnd("0")).removeTrailingZeros()
}

// 枚举元素消息渲染（上游 JsonNode.toString 语义）：
// 浮点取去零 Decimal 文本（3.5），其余 kind 取 JsonValue.toString 的 JSON 文本（字符串带引号）
func enumElementText(v: JsonValue): String {
    return match (v.kind()) {
        case JsonKind.JsFloat => getDecimalWithStrippedZeroes(v.asFloat()).toString()
        case _ => v.toString()
    }
}
