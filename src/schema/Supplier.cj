package jsonschemavalidator.schema

public interface Supplier<T> {

    /**
     * Gets a result.
     *
     * @return a result
     */
    func get(): T
}