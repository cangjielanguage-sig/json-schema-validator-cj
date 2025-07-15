package jsonschemavalidator

import std.collection.HashMap
import std.collection.Set
import std.collection.ArrayList
import std.collection.forEach

/**
 * ListOutputUnitFormatter.
 */
public class ListOutputUnitFormatter {
    //cjlint-ignore -start !G.FUN.01
    public static func format(root: OutputUnit, data: OutputUnitData): OutputUnit {
        // Process the list
        let valid = data.getValid()
        valid |>
            forEach {
            entry: (OutputUnitKey, Bool) =>
            let output = OutputUnit()
            let key = entry[0]
            let isValid = entry[1]
            output.setValid(isValid)
            output.setEvaluationPath(key.getEvaluationPath().toString())
            output.setSchemaLocation(key.getSchemaLocation().toString())
            output.setInstanceLocation(key.getInstanceLocation().toString())

            // Errors
            let errors = data.getErrors()
            if (let Some(errorMap) <- errors.get(key)) {
                if (!errorMap.isEmpty()) {
                    if (output.getErrors().isNone()) {
                        output.setErrors(HashMap<String, ArrayList<String>>())
                    }
                    if (let Some(outputErrors) <- output.getErrors()) {
                        errorMap |> forEach {
                            errorEntry: (String, ArrayList<String>) => outputErrors[errorEntry[0]] = errorEntry[1]
                        }
                    }
                }
            }

            // Annotations
            let annotations = data.getAnnotations()
            if (let Some(annotationsMap) <- annotations.get(key)) {
                if (!annotationsMap.isEmpty()) {
                    if (output.getAnnotations().isNone()) {
                        output.setAnnotations(HashMap<String, JsonNodeAnnotationValue>())
                    }
                    if (let Some(outputAnnotations) <- output.getAnnotations()) {
                        annotationsMap |>
                            forEach {
                            annotationEntry: (String, JsonNodeAnnotationValue) => outputAnnotations[annotationEntry[0]] = annotationEntry[1]
                        }
                    }
                }
            }

            // Dropped Annotations
            let droppedAnnotations = data.getDroppedAnnotations()
            if (let Some(droppedAnnotationsMap) <- droppedAnnotations.get(key)) {
                if (!droppedAnnotationsMap.isEmpty()) {
                    if (output.getDroppedAnnotations().isNone()) {
                        output.setDroppedAnnotations(HashMap<String, JsonNodeAnnotationValue>())
                    }
                    if (let Some(outputDroppedAnnotations) <- output.getDroppedAnnotations()) {
                        droppedAnnotationsMap |>
                            forEach {
                            droppedAnnotationEntry: (String, JsonNodeAnnotationValue) => outputDroppedAnnotations[droppedAnnotationEntry[0]] = droppedAnnotationEntry[1]
                        }
                    }
                }
            }

            root
                .getDetails()
                .getOrDefault {
                    =>
                    let details = ArrayList<OutputUnit>()
                    root.setDetails(details)
                    details
                }
                .add(output)
        }

        return root
    }

    public static func format(
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        _: ValidationContext,
        assertionMapper: (ValidationMessage) -> String
    ): OutputUnit {
        let root = OutputUnit()
        root.setValid(validationMessages.isEmpty())
        return format(root, OutputUnitData.from(validationMessages, executionContext, assertionMapper))
    }
    //cjlint-ignore -end !G.FUN.01
}
