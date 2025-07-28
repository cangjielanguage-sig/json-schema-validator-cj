package jsonschemavalidator

import stdx.encoding.json.{JsonArray, JsonFloat, JsonInt, JsonKind, JsonNull, JsonObject, JsonValue}
import std.collection.{ArrayList, Set, HashSet, HashMap, forEach}
import std.math.numeric.Decimal

public class EnumValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => EnumValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.ENUM),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.ENUM,
        newInstance
    )

    private static let NULLABLE_NODE_INSTANCE = BaseJsonNode.create(JsonNull())

    private let errorMessageArgument: String
    private let nodes = HashSet<BaseJsonNode>()

    // cjlint-ignore -start !G.FUN.02
    public init(
        errorMessageType: ErrorMessageType,
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, validatorKeyword,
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
    // cjlint-ignore -end !G.FUN.02

    private static func asText(jsonNode: JsonValue): String {
        return jsonNode.toJsonString()
    }

    // cjlint-ignore -start !G.FUN.02
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)
        let result = HashSet<ValidationMessage>()
        let baseJsonNode = BaseJsonNode.create(node)

        if (!nodes.contains(baseJsonNode) &&
            !(this.validationContext.getConfig().isTypeLoose() && isTypeLooseContainsInEnum(baseJsonNode))) {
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
    // cjlint-ignore -end !G.FUN.02

    private func isTypeLooseContainsInEnum(baseJsonValue: BaseJsonNode): Bool {
        if (let Some(jsonValueWrapperNode) <- (baseJsonValue as JsonValueWrapperNode)) {
            if (TypeFactory.getValueNodeType(jsonValueWrapperNode.jsonValue, this.validationContext.getConfig()) == JsonType
                .STRING) {
                let nodesIter = nodes.iterator()
                let textValue = jsonValueWrapperNode.asText()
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
            case JsonKind.JsInt => DecimalValueNode(jsonValue.asInt())
            case JsonKind.JsFloat => DecimalValueNode(jsonValue.asFloat())
            case JsonKind.JsArray => ArrayNode(jsonValue.asArray())
            case JsonKind.JsObject => ObjectNode(jsonValue.asObject())
            case _ => JsonValueWrapperNode(jsonValue)
        }
    }
}

class JsonValueWrapperNode <: BaseJsonNode {
    let jsonValue: JsonValue

    public init(jsonValue: JsonValue) {
        if (jsonValue.kind() == JsonKind.JsFloat || jsonValue.kind() == JsonKind.JsArray || jsonValue.kind() == JsonKind
            .JsObject) {
            throw IllegalArgumentException(
                "JsonValueWrapper is intented to use with other JsonValue kinds than JsFloat or JsArray or JsObject")
        }
        this.jsonValue = jsonValue
    }

    public func asText(): String {
        return jsonValue.toJsonString()
    }

    public func hashCode(): Int64 {
        return jsonValue.hashCode()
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

    public init(jsonFloat: JsonFloat) {
        strippedZeroesDecimalValue = getDecimalWithStrippedZeroes(jsonFloat)
    }

    public init(jsonInt: JsonInt) {
        strippedZeroesDecimalValue = Decimal(jsonInt.getValue())
    }

    public func asText(): String {
        return strippedZeroesDecimalValue.toString()
    }

    public func hashCode(): Int64 {
        return strippedZeroesDecimalValue.hashCode()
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

    public init(jsonArray: JsonArray) {
        jsonArray.getItems().iterator() |> forEach {
            jsonValue => items.add(BaseJsonNode.create(jsonValue))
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
        var hasher = DefaultHasher(res: 0)
        for (item in items) {
            hasher.write(item.hashCode())
        }
        return hasher.finish()
    }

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

    public func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }
}

class ObjectNode <: BaseJsonNode {
    private let items = HashMap<String, BaseJsonNode>()
    private var toStringValueCache = ""

    public init(jsonObject: JsonObject) {
        jsonObject
            .getFields()
            .iterator()
            .forEach({
                entry: (String, JsonValue) => items.add(entry[0], BaseJsonNode.create(entry[1]))
            })
    }

    public func asText(): String {
        if (toStringValueCache.isEmpty()) {
            let sb = StringBuilder("{")
            var nonFirstItem = false
            // TODO: what about items' order consistency in HashMap??
            // It's important when comparing String representation of objects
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
        var hasher = DefaultHasher(res: 0)
        let itemsIter = items.iterator()
        while (let Some(entry) <- itemsIter.next()) {
            hasher.write(entry[0].hashCode())
            hasher.write(entry[1].hashCode())
        }
        return hasher.finish()
    }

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

    public func equalsTypeLoose(otherNodeAsText: String): Bool {
        return asText() == otherNodeAsText
    }
}

private func getDecimalWithStrippedZeroes(jsonFloat: JsonFloat): Decimal {
    Decimal.parse(jsonFloat.toJsonString().trimEnd("0")).removeTrailingZeros()
}
