package jsonschemavalidator

import std.collection.ArrayList
import std.collection.ArrayDeque
import std.collection.List
import std.collection.HashMap
import std.collection.HashSet
import std.collection.Set
import std.collection.forEach

/**
 * HierarchicalOutputUnitFormatter.
 */
public class HierarchicalOutputUnitFormatter {
    //cjlint-ignore -start !G.FUN.01
    public static func format(root: OutputUnit, data: OutputUnitData, rootPath: JsonNodePath): OutputUnit {
        let valid = data.getValid()
        let errors = data.getErrors()
        let annotations = data.getAnnotations()
        let droppedAnnotations = data.getDroppedAnnotations()

        // Evaluation path to output unit
        let index: HashMap<JsonNodePath, HashMap<JsonNodePath, OutputUnit>> = HashMap<JsonNodePath, HashMap<JsonNodePath,
                OutputUnit>>()
        let r: HashMap<JsonNodePath, OutputUnit> = HashMap<JsonNodePath, OutputUnit>()
        r[rootPath] = root
        index[rootPath] = r

        // Get all the evaluation paths with data
        // This is a map of evaluation path to instance location
        let keys: HashMap<JsonNodePath, HashSet<JsonNodePath>> = HashMap<JsonNodePath, HashSet<JsonNodePath>>()

        // Collect instance locations
        errors |>
            forEach {
            entry: (OutputUnitKey, HashMap<String, ArrayList<String>>) => collectInstanceLocations(entry[0], keys)
        }
        annotations |>
            forEach {e: (OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>) => collectInstanceLocations(e[0], keys)}
        droppedAnnotations |>
            forEach {e: (OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>) => collectInstanceLocations(e[0], keys)}

        // Build index for all keys
        errors |> forEach {e: (OutputUnitKey, HashMap<String, ArrayList<String>>) => buildIndex(e[0], index, keys, root)}
        annotations |>
            forEach {e: (OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>) => buildIndex(e[0], index, keys, root)}
        droppedAnnotations |>
            forEach {e: (OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>) => buildIndex(e[0], index, keys, root)}

        // Process all the data
        errors |>
            forEach {
            entry: (OutputUnitKey, HashMap<String, ArrayList<String>>) =>
            let key = entry[0]
            let errorMap = entry[1]
            if (let Some(evaluationPath) <- key.getEvaluationPath() && let Some(instanceLocation) <- key
                .getInstanceLocation()) {
                if (let Some(v1) <- index.get(evaluationPath) && let Some(unit) <- v1.get(instanceLocation)) {
                    unit.setInstanceLocation(instanceLocation.toString())
                    unit.setSchemaLocation(key.getSchemaLocation()?.toString() ?? "")
                    unit.setValid(false)
                    unit.setErrors(errorMap)
                }
            }
        }

        processAnnotationMap(annotations, index, valid) {
            unit, annotationData => unit.setAnnotations(annotationData)
        }

        processAnnotationMap(droppedAnnotations, index, valid) {
            unit, annotationData => unit.setDroppedAnnotations(annotationData)
        }

        return root
    }

    private static func collectInstanceLocations(key: OutputUnitKey, keys: HashMap<JsonNodePath, HashSet<JsonNodePath>>): Unit {
        let evaluationPath = key.getEvaluationPath()
        let instanceLocation = key.getInstanceLocation()
        if (let Some(evaluationPath) <- evaluationPath && let Some(instanceLocation) <- instanceLocation) {
            let existing = keys.get(evaluationPath).getOrDefault {=> HashSet<JsonNodePath>()}
            existing.add(instanceLocation)
            keys[evaluationPath] = existing
        }
    }

    public static func format(
        jsonSchema: JsonSchema,
        validationMessages: Set<ValidationMessage>,
        executionContext: ExecutionContext,
        validationContext: ValidationContext,
        assertionMapper: (ValidationMessage) -> String
    ): OutputUnit {
        let root = OutputUnit()
        root.setValid(validationMessages.isEmpty())
        root.setInstanceLocation(validationContext.getConfig().getPathType().getRoot())
        root.setEvaluationPath(validationContext.getConfig().getPathType().getRoot())
        root.setSchemaLocation(jsonSchema.getSchemaLocation().toString())

        let data = OutputUnitData.from(validationMessages, executionContext, assertionMapper)

        return format(root, data, JsonNodePath.root(validationContext.getConfig().getPathType()))
    }

    private static func processAnnotationMap(
        annotationMap: HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>,
        index: HashMap<JsonNodePath, HashMap<JsonNodePath, OutputUnit>>,
        valid: HashMap<OutputUnitKey, Bool>,
        setter: (OutputUnit, HashMap<String, JsonNodeAnnotationValue>) -> Unit
    ): Unit {
        annotationMap |>
            forEach {
            entry: (OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>) =>
            let key = entry[0]
            let annotationData = entry[1]
            if (let Some(evaluationPath) <- key.getEvaluationPath() && let Some(instanceLocation) <- key
                .getInstanceLocation()) {
                if (let Some(v1) <- index.get(evaluationPath) && let Some(unit) <- v1.get(instanceLocation)) {
                    let instanceLocationStr = instanceLocation.toString()
                    let schemaLocationStr = key.getSchemaLocation()?.toString() ?? ""

                    if (let Some(existingInstanceLocation) <- unit.getInstanceLocation()) {
                        if (existingInstanceLocation != instanceLocationStr) {
                            throw IllegalArgumentException("Instance location mismatch")
                        }
                    }
                    if (let Some(existingSchemaLocation) <- unit.getSchemaLocation()) {
                        if (existingSchemaLocation != schemaLocationStr) {
                            throw IllegalArgumentException("Schema location mismatch")
                        }
                    }

                    unit.setInstanceLocation(instanceLocationStr)
                    unit.setSchemaLocation(schemaLocationStr)
                    setter(unit, annotationData)
                    unit.setValid(valid.get(key).getOrDefault {=> false})
                }
            }
        }
    }

    /**
     * Builds in the index of evaluation path to output units to be populated later
     * and modify the root to add the appropriate children.
     *
     * @param key   the current key to process
     * @param index contains all the mappings from evaluation path to output units
     * @param keys  that contain all the evaluation paths with instance data
     * @param root  the root output unit
     */
    protected static func buildIndex(
        key: OutputUnitKey,
        index: HashMap<JsonNodePath, HashMap<JsonNodePath, OutputUnit>>,
        keys: HashMap<JsonNodePath, HashSet<JsonNodePath>>,
        root: OutputUnit
    ): Unit {
        if (let Some(evaluationPath) <- key.getEvaluationPath()) {
            if (index.get(evaluationPath).isSome()) {
                return
            }
        } else {
            // If evaluationPath is None, we can't process this key
            return
        }

        // Ensure the path is created
        var path: ?JsonNodePath = key.getEvaluationPath()
        let stack: ArrayDeque<JsonNodePath> = ArrayDeque<JsonNodePath>()

        while (let Some(currentPath) <- path && currentPath.size() > 0) {
            stack.addFirst(currentPath)
            path = currentPath.parent()
        }

        var parent = root
        while (!stack.isEmpty()) {
            if (let Some(current) <- stack.removeFirst()) {
                // If index doesn't contain this path but keys does, create children
                if (index.get(current).isNone()) {
                    if (let Some(instanceLocations) <- keys.get(current)) {
                        // the index doesn't contain this path but this is a path with data
                        for (instanceLocation in instanceLocations) {
                            let child = OutputUnit()
                            child.setValid(true)
                            child.setEvaluationPath(current.toString())
                            child.setInstanceLocation(instanceLocation.toString())

                            let currentMap = index.get(current).getOrDefault() {HashMap<JsonNodePath, OutputUnit>()}
                            currentMap[instanceLocation] = child
                            index[current] = currentMap

                            if (let Some(details) <- parent.getDetails()) {
                                details.add(child)
                            } else {
                                let newDetails = ArrayList<OutputUnit>()
                                newDetails.add(child)
                                parent.setDetails(newDetails)
                            }
                        }
                    }
                }

                // If exists in the index this is the new parent
                // Otherwise this is an evaluation path with no data and hence should be skipped
                // InstanceLocation to OutputUnit
                if (let Some(resultMap) <- index.get(current)) {
                    for ((instanceLoc, unit) in resultMap) {
                        if (let Some(instanceLocation) <- key.getInstanceLocation()) {
                            if (instanceLocation.startsWith(instanceLoc)) {
                                parent = unit
                                break
                            }
                        }
                    }
                }
            }
        }
    }
    //cjlint-ignore -end !G.FUN.01
}
