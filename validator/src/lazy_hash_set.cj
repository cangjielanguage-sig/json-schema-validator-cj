package jsonschemavalidator

import std.collection.Set
import std.collection.HashSet
import std.collection.ReadOnlySet
import std.core.Iterator

/**
 * A lazy implementation of the Set interface that defers the creation of the underlying HashSet
 * until the first modification operation is performed. This is useful for cases where you want
 * to avoid creating a HashSet when it might not be needed.
 */
public class LazyHashSet<T> <: Set<T> where T <: Hashable & Equatable<T> {
    private var underlyingSet: ?HashSet<T> = Option<HashSet<T>>.None
    private var initialCapacity: Int = 0

    public init() {
        // Empty constructor - set will be initialized lazily
    }

    public init(initialCapacity: Int) {
        this.initialCapacity = initialCapacity
    }

    public init(collection: Collection<T>) {
        // Constructor with initial collection - set will be initialized lazily
        if (!collection.isEmpty()) {
            underlyingSet = HashSet<T>(collection)
        }
    }

    private func createIfNeeded(): HashSet<T> {
        return if (let Some(set) <- underlyingSet) {
            set
        } else {
            let set = if (initialCapacity > 0) {
                HashSet<T>(initialCapacity)
            } else {
                HashSet<T>()
            }
            underlyingSet = set
            set
        }
    }

    public func add(element: T): Bool {
        return createIfNeeded().add(element)
    }

    public func add(all!: Collection<T>): Unit {
        if (all.isEmpty()) {
            return
        }
        createIfNeeded().add(all: all)
    }

    public func remove(element: T): Bool {
        if (underlyingSet.isNone()) {
            return false
        }
        return createIfNeeded().remove(element)
    }

    public func remove(all!: Collection<T>): Unit {
        if (all.isEmpty()) {
            return
        }
        if (underlyingSet.isNone()) {
            return
        }
        createIfNeeded().remove(all: all)
    }

    public func removeIf(predicate: (T) -> Bool): Unit {
        if (underlyingSet.isNone()) {
            return
        }
        createIfNeeded().removeIf(predicate)
    }

    public func retain(all!: Set<T>): Unit {
        if (all.isEmpty()) {
            return
        }
        if (underlyingSet.isNone()) {
            return
        }
        createIfNeeded().retain(all: all)
    }

    public func subsetOf(other: ReadOnlySet<T>): Bool {
        if (underlyingSet.isNone() && other.isEmpty()) {
            return true
        }
        if (underlyingSet.isNone() && !other.isEmpty()) {
            return false
        }
        return createIfNeeded().subsetOf(other)
    }

    public func clear(): Unit {
        if (underlyingSet.isNone()) {
            return
        }
        createIfNeeded().clear()
    }

    public func contains(element: T): Bool {
        if (underlyingSet.isNone()) {
            return false
        }
        return createIfNeeded().contains(element)
    }

    public func contains(all!: Collection<T>): Bool {
        if (underlyingSet.isNone() && all.isEmpty()) {
            return true
        }
        if (underlyingSet.isNone() && !all.isEmpty()) {
            return false
        }
        return createIfNeeded().contains(all: all)
    }

    public func isEmpty(): Bool {
        if (underlyingSet.isNone()) {
            return true
        }
        return createIfNeeded().isEmpty()
    }

    public prop size: Int {
        get() {
            if (underlyingSet.isNone()) {
                return 0
            }
            return createIfNeeded().size
        }
    }

    public func iterator(): Iterator<T> {
        if (underlyingSet.isNone()) {
            return EmptyIterator<T>()
        }
        return createIfNeeded().iterator()
    }

    public func toArray(): Array<T> {
        if (underlyingSet.isNone()) {
            return Array<T>()
        }
        return createIfNeeded().toArray()
    }

    public func hashCode(): Int64 {
        if (underlyingSet.isNone()) {
            return 0
        }
        return createIfNeeded().hashCode()
    }

    public operator func ==(other: LazyHashSet<T>): Bool {
        if (underlyingSet.isNone() && other.underlyingSet.isNone()) {
            return true
        }
        if (underlyingSet.isNone() || other.underlyingSet.isNone()) {
            return false
        }
        return createIfNeeded() == other.createIfNeeded()
    }
}

/**
 * An empty iterator implementation for use with empty sets.
 */
private class EmptyIterator<T> <: Iterator<T> {
    public init() {
        // Empty constructor
    }

    public func next(): ?T {
        return Option.None
    }
}
