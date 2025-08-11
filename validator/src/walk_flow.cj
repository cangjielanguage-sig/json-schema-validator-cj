package jsonschemavalidator

/**
 * Enumeration representing the flow control for schema walking.
 * This enum defines the different ways that walking can be controlled
 * during the schema validation process.
 */
public enum WalkFlow {
    /**
     * Continue walking through the schema.
     * This indicates that the walking process should continue normally.
     */
    CONTINUE
    |

        /**
         * Skip the current node and continue walking.
         * This indicates that the current node should be skipped but
         * walking should continue with subsequent nodes.
         */
        SKIP
    |

        /**
         * Terminate the walking process.
         * This indicates that the walking process should stop immediately.
         */
        TERMINATE
}
