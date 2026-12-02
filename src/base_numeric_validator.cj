package jsonschemavalidator

import std.core.Ordering
import std.convert.Parsable
import std.math.numeric.Decimal
import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonKind
import stdxlocal.encoding.json.JsonInt
import stdxlocal.encoding.json.JsonFloat
import stdxlocal.encoding.json.JsonString
import stdxlocal.StringCacheManager

/**
 * Base class for validators that work with numeric threshold values.
 * Provides common functionality for extracting and comparing numeric values
 * from schema nodes and instance nodes.
 */
public abstract class BaseNumericValidator <: BaseJsonValidator {
    protected let thresholdComparator: ThresholdComparator

    /**
     * @throws JsonSchemaException if property value is not a number value
     */
    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: ?JsonSchema,
        errorMessageType: ErrorMessageType,
        keyword: Keyword,
        validationContext: ValidationContext
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext)

        match (schemaNode.kind()) {
            case JsonKind.JsInt => this.thresholdComparator = Int64ThresholdComparator(schemaNode)
            case JsonKind.JsFloat => this.thresholdComparator = Float64ThresholdComparator(schemaNode)
            case JsonKind.JsString => this.thresholdComparator = NumericAsTextThresholdComparator(schemaNode)
            case _ => throw JsonSchemaException("Property value is not a number: ${schemaNode.toString()}")
        }
    }

    protected func getNodeFieldTypeOfSchemaNode(): ?String {
        let schemaNodeSome = this.getParentSchema()?.getSchemaNode()
        return if (let Some(schemaNode) <- schemaNodeSome) {
            schemaNode.tryStringField(TYPE_WRAPPER)
        } else {
            None
        }
    }
}

public abstract class ThresholdComparator {
    protected func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering

    protected func thresholdValue(): String
}

private class Int64ThresholdComparator <: ThresholdComparator {
    private let int64Threshold: Int64

    Int64ThresholdComparator(schemaNode: JsonValue) {
        int64Threshold = schemaNode.asInt().getValue()
    }

    /**
     * @throws JsonSchemaException if node value is not a number (respecting isTypeLoose)
     */
    public func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering {
        match (node.kind()) {
            case JsonKind.JsInt =>
                let int64NodeValue = node.asInt().getValue()
                return int64NodeValue.compare(int64Threshold)

            case JsonKind.JsFloat =>
                let float64NodeValue = node.asFloat().getValue()
                // ±Inf 无法用 Decimal 表示（Decimal.parse("inf") 抛 IllegalArgumentException，
                // 造成契约外异常穿透，RC11）；按上游 doubleValue 语义短路：
                // +Inf 大于任意有限阈值、-Inf 小于任意有限阈值（本分支阈值必为有限值）
                if (float64NodeValue.isInf()) {
                    return if (float64NodeValue > 0.0) {
                        Ordering.GT
                    } else {
                        Ordering.LT
                    }
                }
                let decimalNodeValue = Decimal.parse(float64NodeValue.toString())
                return decimalNodeValue.compare(Decimal(int64Threshold))

            case JsonKind.JsString =>
                if (!isTypeLoose) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }
                try {
                    let decimalNodeValue = Decimal.parse(node.asString().getValue())
                    return decimalNodeValue.compare(Decimal(int64Threshold))
                } catch (_: IllegalArgumentException) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }

            case _ => throw JsonSchemaException("Property value is not a number: ${node.toString()}")
        }
    }

    public func thresholdValue(): String {
        return int64Threshold.toString()
    }
}

private class Float64ThresholdComparator <: ThresholdComparator {
    private let float64Threshold: Float64

    Float64ThresholdComparator(schemaNode: JsonValue) {
        float64Threshold = schemaNode.asFloat().getValue()
    }

    /**
     * @throws JsonSchemaException if node value is not a number (respecting isTypeLoose)
     */
    public func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering {
        match (node.kind()) {
            case JsonKind.JsInt =>
                let decimalNodeValue = Decimal(node.asInt().getValue())
                return decimalNodeValue.compare(Decimal(float64Threshold))

            case JsonKind.JsFloat =>
                let float64NodeValue = node.asFloat().getValue()
                return float64NodeValue.compare(float64Threshold)

            case JsonKind.JsString =>
                if (!isTypeLoose) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }
                try {
                    let decimalNodeValue = Decimal.parse(node.asString().getValue())
                    return decimalNodeValue.compare(Decimal.parse(float64Threshold.toString()))
                } catch (_: IllegalArgumentException) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }

            case _ => throw JsonSchemaException("Property value is not a number: ${node.toString()}")
        }
    }

    public func thresholdValue(): String {
        return Decimal(float64Threshold).removeTrailingZeros().toString()
    }
}

private class NumericAsTextThresholdComparator <: ThresholdComparator {
    private let decimalThreshold: Decimal

    NumericAsTextThresholdComparator(schemaNode: JsonValue) {
        decimalThreshold = getDecimalFromJsonValue(schemaNode, true)
    }

    /**
     * @throws JsonSchemaException if node value is not a number (respecting isTypeLoose)
     */
    public func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering {
        // ±Inf 短路（RC11）：±Inf 无法用 Decimal 表示（构造即抛异常），
        // 按上游 doubleValue 语义：+Inf 大于任意有限阈值、-Inf 小于任意有限阈值
        // （本 comparator 的阈值来自字符串数字的 Decimal.parse，必为有限值）
        if (node.isJsFloat()) {
            let fv = node.asFloat().getValue()
            if (fv.isInf()) {
                return if (fv > 0.0) {
                    Ordering.GT
                } else {
                    Ordering.LT
                }
            }
        }
        let decimalNodeValue = getDecimalFromJsonValue(node, isTypeLoose)
        return decimalNodeValue.compare(decimalThreshold)
    }

    public func thresholdValue(): String {
        return decimalThreshold.removeTrailingZeros().toString()
    }

    /**
     * @throws JsonSchemaException if property value is not a number value
     */
    private static func getDecimalFromJsonValue(node: JsonValue, isTypeLoose: Bool): Decimal {
        match (node.kind()) {
            case JsonKind.JsInt => return Decimal(node.asInt().getValue())
            case JsonKind.JsFloat => return Decimal(node.asFloat().getValue())
            case JsonKind.JsString =>
                if (!isTypeLoose) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }
                try {
                    return Decimal.parse(node.asString().getValue())
                } catch (_: IllegalArgumentException) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }

            case _ => throw JsonSchemaException("Property value is not a number: ${node.toString()}")
        }
    }
}
