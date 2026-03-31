package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonObject
import stdx.encoding.json.JsonKind
import stdx.FCMPString
import stdx.StringCacheManager
import std.collection.HashMap
import std.collection.ArrayList

public class DependenciesValidator <: BaseJsonValidator {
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
    private var hasPropertyDeps: Bool = false
    private var hasSchemaDeps: Bool = false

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
                        schemaLocation.append(pname),
                        evaluationPath.append(pname),
                        pvalue,
                        parentSchema
                    )
                    schemaDeps.add(pname, subSchema)
                }
            }
        }

        hasPropertyDeps = !propertyDeps.isEmpty()
        hasSchemaDeps = !schemaDeps.isEmpty()
    }

    // cjlint-ignore -start !G.FUN.01
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        logDebug(executionContext, node, rootNode, instanceLocation)

        if (!hasPropertyDeps && !hasSchemaDeps) {
            return
        }
        if (!node.isJsObject()) {
            return
        }
        let nodeObject = node.asObject()
        let fields = nodeObject.getFields()
        if (fields.isEmpty()) {
            return
        }

        if (hasPropertyDeps && hasSchemaDeps) {
            for ((pname, _) in fields) {
                if (let Some(dependencies) <- propertyDeps.get(pname)) {
                    validatePropertyDeps(executionContext, node, nodeObject, instanceLocation, pname, dependencies)
                }
                if (let Some(schemaToValidate) <- schemaDeps.get(pname)) {
                    schemaToValidate.validate(executionContext, node, rootNode, instanceLocation)
                }
            }
        } else if (hasPropertyDeps) {
            for ((pname, _) in fields) {
                if (let Some(dependencies) <- propertyDeps.get(pname)) {
                    validatePropertyDeps(executionContext, node, nodeObject, instanceLocation, pname, dependencies)
                }
            }
        } else {
            for ((pname, _) in fields) {
                if (let Some(schemaToValidate) <- schemaDeps.get(pname)) {
                    schemaToValidate.validate(executionContext, node, rootNode, instanceLocation)
                }
            }
        }
    }
    // cjlint-ignore -end !G.FUN.01

    private func validatePropertyDeps(
        executionContext: ExecutionContext,
        node: JsonValue,
        nodeObject: JsonObject,
        instanceLocation: JsonNodePath,
        pname: FCMPString,
        dependencies: ArrayList<FCMPString>
    ): Unit {
        for (field in dependencies) {
            if (nodeObject.get(field).isNone()) {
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
