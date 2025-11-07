package jsonschemavalidator

import std.collection.ArrayList
import std.collection.ArrayDeque
import std.collection.HashMap
import std.collection.HashSet
import std.collection.Set

/**
 * HierarchicalOutputUnitFormatter.
 */
public class HierarchicalOutputUnitFormatter {
    /**
     * @throws IllegalArgumentException if output unit state conflicts (duplicate instance/schema locations)
     */
    public static func format( // cjlint-ignore !G.FUN.01 The function is recommended to have no more than 50 lines of code.
        root: OutputUnit, data: OutputUnitData, rootPath: JsonNodePath): OutputUnit {
        let valid = data.getValid()
        let errors = data.getErrors()
        let annotations = data.getAnnotations()
        let droppedAnnotations = data.getDroppedAnnotations()

        // Evaluation path to output unit
        let index = HashMap<JsonNodePath, HashMap<JsonNodePath, OutputUnit>>()
        let r = HashMap<JsonNodePath, OutputUnit>()
        r[rootPath] = root
        index[rootPath] = r

        // Get all the evaluation paths with data
        // This is a map of evaluation path to instance location
        let keys = HashMap<JsonNodePath, HashSet<JsonNodePath>>()

        if (!errors.isEmpty()) {
            for ((key, _) in errors) {
                collectInstanceLocations(key, keys)
            }
        }
        if (!annotations.isEmpty()) {
            for ((key, _) in annotations) {
                collectInstanceLocations(key, keys)
            }
        }
        if (!droppedAnnotations.isEmpty()) {
            for ((key, _) in droppedAnnotations) {
                collectInstanceLocations(key, keys)
            }
        }

        // Build index for all keys
        if (!errors.isEmpty()) {
            for ((key, _) in errors) {
                buildIndex(key, index, keys, root)
            }
        }
        if (!annotations.isEmpty()) {
            for ((key, _) in annotations) {
                buildIndex(key, index, keys, root)
            }
        }
        if (!droppedAnnotations.isEmpty()) {
            for ((key, _) in droppedAnnotations) {
                buildIndex(key, index, keys, root)
            }
        }

        // Process all the data
        // cjlint-ignore -start !G.VAR.02
        if (!errors.isEmpty()) {
            for ((key, errorValue) in errors) {
                if (let Some(evaluationPath) <- key.getEvaluationPath() && let Some(instanceLocation) <- key
                    .getInstanceLocation()) {
                    if (let Some(v1) <- index.get(evaluationPath) && let Some(unit) <- v1.get(instanceLocation)) {
                        // cjlint-ignore -end !G.VAR.02
                        unit.setInstanceLocation(key.getInstanceLocation()?.toString())
                        unit.setSchemaLocation(key.getSchemaLocation()?.toString())
                        unit.setValid(false)
                        unit.setErrors(errorValue)
                    }
                }
            }
        }

        handleAnnotations(annotations, index, valid)
        handleDroppedAnnotations(droppedAnnotations, index, valid)

        return root
    }

    /**
     * @throws IllegalArgumentException if output unit state conflicts (duplicate instance/schema locations)
     */
    private static func handleAnnotations(annotations: HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>,
        index: HashMap<JsonNodePath, HashMap<JsonNodePath, OutputUnit>>, valid: HashMap<OutputUnitKey, Bool>): Unit {
        if (annotations.isEmpty()) {
            return
        }
        for ((key, annotationValue) in annotations) {
            if (let Some(evaluationPath) <- key.getEvaluationPath() && let Some(instanceLocation) <- key
                .getInstanceLocation()) {
                if (let Some(v1) <- index.get(evaluationPath) && let Some(unit) <- v1.get(instanceLocation)) {
                    let instanceLocationStr = instanceLocation.toString()
                    let schemaLocationStr = key.getSchemaLocation()?.toString()

                    if (unit.getInstanceLocation().isSome() && unit.getInstanceLocation() != instanceLocationStr) {
                        throw IllegalArgumentException()
                    }
                    if (unit.getSchemaLocation().isSome() && unit.getSchemaLocation() != schemaLocationStr) {
                        throw IllegalArgumentException()
                    }

                    unit.setInstanceLocation(instanceLocationStr)
                    unit.setSchemaLocation(schemaLocationStr)
                    unit.setAnnotations(annotationValue)
                    unit.setValid(valid.get(key).getOrDefault {=> false})
                }
            }
        }
    }

    /**
     * @throws IllegalArgumentException if output unit state conflicts (duplicate instance/schema locations)
     */
    private static func handleDroppedAnnotations(
        droppedAnnotations: HashMap<OutputUnitKey, HashMap<String, JsonNodeAnnotationValue>>,
        index: HashMap<JsonNodePath, HashMap<JsonNodePath, OutputUnit>>, valid: HashMap<OutputUnitKey, Bool>): Unit {
        if (droppedAnnotations.isEmpty()) {
            return
        }
        for ((key, droppedAnnotationValue) in droppedAnnotations) {
            if (let Some(evaluationPath) <- key.getEvaluationPath() && let Some(instanceLocation) <- key
                .getInstanceLocation()) {
                if (let Some(v1) <- index.get(evaluationPath) && let Some(unit) <- v1.get(instanceLocation)) {
                    let instanceLocationStr = instanceLocation.toString()
                    let schemaLocationStr = key.getSchemaLocation()?.toString()

                    if (unit.getInstanceLocation().isSome() && unit.getInstanceLocation() != instanceLocationStr) {
                        throw IllegalArgumentException()
                    }
                    if (unit.getSchemaLocation().isSome() && unit.getSchemaLocation() != schemaLocationStr) {
                        throw IllegalArgumentException()
                    }

                    unit.setInstanceLocation(instanceLocationStr)
                    unit.setSchemaLocation(schemaLocationStr)
                    unit.setDroppedAnnotations(droppedAnnotationValue)
                    unit.setValid(valid.get(key).getOrDefault {=> false})
                }
            }
        }
    }

    private static func collectInstanceLocations(key: OutputUnitKey, keys: HashMap<JsonNodePath, HashSet<JsonNodePath>>): Unit {
        if (let Some(evaluationPath) <- key.getEvaluationPath() && let Some(instanceLocation) <- key
            .getInstanceLocation()) {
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
        assertionMapper: (ValidationMessage) -> AssertionErrorValue
    ): OutputUnit {
        let root = OutputUnit()
        root.setValid(validationMessages.isEmpty())
        root.setInstanceLocation(validationContext.getConfig().getPathType().getRoot())
        root.setEvaluationPath(validationContext.getConfig().getPathType().getRoot())
        root.setSchemaLocation(jsonSchema.getSchemaLocation().toString())

        let data = OutputUnitData.from(validationMessages, executionContext, assertionMapper)

        return format(root, data, JsonNodePath.root(validationContext.getConfig().getPathType()))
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
    // cjlint-ignore -start !G.FUN.01 The function is recommended to have no more than 50 lines of code.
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
            return
        }

        // Ensure the path is created
        var path: ?JsonNodePath = key.getEvaluationPath()
        let stack = ArrayDeque<JsonNodePath>()

        while (let Some(currentPath) <- path && currentPath.size() > 0) {
            stack.addFirst(currentPath)
            path = currentPath.parent()
        }

        // cjlint-ignore -start !G.VAR.02
        var parent = root
        // cjlint-ignore -end !G.VAR.02
        while (!stack.isEmpty()) {
            if (let Some(current) <- stack.removeFirst()) {
                if (!index.get(current).isSome() && keys.get(current).isSome()) {
                    // the index doesn't contain this path but this is a path with data
                    if (let Some(instanceLocations) <- keys.get(current)) {
                        for (instanceLocation in instanceLocations) {
                            let child = OutputUnit()
                            child.setValid(true)
                            child.setEvaluationPath(current.toString())
                            child.setInstanceLocation(instanceLocation.toString())

                            let currentMap = index.get(current).getOrDefault {=> HashMap<JsonNodePath, OutputUnit>()}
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
                if (let Some(result) <- index.get(current)) {
                    // cjlint-ignore -start !G.VAR.02
                    for ((instanceLoc, unit) in result) {
                        // cjlint-ignore -end !G.VAR.02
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
    // cjlint-ignore -end !G.FUN.01 The function is recommended to have no more than 50 lines of code.
}
