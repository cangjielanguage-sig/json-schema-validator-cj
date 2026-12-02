package jsonschemavalidator

import std.collection.HashMap
import stdxlocal.encoding.json.JsonObject

public class DiscriminatorContext {
    private var discriminators: HashMap<String, JsonObject> = HashMap<String, JsonObject>()

    private var discriminatorMatchFound: Bool = false

    private var discriminatorIgnore: Bool = false

    public init() {
    }

    public func registerDiscriminator(schemaLocation: SchemaLocation, discriminator: JsonObject): Unit {
        discriminators["#${schemaLocation.getFragment()}"] = discriminator
    }

    public func getDiscriminatorForSchemaLocation(schemaLocation: SchemaLocation): ?JsonObject {
        discriminators.get("#${schemaLocation.getFragment()}")
    }

    public func getDiscriminatorForPath(schemaLocation: String): ?JsonObject {
        discriminators.get(schemaLocation)
    }

    public func markMatch(): Unit {
        discriminatorMatchFound = true
    }

    public func markIgnore(): Unit {
        discriminatorIgnore = true
    }

    public func isDiscriminatorMatchFound(): Bool {
        return discriminatorMatchFound
    }

    public func isDiscriminatorIgnore(): Bool {
        discriminatorIgnore
    }

    /**
     * Returns true if we have a discriminator active. In this case no valid match in anyOf should lead to validation failure
     */
    public func isActive(): Bool {
        !discriminators.isEmpty()
    }
}
