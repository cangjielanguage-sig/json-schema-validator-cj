package jsonschemavalidator

import std.collection.ArrayList
import std.collection.forEach
import std.collection.HashMap
import std.collection.List
import std.collection.Set
import std.collection.TreeMap

/**
 * Output Unit Data.
 */
public class OutputUnitData {
    private let valid = HashMap<OutputUnitKey, Bool>()
    private let errors = HashMap<OutputUnitKey, HashMap<String, AssertionErrorValue>>()
    private let annotations = HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>()
    private let droppedAnnotations = HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>()

    public func getValid(): HashMap<OutputUnitKey, Bool> {
        valid
    }

    public func getErrors(): HashMap<OutputUnitKey, HashMap<String, AssertionErrorValue>> {
        errors
    }

    public func getAnnotations(): HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>> {
        annotations
    }

    public func getDroppedAnnotations(): HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>> {
        droppedAnnotations
    }

    public static func formatAssertion(validationMessage: ValidationMessage): AssertionErrorValue {
        formatMessage(validationMessage.getMessage())
    }

    public static func formatMessage(message: String): AssertionErrorValue {
        let index = message.indexOf(':')
        if (let Some(idx) <- index) {
            let length = message.size
            var currentIndex = idx
            while (currentIndex + 1 < length) {
                if (message[currentIndex + 1] == b' ') {
                    currentIndex += 1
                } else {
                    break
                }
            }
            AsString(message[currentIndex + 1..])
        } else {
            AsString(message)
        }
    }

    // cjlint-ignore -start !G.FUN.01
    /**
     * @throws Exception when required fields of ValidationMessage are missing or when schema location is invalid
     */
    public static func from(
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        assertionMapper: (ValidationMessage) -> AssertionErrorValue
    ): OutputUnitData {
        let data = OutputUnitData()

        let valid = data.valid
        // cjlint-ignore -start !G.VAR.02
        let errors = data.errors
        let annotations = data.annotations
        let droppedAnnotations = data.droppedAnnotations
        // cjlint-ignore -end !G.VAR.02

        for (assertion in validationMessages) {
            let assertionSchemaLocation = SchemaLocation(
                assertion.getSchemaLocation()?.getAbsoluteIri() ?? throw Exception("schema location is required"),
                assertion.getSchemaLocation()?.getJsonPointer().parent() ?? throw Exception("json pointer is required")
            )
            let key = OutputUnitKey(
                assertion.getEvaluationPath()?.parent(),
                assertionSchemaLocation,
                assertion.getInstanceLocation()
            )
            valid[key] = false
            let errorMap = errors.get(key).getOrDefault {HashMap<String, AssertionErrorValue>()}
            if (let Some(assertionType) <- assertion.getType()) {
                if (let Some(value) <- errorMap.get(assertionType)) {
                    match (value) {
                        case AsList(value) => value.add(assertionMapper(assertion))
                        case _ =>
                            let values = ArrayList<AssertionErrorValue>()
                            values.add(value)
                            values.add(assertionMapper(assertion))
                            errorMap[assertionType] = AsList(values)
                    }
                } else {
                    errorMap[assertionType] = assertionMapper(assertion)
                }
            }
            errors[key] = errorMap
        }

        // Process annotations from execution context
        for (annotationsList in executionContext.getAnnotations().asMap().values()) {
            for (annotation in annotationsList) {
                if (executionContext.getExecutionConfig().getAnnotationCollectionFilter()(annotation.getKeyword())) {
                    let annotationSchemaLocation = SchemaLocation(annotation.getSchemaLocation().getAbsoluteIri(),
                        annotation.getSchemaLocation().getJsonPointer().parent())

                    let key = OutputUnitKey(
                        annotation.getEvaluationPath().parent(),
                        annotationSchemaLocation,
                        annotation.getInstanceLocation()
                    )
                    let validResult = executionContext
                        .getResults()
                        .isValid(
                            annotation.getInstanceLocation(),
                            annotation.getEvaluationPath()
                        )
                    valid[key] = validResult

                    if (validResult) {
                        // annotations
                        let annotationMap = annotations
                            .get(key)
                            .getOrDefault {=> HashMap<String, JsonNodeAnnotationValue>()}
                        annotations[key] = annotationMap
                        annotationMap[annotation.getKeyword()] = annotation.getValue()
                    } else {
                        // dropped annotations
                        let droppedAnnotationMap = droppedAnnotations
                            .get(key)
                            .getOrDefault {=> HashMap<String, JsonNodeAnnotationValue>()}
                        droppedAnnotations[key] = droppedAnnotationMap
                        droppedAnnotationMap[annotation.getKeyword()] = annotation.getValue()
                    }
                }
            }
        }

        data
    }
    // cjlint-ignore -end !G.FUN.01
}
