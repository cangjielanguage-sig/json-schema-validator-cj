package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.math.numeric.Decimal

public class MultipleOfValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => MultipleOfValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.MULTIPLE_OF),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.MULTIPLE_OF,
        newInstance
    )

    private static let DECIMAL_ZERO = Decimal(0)
    private static let DECIMAL_ONE = Decimal(1)
    private static let PRECISION = 16
    private let divisor: Option<Decimal>

    // cjlint-ignore -start !G.FUN.02
    /**
     * @throw JsonSchemaException
     */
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
        this.divisor = getDecimalFromJsonValue(schemaNode, validationContext, false, false)
    }
    // cjlint-ignore -end !G.FUN.02

    // cjlint-ignore -start !G.FUN.02
    public override func validate(executionContext: ExecutionContext, node: JsonValue, rootNode: JsonValue,
        instanceLocation: JsonNodePath): Set<ValidationMessage> {
        if (let Some(_divisor) <- divisor && let Some(dividend) <- getDecimalFromJsonValue(node, this.validationContext,
            true, true)) {
            let (div, reminder) = dividend
                .divWithPrecision(DECIMAL_ONE, PRECISION)
                .divAndMod(_divisor.divWithPrecision(DECIMAL_ONE, PRECISION))
            if (reminder != DECIMAL_ZERO) {
                return HashSet<ValidationMessage>(
                    [message()
                        .setInstanceNode(node)
                        .setInstanceLocation(instanceLocation)
                        .setFailFast(executionContext.isFailFast())
                        .setArguments([_divisor])
                        .build()])
            }
        }
        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.FUN.02

    /**
     * Gets the divisor to use.
     *
     * @param schemaNode the schema node
     * @return the divisor or null if the input is not correct
     */
    protected static func getDecimalFromJsonValue(schemaNode: JsonValue, validationContext: ValidationContext,
        allowTypeLoose: Bool, allowZeroValue: Bool): Option<Decimal> {
        return match (schemaNode.kind()) {
            case JsonKind.JsInt =>
                let _divisor: Int64 = schemaNode.asInt().getValue()
                if (allowZeroValue || _divisor != 0) {
                    Decimal(_divisor)
                } else {
                    Option.None
                }
            case JsonKind.JsFloat =>
                let _divisor: Float64 = schemaNode.asFloat().getValue()
                if (allowZeroValue || _divisor != 0.0) {
                    Decimal(_divisor)
                } else {
                    Option.None
                }

            case JsonKind.JsString =>
                if (allowTypeLoose && validationContext.getConfig().isTypeLoose()) {
                    try {
                        let _divisor: Decimal = Decimal.parse(schemaNode.asString().getValue())
                        if (allowZeroValue || _divisor != DECIMAL_ZERO) {
                            _divisor
                        } else {
                            Option<Decimal>.None
                        }
                    } catch (e: IllegalArgumentException) {
                        Option<Decimal>.None
                    }
                } else {
                    Option<Decimal>.None
                }
            case _ => Option<Decimal>.None
        }
    }
}
