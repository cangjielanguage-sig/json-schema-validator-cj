package json_schema_validator_hello_world

public class OutputUnit {
    private var instanceLocation: ?String = None
    private var schemaLocation: ?String = None

    public func getInstanceLocation(): ?String {
        return this.instanceLocation
    }

    public func setInstanceLocation(location: String): Unit {
        this.instanceLocation = location
    }

    public func getSchemaLocation(): ?String {
        return this.schemaLocation
    }

    public func setSchemaLocation(location: String): Unit {
        println("Setting schema location to ${location}")
        this.schemaLocation = location
        println("Schema location calling getter ${this.getSchemaLocation()}")
    }
}
