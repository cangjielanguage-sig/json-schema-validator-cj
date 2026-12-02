package jsonschemavalidator

import std.collection.ArrayList
import std.collection.forEach
import std.collection.HashMap
import std.collection.Set

/**
 * ListOutputUnitFormatter.
 */
public class ListOutputUnitFormatter {
    public static func format(root: OutputUnit, data: OutputUnitData): OutputUnit {
        let valid = data.getValid()
        // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
        // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/85 // cjlint-ignore !G.OTH.03 documentation link
        // Cangjie: cjlint generates misleading warning for the variable before the for loop
        let errors = data.getErrors() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
        let annotations = data.getAnnotations() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
        let droppedAnnotations = data.getDroppedAnnotations() // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.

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

            handleErrors(key, errors, output)
            handleAnnotations(key, annotations, output)
            handleDroppedAnnotations(key, droppedAnnotations, output)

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

    private static func handleErrors(key: OutputUnitKey,
        errors: HashMap<OutputUnitKey, HashMap<String, AssertionErrorValue>>, output: OutputUnit): Unit {
        if (let Some(errorMap) <- errors.get(key) && !errorMap.isEmpty()) {
            if (output.getErrors().isNone()) {
                output.setErrors(HashMap<String, AssertionErrorValue>())
            }
            // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
            // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/87 // cjlint-ignore !G.OTH.03 documentation link
            // Cangjie: cjlint generates misleading warning for the variable inside for loop for collection
            for (e in errorMap) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
                output.getErrors()?.add(e[0], e[1])
            }
        }
    }

    private static func handleAnnotations(key: OutputUnitKey,
        annotations: HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>, output: OutputUnit): Unit {
        if (let Some(annotationsMap) <- annotations.get(key) && !annotationsMap.isEmpty()) {
            if (output.getAnnotations().isNone()) {
                output.setAnnotations(HashMap<String, JsonNodeAnnotationValue>())
            }
            // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
            // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/87 // cjlint-ignore !G.OTH.03 documentation link
            // Cangjie: cjlint generates misleading warning for the variable inside for loop for collection
            for (e in annotationsMap) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
                output.getAnnotations()?.add(e[0], e[1])
            }
        }
    }

    private static func handleDroppedAnnotations(key: OutputUnitKey,
        droppedAnnotations: HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>, output: OutputUnit): Unit {
        if (let Some(droppedAnnotationsMap) <- droppedAnnotations.get(key) && !droppedAnnotationsMap.isEmpty()) {
            if (output.getDroppedAnnotations().isNone()) {
                output.setDroppedAnnotations(HashMap<String, JsonNodeAnnotationValue>())
            }
            // TODO: Remove cjling-ignore after fixing the Cangjie compiler issue
            // https://gitcode.com/Cangjie-TPC/json-schema-validator-cj/issues/87 // cjlint-ignore !G.OTH.03 documentation link
            // Cangjie: cjlint generates misleading warning for the variable inside for loop for collection
            for (e in droppedAnnotationsMap) { // cjlint-ignore !G.VAR.02 Prefer variable to follow the principle of minimizing scope.
                output.getDroppedAnnotations()?.add(e[0], e[1])
            }
        }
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
}
