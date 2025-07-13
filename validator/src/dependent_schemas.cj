package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap

public class DependentSchemas <: BaseJsonValidator & JsonValidator {
    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => DependentSchemas(
            ValidatorTypeCodeValues.getErrorMessageType(ValidatorTypeCodeValues.DEPENDENT_SCHEMAS),
            schemaLocation,
            evaluationPath,
            schemaNode,
            parentSchema,
            validationContext
        )
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.DEPENDENT_SCHEMAS,
        newInstance
    )
    private let schemaDependencies: HashMap<String, JsonSchema>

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

        schemaDependencies = HashMap<String, JsonSchema>()

        // Parse schema node to extract schema dependencies
        schemaNode.tryObjectFields {
            pname: String, pvalue: JsonValue => if (pvalue.isJsObject() || pvalue.isJsBool()) {
                let dependentSchema = validationContext.newSchema(
                    schemaLocation.append(pname),
                    evaluationPath.append(pname),
                    pvalue,
                    parentSchema
                )
                schemaDependencies.add(pname, dependentSchema)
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
        return validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        let errors: Box<?Set<ValidationMessage>> = Box(Option.None)

        node.tryObjectFields {
            pname: String, _ => if (let Some(schema) <- schemaDependencies.get(pname)) {
                let schemaDependenciesErrors = if (!walk) {
                    schema.validate(executionContext, node, rootNode, instanceLocation)
                } else {
                    schema.walk(executionContext, node, rootNode, instanceLocation, true)
                }

                if (!schemaDependenciesErrors.isEmpty()) {
                    if (let Some(errorSet) <- errors.value) {
                        errorSet.add(all: schemaDependenciesErrors)
                    } else {
                        errors.value = HashSet<ValidationMessage>()
                    }
                }
            }
        }

        return if (let Some(errorSet) <- errors.value && !errorSet.isEmpty()) {
            errorSet
        } else {
            HashSet<ValidationMessage>()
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
    ): Set<ValidationMessage> {
        if (shouldValidateSchema) {
            return validate(executionContext, node, rootNode, instanceLocation, true)
        }

        for ((_, schema) in schemaDependencies) {
            schema.walk(executionContext, node, rootNode, instanceLocation, false)
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
