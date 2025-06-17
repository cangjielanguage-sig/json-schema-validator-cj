package json_schema_validator

import std.collection.Set
import std.collection.HashSet
import json_schema_validator.exceptions.ValidationMessage


/**
 * !!! STUB 
 * TODO: Implement this
 *
 * Used for creating a schema with validators for validating inputs. This is
 * created using {@link JsonSchemaFactory#getInstance(VersionFlag, Consumer)}
 * and should be cached for performance.
 * <p>
 * This is the core of json constraint implementation. It parses json constraint
 * file and generates JsonValidators. The class is thread safe, once it is
 * constructed, it can be used to validate multiple json data concurrently.
 * <p>
 * JsonSchema instances are thread-safe provided its configuration is not
 * modified.
 */
public class JsonSchema <: BaseJsonValidator {

    public func validate(executionContext: ExecutionContext, node: JsonNode, rootNode: JsonNode, instanceLocation: JsonNodePath): Set<ValidationMessage> {
        return HashSet<ValidationMessage>()
    }


    public func getSchemaLocation(): SchemaLocation {
        return SchemaLocation.of("", "")
    }

    public func getEvaluationPath(): JsonNodePath {
        return JsonNodePath.root(PathType.JSON_POINTER)
    }

    public func getKeyword(): String {
        return "STUB: getKeyword()"
    }
}