package jsonschemavalidator

import stdx.encoding.json.JsonValue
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
    private let propertyDependencies: HashMap<String, ArrayList<String>>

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

        propertyDependencies = HashMap<String, ArrayList<String>>()

        // Parse schema node to extract property dependencies
        schemaNode.tryObjectFields {
            pname: String, pvalue: JsonValue => if (pvalue.isJsArray()) {
                let arrayValue = pvalue.asArray()
                let dependencies = ArrayList<String>()

                for (i in 0..arrayValue.size()) {
                    if (let Some(item) <- arrayValue.get(i)) {
                        if (let Some(stringValue) <- item.tryAsString()) {
                            dependencies.add(stringValue)
                        }
                    }
                }
                propertyDependencies.addIfAbsent(pname, dependencies)
            }
        }
    }

    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        let errors = HashSet<ValidationMessage>()

        node.tryObjectFields {
            pname: String, _ => if (let Some(dependencies) <- propertyDependencies.get(pname)) {
                for (field in dependencies) {
                    if (node.tryNestedField(field).isNone()) {
                        errors.add(
                            message()
                                .setInstanceNode(node)
                                .setProperty(pname)
                                .setInstanceLocation(instanceLocation)
                                .setFailFast(executionContext.isFailFast())
                                .setArguments([field, pname])
                                .build())
                    }
                }
            }
        }

        return errors
    }
    // cjlint-ignore -end !G.ITF.04
}
