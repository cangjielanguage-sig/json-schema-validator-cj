package json_schema_validator

public interface Supplier<T> {

    /**
     * Gets a result.
     *
     * @return a result
     */
    func get(): T
}