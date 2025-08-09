package jsonschemavalidator

import std.core.Ordering
import std.convert.Parsable
import std.math.numeric.Decimal
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonFloat
import stdx.encoding.json.JsonString

/**
 * Base class for validators that work with numeric threshold values.
 * Provides common functionality for extracting and comparing numeric values
 * from schema nodes and instance nodes.
 */
public abstract class BaseNumericValidator <: BaseJsonValidator {
    
    protected let thresholdComparator: ThresholdComparator

    /**
     * @throw JsonSchemaException if property value is not a number value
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
            schemaNode.tryStringField("type")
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

    public func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering {
        match (node.kind()) {
            case JsonKind.JsInt =>
                let int64NodeValue = node.asInt().getValue()
                return int64NodeValue.compare(int64Threshold)

            case JsonKind.JsFloat =>
                let decimalNodeValue = Decimal.parse(node.asFloat().getValue().toString())
                return decimalNodeValue.compare(Decimal(int64Threshold))

            case JsonKind.JsString =>
                if (!isTypeLoose) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }
                try {
                    let decimalNodeValue = Decimal.parse(node.asString().getValue())
                    return decimalNodeValue.compare(Decimal(int64Threshold))
                } catch (e: IllegalArgumentException) {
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
        println("Float64ThresholdComparator: float64Threshold = ${float64Threshold}, schemaNode = ${schemaNode.toJsonString()}")
    }

    public func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering {
        match (node.kind()) {
            case JsonKind.JsInt =>
                let decimalNodeValue = Decimal(node.asInt().getValue())
                return decimalNodeValue.compare(Decimal(float64Threshold))

            case JsonKind.JsFloat =>
                let float64NodeValue = node.asFloat().getValue()
                return float64NodeValue.compare(float64Threshold)

            case JsonKind.JsString =>
                //println("Float64ThresholdComparator: JsonKind.JsString, node = ${node}, str value = ${node.asString().getValue()}")
                if (!isTypeLoose) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }
                try {
                    let decimalNodeValue = Decimal.parse(node.asString().getValue())
                    //println("Float64ThresholdComparator: decimalNodeValue = ${decimalNodeValue}, schemaDecimalValue = ${Decimal(float64Threshold)}")
                    let eq = decimalNodeValue.compare(Decimal.parse(float64Threshold.toString()))
                    //println("Float64ThresholdComparator: eq = ${eq}")
                    return eq
                } catch (e: IllegalArgumentException) {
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

    public func compareThreshold(node: JsonValue, isTypeLoose: Bool): Ordering {
        let decimalNodeValue = getDecimalFromJsonValue(node, isTypeLoose)
        return decimalNodeValue.compare(decimalThreshold)
    }

    public func thresholdValue(): String {
        return decimalThreshold.removeTrailingZeros().toString()
    }

    /**
     * throw JsonSchemaException if property value is not a number value
     */
    static private func getDecimalFromJsonValue(node: JsonValue, isTypeLoose: Bool): Decimal {
        match (node.kind()) {
            case JsonKind.JsInt => return Decimal(node.asInt().getValue())
            case JsonKind.JsFloat => return Decimal(node.asFloat().getValue())
            case JsonKind.JsString =>
                if (!isTypeLoose) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }
                try {
                    return Decimal.parse(node.asString().getValue())
                } catch (e: IllegalArgumentException) {
                    throw JsonSchemaException("Property value is not a number: ${node.toString()}")
                }

            case _ => throw JsonSchemaException("Property value is not a number: ${node.toString()}")
        }
    }
}
