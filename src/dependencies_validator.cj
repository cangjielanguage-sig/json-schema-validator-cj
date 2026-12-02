package jsonschemavalidator

import stdxlocal.encoding.json.JsonValue
import stdxlocal.encoding.json.JsonObject
import stdxlocal.encoding.json.JsonKind
import stdxlocal.FCMPString
import stdxlocal.StringCacheManager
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
    // schema 声明序的依赖属性名，保证 propertyDepsToString 渲染顺序确定
    private let propertyDepsOrder: ArrayList<FCMPString> = ArrayList<FCMPString>()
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
                    // （对齐上游 computeIfAbsent：依赖列表仅含数组声明值，不含键自身）
                    let pvalueArray = pvalue.asArray()
                    let depsProps: ArrayList<FCMPString> = match (propertyDeps.get(pname)) {
                        case Some(existingDeps) => existingDeps
                        case None =>
                            let props = ArrayList<FCMPString>()
                            propertyDeps.add(pname, props)
                            propertyDepsOrder.add(pname)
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

    /**
     * 渲染 Java Map#toString 风格的依赖表（如 {a=[c], b=[d]}）。
     * 对齐上游 1.5.4 DependenciesValidator：消息 arguments 取
     * propertyDeps.toString()，同一实例位置下的多条消息因此完全相同，
     * 由 Set 合并为一条；property 仅用于展示，不参与 equals。
     */
    private func propertyDepsToString(): String {
        let sb = StringBuilder("{")
        var first = true
        for (pname in propertyDepsOrder) {
            if (!first) {
                sb.append(", ")
            }
            first = false
            sb.append(pname.value)
            sb.append("=[")
            if (let Some(deps) <- propertyDeps.get(pname)) {
                var firstDep = true
                for (dep in deps) {
                    if (!firstDep) {
                        sb.append(", ")
                    }
                    firstDep = false
                    sb.append(dep.value)
                }
            }
            sb.append("]")
        }
        sb.append("}")
        return sb.toString()
    }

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
                            .setArguments([propertyDepsToString()])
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
