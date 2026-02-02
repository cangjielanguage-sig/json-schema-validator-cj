package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap
import std.collection.ArrayList

public class DependentRequired <: BaseJsonValidator & JsonValidator {
    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DependentRequired(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DEPENDENT_REQUIRED),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DEPENDENT_REQUIRED,
        NEW_INSTANCE
    )
    private let propertyDependencies: HashMap<FCMPString, ArrayList<FCMPString>>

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

        propertyDependencies = HashMap<FCMPString, ArrayList<FCMPString>>()

        // Parse schema node to extract property dependencies
        schemaNode.tryObjectFields {
            pname: FCMPString, pvalue: JsonValue => if (pvalue.isJsArray()) {
                let arrayValue = pvalue.asArray()
                let dependencies = ArrayList<FCMPString>()

                for (i in 0..arrayValue.size()) {
                    if (let Some(item) <- arrayValue.get(i)) {
                        if (let Some(stringValue) <- item.tryAsString()) {
                            dependencies.add(StringCacheManager.intern(stringValue))
                        }
                    }
                }
                propertyDependencies.addIfAbsent(pname, dependencies)
            }
        }
    }

    public func validateNode(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        node.tryObjectFields {
            pname: FCMPString, _ => if (let Some(dependencies) <- propertyDependencies.get(pname)) {
                for (field in dependencies) {
                    if (node.tryNestedField(field).isNone()) {
                        executionContext
                            .getValidationErrors()
                            .add(
                                message()
                                    .setInstanceNode(node)
                                    .setProperty(pname.value)
                                    .setInstanceLocation(instanceLocation)
                                    .setFailFast(executionContext.isFailFast())
                                    .setArguments([field.value, pname.value])
                                    .build())
                    }
                }
            }
        }
    }
}
