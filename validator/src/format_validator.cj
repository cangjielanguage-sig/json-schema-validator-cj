package jsonschemavalidator

import stdx.encoding.json.JsonValue
import stdx.encoding.json.JsonKind
import std.collection.Set
import std.collection.HashSet
import stdx.log.Logger
import stdx.log.getGlobalLogger

public class FormatValidator <: BaseFormatJsonValidator & JsonValidator {
    private static let LOGGER: Logger = getGlobalLogger()

    public static let newInstance: ValidatorFactory = {
        schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext => throw UnsupportedException(
            "Use FormatKeyword instead")
    }
    public static let validatorKeyword: ValidatorKeyword = ValidatorKeyword(
        ValidatorTypeCodeValues.FORMAT,
        newInstance
    )
    private let format: ?Format

    public init(
        schemaLocation: SchemaLocation,
        evaluationPath: JsonNodePath,
        schemaNode: JsonValue,
        parentSchema: JsonSchema,
        validationContext: ValidationContext,
        format: ?Format,
        errorMessageType: ErrorMessageType
    ) {
        this(schemaLocation, evaluationPath, schemaNode, parentSchema, validationContext, format, errorMessageType,
            validatorKeyword)
    }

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
            return JsonNodeAnnotationValue.StringValue(fmt.getName())
        }
        if (schemaNode.isJsString()) {
            return JsonNodeAnnotationValue.Value(schemaNode)
        }
        return JsonNodeAnnotationValue.Null
    }

    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
    public func validate(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        logDebug(executionContext, node, rootNode, instanceLocation)

        /*
         * Annotations must be collected even if the format is unknown according to the specification.
         */
        if (collectAnnotations(executionContext)) {
            putAnnotation(executionContext) {
                annotationBuilder => annotationBuilder
                    .setInstanceLocation(instanceLocation)
                    .setValue(getAnnotationValue())
            }
        }

        let assertionsEnabled = isAssertionsEnabled(executionContext)

        // cjlint-ignore -start !G.VAR.02
        if (let Some(fmt) <- format) {
            // cjlint-ignore -end !G.VAR.02
            try {
                return fmt.validate(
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
            } catch (e: PatternSyntaxException) {
                // String is considered valid if pattern is invalid
                LOGGER.error("Failed to apply pattern on ${instanceLocation}: Invalid RE syntax [${fmt.getName()}]")
                return HashSet<ValidationMessage>()
            }
        } else {
            return validateUnknownFormat(executionContext, node, rootNode, instanceLocation)
        }
    }

    protected func validateUnknownFormat(
        executionContext: ExecutionContext,
        node: JsonValue,
        rootNode: JsonValue,
        instanceLocation: JsonNodePath
    ): Set<ValidationMessage> {
        /*
         * Unknown formats should create an assertion if the vocab is specified
         * according to the specification.
         */
        if (createUnknownFormatAssertions(executionContext) && schemaNode.isJsString()) {
            let validationMessage = message()
                .setInstanceLocation(instanceLocation)
                .setInstanceNode(node)
                .setMessageKey("format.unknown")
                .setArguments(schemaNode.tryAsString())
                .build()
            return HashSet<ValidationMessage>(validationMessage)
        }
        return HashSet<ValidationMessage>()
    }

    protected func createUnknownFormatAssertions(executionContext: ExecutionContext): Bool {
        (isAssertionsEnabled(executionContext) && isStrict(executionContext)) || isFormatAssertionVocabularyEnabled()
    }

    protected func isStrict(executionContext: ExecutionContext): Bool {
        validationContext.getConfig().isStrict(getKeyword(), false)
    }
    // cjlint-ignore -end !G.ITF.04
    // cjlint-ignore -end !G.FUN.02
}
