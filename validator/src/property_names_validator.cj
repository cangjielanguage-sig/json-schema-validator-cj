package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.regex.Regex
import std.regex.RegexFlag
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString

public class PropertyNamesValidator <: BaseJsonValidator {
    public static var validateCounter: Int64 = 0
    private let innerSchema: JsonSchema

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation: SchemaLocation, evaluationPath: JsonNodePath, schemaNode: JsonValue, parentSchema: ?JsonSchema, 
            validationContext: ValidationContext => PropertyNamesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.PROPERTY_NAMES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }

    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.PROPERTY_NAMES,
        NEW_INSTANCE
    )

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

        innerSchema = validationContext.newSchema(schemaLocation, evaluationPath, schemaNode, parentSchema)
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)

        node.tryObjectFields {
            pname: String, _ =>
                let pnameText = JsonString(pname)
                let newContext = executionContext.copy()
                innerSchema.validate(newContext, pnameText, node, instanceLocation.append(pname))
                executionContext.restoreState(newContext)
                let schemaErrors = newContext.getValidationErrors()
                if (!schemaErrors.isEmpty()) {
                    for (schemaError in schemaErrors) {
                        let path = match (schemaError.getInstanceLocation()) {
                            case Option<JsonNodePath>.Some(p) => p.toString()
                            case _ => String.empty
                        }
                        var msg = schemaError.getMessage()

                        if (path != String.empty && msg.startsWith(path)) {
                            msg = msg[path.size..]
                            let pattern = Regex("^:\\s*", [RegexFlag.Unicode, RegexFlag.MultiLine])
                            msg = pattern.replace(msg, String.empty)
                        }

                        executionContext
                            .getValidationErrors()
                            .add(
                                message()
                                    .setProperty(pname)
                                    .setInstanceNode(node)
                                    .setInstanceLocation(instanceLocation)
                                    .setFailFast(executionContext.isFailFast())
                                    .setArguments([pname, msg])
                                    .build())
                    }
                }
        }
    }

    public override func preloadJsonSchema(): Unit {
        innerSchema.initializeValidators()
    }
}
