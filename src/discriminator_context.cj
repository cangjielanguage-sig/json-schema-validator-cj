package jsonschemavalidator

import std.collection.HashMap

public class DiscriminatorContext {
    private var discriminators: HashMap<String, ObjectNode> = HashMap<String, ObjectNode>()

    private var discriminatorMatchFound: Bool = false

    private var discriminatorIgnore: Bool = false

    public init() {
    }

    public func registerDiscriminator(schemaLocation: SchemaLocation, discriminator: ObjectNode): Unit {
        discriminators["#${schemaLocation.getFragment()}"] = discriminator
    }

    public func getDiscriminatorForPath(schemaLocation: SchemaLocation): ?ObjectNode {
        discriminators.get("#${schemaLocation.getFragment()}")
    }

    public func getDiscriminatorForPath(schemaLocation: String): ?ObjectNode {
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
