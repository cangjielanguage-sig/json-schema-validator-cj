package jsonschemavalidator

import std.collection.ArrayList
import std.collection.forEach
import std.collection.HashMap
import std.collection.Set

/**
 * ListOutputUnitFormatter.
 */
public class ListOutputUnitFormatter {
    // cjlint-ignore -start !G.FUN.01
    // cjlint-ignore -start !G.VAR.02
    public static func format(root: OutputUnit, data: OutputUnitData): OutputUnit {
        let valid = data.getValid()
        let errors = data.getErrors()
        let annotations = data.getAnnotations()
        let droppedAnnotations = data.getDroppedAnnotations()

        // Process the list
        for (entry in valid) {
            let output = OutputUnit()
            let key = entry[0]
            output.setValid(entry[1])
            if (let Some(ep) <- key.getEvaluationPath()) {
                output.setEvaluationPath(ep.toString())
            }
            if (let Some(sl) <- key.getSchemaLocation()) {
                output.setSchemaLocation(sl.toString())
            }
            if (let Some(il) <- key.getInstanceLocation()) {
                output.setInstanceLocation(il.toString())
            }

            // Errors
            if (let Some(errorMap) <- errors.get(key) && !errorMap.isEmpty()) {
                if (output.getErrors().isNone()) {
                    output.setErrors(HashMap<String, AssertionErrorValue>())
                }
                for (e in errorMap) {
                    output.getErrors()?.add(e[0], e[1])
                }
            }

            // Annotations
            if (let Some(annotationsMap) <- annotations.get(key) && !annotationsMap.isEmpty()) {
                if (output.getAnnotations().isNone()) {
                    output.setAnnotations(HashMap<String, JsonNodeAnnotationValue>())
                }
                for (e in annotationsMap) {
                    output.getAnnotations()?.add(e[0], e[1])
                }
            }

            // Dropped Annotations
            if (let Some(droppedAnnotationsMap) <- droppedAnnotations.get(key) && !droppedAnnotationsMap.isEmpty()) {
                if (output.getDroppedAnnotations().isNone()) {
                    output.setDroppedAnnotations(HashMap<String, JsonNodeAnnotationValue>())
                }
                for (e in droppedAnnotationsMap) {
                    output.getDroppedAnnotations()?.add(e[0], e[1])
                }
            }

            if (let Some(details) <- root.getDetails()) {
                details.add(output)
            } else {
                let details = ArrayList<OutputUnit>()
                details.add(output)
                root.setDetails(details)
            }
        }

        return root
    }

    public static func format(
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        _: ValidationContext,
        assertionMapper: (ValidationMessage) -> AssertionErrorValue
    ): OutputUnit {
        let root = OutputUnit()
        root.setValid(validationMessages.isEmpty())
        return format(root, OutputUnitData.from(validationMessages, executionContext, assertionMapper))
    }
    // cjlint-ignore -end !G.VAR.02
    // cjlint-ignore -end !G.FUN.01
}
