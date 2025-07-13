package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap

public class DiscriminatorValidator <: BaseJsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DiscriminatorValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DISCRIMINATOR),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DISCRIMINATOR,
        newInstance
    )

    private let propertyName: String
    private let mapping: Map<String, String>

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.FUN.01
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

        var foundPropertyName = ""
        let foundMapping = HashMap<String, String>()

        if (schemaNode.isJsObject()) {
            let discriminator = schemaNode.asObject()

            // Extract propertyName
            if (let Some(pn) <- discriminator.get("propertyName") && let Some(p) <- pn.tryAsString()) {
                foundPropertyName = p
            }

            // Extract mapping
            discriminator
                .get("mapping")?
                .tryObjectFields {
                    fieldName: String, value: JsonValue => if (let Some(valueStr) <- value.tryAsString()) {
                        foundMapping.add(fieldName, valueStr)
                    }
                }
        }

        this.propertyName = foundPropertyName
        this.mapping = foundMapping
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        // Discriminator validation is typically handled by the containing schema
        // This validator mainly provides access to the discriminator configuration
        HashSet<ValidationMessage>()
    }

    /**
     * Gets the property name of the discriminator.
     *
     * @return the property name
     */
    public func getPropertyName(): String {
        propertyName
    }

    /**
     * Gets the mapping to map the property name value to the schema name.
     *
     * @return the discriminator mappings
     */
    public func getMapping(): Map<String, String> {
        mapping
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.01
    // cjlint-ignore -end !G.FUN.02
}
