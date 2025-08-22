package jsonschemavalidator

import stdx.encoding.json.JsonValue
import std.collection.Set
import std.collection.HashSet
import std.collection.HashMap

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
    private let schemaDependencies: HashMap<String, JsonSchema>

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
        validate(executionContext, node, rootNode, instanceLocation, false)
    }

    protected func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath,
        walk: Bool
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        let errors: Box<HashSet<ValidationMessage>> = Box(HashSet<ValidationMessage>())

        node.tryObjectFields {
            pname: String, _ => if (let Some(schema) <- schemaDependencies.get(pname)) {
                let schemaDependenciesErrors = if (!walk) {
                    schema.validate(executionContext, node, rootNode, instanceLocation)
                } else {
                    schema.walk(executionContext, node, rootNode, instanceLocation, true)
                }

                errors.value.add(all: schemaDependenciesErrors)
            }
        }

        return errors.value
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

        for ((pname, schema) in schemaDependencies) {
            schema.walk(executionContext, node, rootNode, instanceLocation, false)
        }

        return HashSet<ValidationMessage>()
    }
    // cjlint-ignore -end !G.ITF.04
}
