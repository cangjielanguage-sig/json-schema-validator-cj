package jsonschemavalidator.schema


public interface Consumer<T> {


    /**
     * Performs this operation on the given argument.
     *
     * @param t the input argument
     */
    func accept(t: T): Unit

    /**
     * Returns a composed {@code Consumer} that performs, in sequence, this
     * operation followed by the {@code after} operation. If performing either
     * operation throws an exception, it is relayed to the caller of the
     * composed operation.  If performing this operation throws an exception,
     * the {@code after} operation will not be performed.
     *
     * @param after the operation to perform after this operation
     * @return a composed {@code Consumer} that performs in sequence this
     * operation followed by the {@code after} operation
     */
    func andThen(after: Consumer<T>): Consumer<T>
}