package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.encoding.json.JsonInt
import stdx.encoding.json.JsonFloat
import std.core.Ordering
import std.convert.Parsable

/**
 * Base class for validators that work with numeric threshold values.
 * Provides common functionality for extracting and comparing numeric values
 * from schema nodes and instance nodes.
 */
public abstract class BaseNumericValidator <: BaseJsonValidator {
    protected let schemaThresholdInt: Int64
    protected let schemaThresholdFloat: Float64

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
        // Extract threshold values from schema node
        if (!schemaNode.isJsNumber() && !schemaNode.isJsString()) {
            this.schemaThresholdInt = 0
            this.schemaThresholdFloat = 0.0
        } else {
            let (thresholdInt, thresholdFloat) = extractThresholdValues(schemaNode)
            this.schemaThresholdInt = thresholdInt
            this.schemaThresholdFloat = thresholdFloat
        }
    }

    /**
     * Extracts numeric values from a JsonValue node.
     * Returns a tuple of (Int64, Float64).
     */
    private static func extractThresholdValues(node: JsonValue): (Int64, Float64) {
        match (node.kind()) {
            case JsonKind.JsInt =>
                let intValue = node.asInt().getValue()
                (intValue, Float64(intValue))
            case JsonKind.JsFloat =>
                let floatValue = node.asFloat().getValue()
                (Int64(floatValue), floatValue)
            case JsonKind.JsString =>
                let stringValue = node.asString().getValue()
                (Int64.parse(stringValue), Float64.parse(stringValue))
            case _ => throw JsonSchemaException("A number value expected in schema: ${node.toString()}")
        }
    }

    protected func compareIntThreshold(node: JsonValue): (Ordering, Int64) {
        if (let Some(nodeIntValue) <- node.tryAsInt()) {
            let intCompareResult = nodeIntValue.compare(this.schemaThresholdInt)
            if (intCompareResult == Ordering.EQ) {
                return (Float64(nodeIntValue).compare(this.schemaThresholdFloat), nodeIntValue)
            }
            return (intCompareResult, nodeIntValue)
        }
        throw IllegalArgumentException("node is not an integer: ${node.toString()}")
    }

    protected func compareFloatThreshold(node: JsonValue): (Ordering, Float64) {
        if (let Some(nodeFloatValue) <- node.tryAsFloat()) {
            return (nodeFloatValue.compare(this.schemaThresholdFloat), nodeFloatValue)
        }
        throw IllegalArgumentException("node is not an float: ${node.toString()}")
    }

    protected func compareStringThreshold(node: JsonValue): (Ordering, Float64) {
        if (let Some(nodeStringValue) <- node.tryAsString()) {
            let nodeFloatValue = Float64.parse(nodeStringValue)
            return (nodeFloatValue.compare(this.schemaThresholdFloat), nodeFloatValue)
        }
        throw IllegalArgumentException("node is not an string convertible to float: ${node.toString()}")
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
