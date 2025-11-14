package jsonschemavalidator

import stdx.encoding.json.{JsonArray, JsonFloat, JsonInt, JsonKind, JsonNull, JsonObject, JsonValue}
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
            if (TypeFactory.getValueNodeType(jsonValueWrapperNode.jsonValue, this.validationContext.getConfig()) == JsonType
                .STRING) {
                let nodesIter = nodes.iterator()
                // cjlint-ignore -start !G.VAR.02
                let textValue = jsonValueWrapperNode.asText()
                // cjlint-ignore -end !G.VAR.02
                while (let Some(_node) <- nodesIter.next()) {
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
    func equalsTypeLoose(otherNodeAsText: String): Bool
    func asText(): String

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
    private var toStringValueCache: ?String = None
    private var hashCodeCache: ?Int64 = None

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
        if (let Some(value) <- toStringValueCache) {
            return value
        }
        let textValue = jsonValue.toJsonString()
        toStringValueCache = textValue
        return textValue
    }

    public func hashCode(): Int64 {
        if (let Some(value) <- hashCodeCache) {
            return value
        }
        let computed = jsonValue.hashCode()
        hashCodeCache = computed
        return computed
    }

    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as JsonValueWrapperNode)) {
            return jsonValue == other.jsonValue
        }
        return false
    }

    public func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }
}

class DecimalValueNode <: BaseJsonNode {
    private let strippedZeroesDecimalValue: Decimal
    private var toStringValueCache: ?String = None
    private var hashCodeCache: ?Int64 = None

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
        if (let Some(value) <- toStringValueCache) {
            return value
        }
        let textValue = strippedZeroesDecimalValue.toString()
        toStringValueCache = textValue
        return textValue
    }

    public func hashCode(): Int64 {
        if (let Some(value) <- hashCodeCache) {
            return value
        }
        let computed = strippedZeroesDecimalValue.hashCode()
        hashCodeCache = computed
        return computed
    }

    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as DecimalValueNode)) {
            return strippedZeroesDecimalValue == other.strippedZeroesDecimalValue
        }
        return false
    }

    public func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }
}

class ArrayNode <: BaseJsonNode {
    private let items = ArrayList<BaseJsonNode>()
    private var toStringValueCache = ""
    private var hashCodeCache: ?Int64 = None

    public init(jsonArray: JsonArray) {
        let jsonItems = jsonArray.getItems()
        if (jsonItems.isEmpty()) {
            return
        }
        for (jsonValue in jsonItems) {
            items.add(BaseJsonNode.create(jsonValue))
        }
    }

    public func asText(): String {
        if (toStringValueCache.isEmpty()) {
            let sb = StringBuilder("[")
            for (i in 0..items.size) {
                if (i > 0) {
                    sb.append(",")
                }
                sb.append(items[i].asText())
            }
            sb.append("]")
            toStringValueCache = sb.toString()
        }
        return toStringValueCache
    }

    public func hashCode(): Int64 {
        if (let Some(value) <- hashCodeCache) {
            return value
        }
        var hasher = DefaultHasher(res: 0)
        for (i in 0..items.size) {
            hasher.write(items[i].hashCode())
        }
        let computed = hasher.finish()
        hashCodeCache = computed
        return computed
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as ArrayNode)) {
            if (items.size != other.items.size) {
                return false
            }
            for (i in 0..items.size) {
                if (items[i] != other.items[i]) {
                    return false
                }
            }
            return true
        }
        return false
    }
    // cjlint-ignore -end !G.OPR.01

    public func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }
}

class ObjectNode <: BaseJsonNode {
    private let items = HashMap<String, BaseJsonNode>()
    private var toStringValueCache = ""
    private var hashCodeCache: ?Int64 = None

    public init(jsonObject: JsonObject) {
        let fields = jsonObject.getFields()
        if (fields.isEmpty()) {
            return
        }
        for ((fieldName, fieldValue) in fields) {
            items.add(fieldName, BaseJsonNode.create(fieldValue))
        }
    }

    public func asText(): String {
        if (toStringValueCache.isEmpty()) {
            let sb = StringBuilder("{")
            // cjlint-ignore -start !G.VAR.02
            var nonFirstItem = false
            // cjlint-ignore -end !G.VAR.02
            let itemsIter = items.iterator()
            while (let Some(entry) <- itemsIter.next()) {
                if (nonFirstItem) {
                    sb.append(",")
                } else {
                    nonFirstItem = true
                }
                sb.append("\"${entry[0]}\":")
                sb.append(entry[1].asText())
            }
            sb.append("}")
            toStringValueCache = sb.toString()
        }
        return toStringValueCache
    }

    public func hashCode(): Int64 {
        if (let Some(value) <- hashCodeCache) {
            return value
        }
        var hasher = DefaultHasher(res: 0)
        let itemsIter = items.iterator()
        while (let Some(entry) <- itemsIter.next()) {
            hasher.write(entry[0].hashCode())
            hasher.write(entry[1].hashCode())
        }
        let computed = hasher.finish()
        hashCodeCache = computed
        return computed
    }

    // cjlint-ignore -start !G.OPR.01
    public operator func ==(rhs: BaseJsonNode): Bool {
        if (let Some(other) <- (rhs as ObjectNode)) {
            if (items.size != other.items.size) {
                return false
            }
            let itemsIter = items.iterator()
            while (let Some(entry) <- itemsIter.next()) {
                if (let Some(rValue) <- other.items.get(entry[0])) {
                    if (entry[1] != rValue) {
                        return false
                    }
                } else {
                    return false
                }
            }
            return true
        }
        return false
    }
    // cjlint-ignore -end !G.OPR.01

    public func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }
}

func getDecimalWithStrippedZeroes(jsonFloat: JsonFloat): Decimal {
    Decimal.parse(jsonFloat.toJsonString().trimEnd("0")).removeTrailingZeros()
}
