package jsonschemavalidator

import std.collection.ArrayList

/**
 * Stack implementation based on ArrayList
 */
public class Stack<T> {
    private var items: ArrayList<T>

    public init() {
        items = ArrayList<T>()
    }

    /**
     * Pushes an item onto the top of the stack.
     */
    public func push(item: T): Unit {
        items.add(item)
    }

    /**
     * Removes and returns the item at the top of the stack.
     * Returns None if the stack is empty.
     */
    public func pop(): ?T {
        if (items.size == 0) {
            return None
        }
        let lastIndex = items.size - 1
        let item = items[lastIndex]
        items.remove(at: lastIndex)
        return Some(item)
    }

    /**
     * Returns the item at the top of the stack without removing it.
     * Returns None if the stack is empty.
     */
    public func peek(): ?T {
        if (items.size == 0) {
            return None
        }
        return Some(items[items.size - 1])
    }

    /**
     * Returns true if the stack is empty.
     */
    public func empty(): Bool {
        return items.size == 0
    }

    /**
     * Returns the number of items in the stack.
     */
    public func size(): Int64 {
        return items.size
    }
}
