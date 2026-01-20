package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import stdx.FCMPString
import stdx.StringCacheManager

public class DiscriminatorValidator <: BaseJsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DiscriminatorValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DISCRIMINATOR),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DISCRIMINATOR,
        NEW_INSTANCE
    )

    private let propertyName: String
    private let mapping: Map<String, String>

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

        var foundPropertyName = String.empty
        let foundMapping = HashMap<String, String>()

        if (schemaNode.isJsObject()) {
            let discriminator = schemaNode.asObject()

            // Extract propertyName
            if (let Some(pn) <- discriminator.get(StringCacheManager.intern("propertyName")) && let Some(p) <- pn.tryAsString()) {
                foundPropertyName = p
            }

            // Extract mapping
            discriminator.get(StringCacheManager.intern("mapping"))?.tryObjectFields {
                fieldName: FCMPString, value: JsonValue => if (let Some(valueStr) <- value.tryAsString()) {
                    foundMapping.add(fieldName.value, valueStr)
                }
            }
        }

        this.propertyName = foundPropertyName
        this.mapping = foundMapping
    }

    public func validate(_: ExecutionContext, _: JsonValue, _: JsonValue, _: JsonNodePath): Unit {
        // Discriminator validation is typically handled by the containing schema
        // This validator mainly provides access to the discriminator configuration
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
}
