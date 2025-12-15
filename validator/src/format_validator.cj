package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet

public class FormatValidator <: BaseFormatJsonValidator & JsonValidator {
    public static var validateCounter: Int64 = 0
    private let format: ?Format

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: JsonSchema,
        validationContext: ValidationContext,
        format: ?Format,
        errorMessageType: ErrorMessageType,
        keyword: ?Keyword
    ) {
        super(schemaLocation, evaluationPath, schemaNode, parentSchema, errorMessageType, keyword, validationContext)
        this.format = format
    }

    /**
     * Gets the annotation value.
     *
     * @return the annotation value
     */
    protected func getAnnotationValue(): JsonNodeAnnotationValue {
        if (let Some(fmt) <- format) {
            return JsonNodeAnnotationValue.ValueOfString(fmt.getName())
        }
        if (schemaNode.isJsString()) {
            return JsonNodeAnnotationValue.ValueOfString(schemaNode.asString().getValue())
        }
        return JsonNodeAnnotationValue.Null
    }

    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        validateCounter = validateCounter + 1
        logDebug(executionContext, node, rootNode, instanceLocation)

        /*
         * Annotations must be collected even if the format is unknown according to the specification.
         */
        if (collectAnnotations(executionContext)) {
            let annotation = getAnnotationValue()
            match (annotation) {
                case JsonNodeAnnotationValue.Null => ()
                case _ => putAnnotation(executionContext) {
                    annotationBuilder => annotationBuilder.setInstanceLocation(instanceLocation).setValue(annotation)
                }
            }
        }

        let assertionsEnabled = isAssertionsEnabled(executionContext)

        // cjlint-ignore -start !G.VAR.02
        if (let Some(fmt) <- format) {
            // cjlint-ignore -end !G.VAR.02
            fmt.validate(
                executionContext,
                validationContext,
                node,
                rootNode,
                instanceLocation,
                assertionsEnabled,
                this
            ) {
                => message()
                    .setInstanceNode(node)
                    .setInstanceLocation(instanceLocation)
                    .setMessageKey(fmt.getMessageKey())
                    .setFailFast(executionContext.isFailFast())
            }
        } else {
            validateUnknownFormat(executionContext, node, rootNode, instanceLocation)
        }
    }

    protected func validateUnknownFormat(
        executionContext: ExecutionContext,
        node: JsonValue,
        _: JsonValue,
        instanceLocation: JsonNodePath
    ): Unit {
        /*
         * Unknown formats should create an assertion if the vocab is specified
         * according to the specification.
         */
        if (createUnknownFormatAssertions(executionContext) && schemaNode.isJsString()) {
            executionContext
                .getValidationErrors()
                .add(
                    message()
                        .setInstanceLocation(instanceLocation)
                        .setInstanceNode(node)
                        .setMessageKey("format.unknown")
                        .setArguments(schemaNode.tryAsString())
                        .build())
        }
    }

    protected func createUnknownFormatAssertions(executionContext: ExecutionContext): Bool {
        // Disable linter issue G.EXP.03: "Right operand '...' include side effect"
        // Splitting && operation to two "if" opeartions reduces code readability.
        (isAssertionsEnabled(executionContext) && isStrict(executionContext)) || isFormatAssertionVocabularyEnabled() // cjlint-ignore !G.EXP.03
    }

    protected func isStrict(_: ExecutionContext): Bool {
        validationContext.getConfig().isStrict(getKeyword(), false)
    }
}
