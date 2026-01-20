package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.forEach

public class DependentSchemas <: BaseJsonValidator & JsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DependentSchemas(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DEPENDENT_SCHEMAS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DEPENDENT_SCHEMAS,
        NEW_INSTANCE
    )
    private let schemaDependencies: HashMap<FCMPString, JsonSchema>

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

        schemaDependencies = HashMap<FCMPString, JsonSchema>()

        // Parse schema node to extract schema dependencies
        schemaNode.tryObjectFields {
            pname: FCMPString, pvalue: JsonValue => if (pvalue.isJsObject() || pvalue.isJsBool()) {
                let dependentSchema = validationContext.newSchema(
                    schemaLocation.append(pname.value),
                    evaluationPath.append(pname.value),
                    pvalue,
                    parentSchema
                )
                schemaDependencies.add(pname, dependentSchema)
            }
        }
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (let Some(object) <- node.tryAsObject()) {
            for (pname in object.getFields().keys()) {
                if (let Some(schema) <- schemaDependencies.get(pname)) {
                    if (!walk) {
                        schema.validate(executionContext, node, rootNode, instanceLocation)
                    } else {
                        schema.walk(executionContext, node, rootNode, instanceLocation, true)
                    }
                }
            }
        }
    }

    public func preloadJsonSchema(): Unit {
        preloadJsonSchemas(schemaDependencies.values())
    }

    public func walk(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        shouldValidateSchema: Bool
    ): Unit {
        if (shouldValidateSchema) {
            validate(executionContext, node, rootNode, instanceLocation, true)
        } else {
            for ((pname, schema) in schemaDependencies) {
                schema.walk(executionContext, node, rootNode, instanceLocation, false)
            }
        }
    }
}
