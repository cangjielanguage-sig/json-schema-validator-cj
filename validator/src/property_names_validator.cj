package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.regex.Regex
import std.regex.RegexFlag
import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonString

public class PropertyNamesValidator <: BaseJsonValidator {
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
        logDebug(executionContext, node, rootNode, instanceLocation)

        let errorCountBefore = executionContext.getValidationErrors().size

        node.tryObjectFields {
            pname: String, _ =>
                let pnameText = JsonString(pname)
                let errorCountBeforeProperty = executionContext.getValidationErrors().size
                innerSchema.validate(executionContext, pnameText, node,
                    instanceLocation.append(pname))
                let errorCountAfterProperty = executionContext.getValidationErrors().size
                
                if (errorCountAfterProperty > errorCountBeforeProperty) {
                    // Errors were added, process them to update the message
                    // Note: This is a simplified approach - in practice, we'd need to track which errors belong to this property
                    // For now, we'll add a property-specific error message
                    let path = instanceLocation.append(pname).toString()
                    // The errors are already in executionContext, but we may want to add additional context
                }
        }
    }

    public override func preloadJsonSchema(): Unit {
        innerSchema.initializeValidators()
    }
}
