package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.Set
import std.collection.HashSet
import std.collection.Map
import std.collection.HashMap
import std.collection.List
import std.collection.ArrayList
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class DependenciesValidator <: BaseJsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    public static let NEW_INSTANCE: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DependenciesValidator(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DEPENDENCIES),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let VALIDATOR_KEYWORD: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DEPENDENCIES,
        NEW_INSTANCE
    )
    private let propertyDeps: HashMap<FCMPString, ArrayList<FCMPString>> = HashMap<FCMPString, ArrayList<FCMPString>>()
    private let schemaDeps: HashMap<FCMPString, JsonSchema> = HashMap<FCMPString, JsonSchema>()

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

        if (schemaNode.isJsObject()) { // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let schemaObject = schemaNode.asObject()
            let fields = schemaObject.getFields()

            if (fields.isEmpty()) {
                return
            }
            for ((pname, pvalue) in fields) {
                if (pvalue.isJsArray()) {
                    // Property dependencies - array of required property names
                    let pvalueArray = pvalue.asArray()
                    let depsPropsOpt = propertyDeps.get(pname)
                    let depsProps: ArrayList<FCMPString> = if (let Some(existingDeps) <- depsPropsOpt) {
                        existingDeps.add(pname)
                        existingDeps
                    } else {
                        let props = ArrayList<FCMPString>()
                        props.add(pname)
                        propertyDeps.add(pname, props)
                        props
                    }

                    for (i in 0..pvalueArray.size()) {
                        let dependentProperty = pvalueArray[i]
                        if (let Some(propName) <- dependentProperty.tryAsString()) {
                            depsProps.add(StringCacheManager.intern(propName))
                        }
                    }
                } else if (pvalue.isJsObject() || pvalue.isJsBool()) {
                    // Schema dependencies - subschema to validate against
                    let subSchema = validationContext.newSchema(
                        schemaLocation.append(pname.value),
                        evaluationPath.append(pname.value),
                        pvalue,
                        parentSchema
                    )
                    schemaDeps.add(pname, subSchema)
                }
            }
        }

        LOGGER.debug(
            "Loaded DependenciesValidator with ${propertyDeps.size} property dependencies and ${schemaDeps.size} schema dependencies",
            [])
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (node.isJsObject()) { // // cjlint-ignore !G.FUN.01 The maximum depth of nested code blocks in a function is recommended to be no more than 4 levels.
            let nodeObject = node.asObject()
            let fields = nodeObject.getFields()

            if (fields.isEmpty()) {
                return
            }
            for ((pname, _) in fields) {
                // Check property dependencies
                let deps = propertyDeps.get(pname)
                if (let Some(dependencies) <- deps && !dependencies.isEmpty()) {
                    for (field in dependencies) {
                        if (nodeObject.get(field).isNone()) {
                            // cjlint-ignore -start !G.VAR.02
                            executionContext
                                .getValidationErrors()
                                .add(
                                    message()
                                        .setInstanceNode(node)
                                        .setProperty(pname.value)
                                        .setInstanceLocation(instanceLocation)
                                        .setFailFast(executionContext.isFailFast())
                                        .setArguments([pname.value])
                                        .build())
                            // cjlint-ignore -end !G.VAR.02
                        }
                    }
                }

                // Check schema dependencies
                let schema = schemaDeps.get(pname)
                if (let Some(schemaToValidate) <- schema) {
                    schemaToValidate.validate(executionContext, node, rootNode, instanceLocation)
                }
            }
        }
    }

    public override func preloadJsonSchema(): Unit {
        if (schemaDeps.isEmpty()) {
            return
        }
        for ((_, schema) in schemaDeps) {
            schema.initializeValidators()
        }
    }

    public override func getKeyword(): String {
        return "dependencies"
    }
}
