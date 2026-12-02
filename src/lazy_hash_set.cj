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
        if (let Some(set) <- underlyingSet) {
            return set.remove(element)
        }
        return false
    }

    public func remove(all!: Collection<T>): Unit {
        if (all.isEmpty()) {
            return
        }
        if (let Some(set) <- underlyingSet) {
            set.remove(all: all)
        }
    }

    public func removeIf(predicate: (T) -> Bool): Unit {
        if (let Some(set) <- underlyingSet) {
            set.removeIf(predicate)
        }
    }

    public func retain(all!: Set<T>): Unit {
        if (all.isEmpty()) {
            return
        }
        if (let Some(set) <- underlyingSet) {
            set.retain(all: all)
        }
    }

    public func subsetOf(other: ReadOnlySet<T>): Bool {
        if (let Some(set) <- underlyingSet) {
            return set.subsetOf(other)
        }
        return other.isEmpty()
    }

    public func clear(): Unit {
        if (let Some(set) <- underlyingSet) {
            set.clear()
        }
    }

    public func contains(element: T): Bool {
        if (let Some(set) <- underlyingSet) {
            return set.contains(element)
        }
        return false
    }

    public func contains(all!: Collection<T>): Bool {
        if (let Some(set) <- underlyingSet) {
            return set.contains(all: all)
        }
        return all.isEmpty()
    }

    public func isEmpty(): Bool {
        if (let Some(set) <- underlyingSet) {
            return set.isEmpty()
        }
        return true
    }

    public prop size: Int {
        get() {
            if (let Some(set) <- underlyingSet) {
                return set.size
            }
            return 0
        }
    }

    public func iterator(): Iterator<T> {
        if (let Some(set) <- underlyingSet) {
            return set.iterator()
        }
        return EmptyIterator<T>()
    }

    public func toArray(): Array<T> {
        if (let Some(set) <- underlyingSet) {
            return set.toArray()
        }
        return Array<T>()
    }

    public func hashCode(): Int64 {
        if (let Some(set) <- underlyingSet) {
            return set.hashCode()
        }
        return 0
    }

    public operator func ==(other: LazyHashSet<T>): Bool {
        match ((underlyingSet, other.underlyingSet)) {
            case (Some(a), Some(b)) => a == b
            case (None, None) => true
            case _ => false
        }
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
