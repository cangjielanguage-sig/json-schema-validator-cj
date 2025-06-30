package jsonschemavalidator.utils


import std.collection.ArrayList
import std.collection.Set
import std.collection.ReadOnlySet
/**
 * View of a list of sets.
 *
 * This is used for performance to reduce copies but breaks the semantics of the
 * set where the elements must all be unique.
 */
 public class SetView<E> <: Set<E> {

    let sets = ArrayList<Set<E>>()
    private var _size: Int64 = 0

    public prop size: Int64 {
         get() { _size }
    }

   /**
    * Adds a set to the view.
    * 
    */
   // cjlint-ignore -start !G.ITF.04
   public func union(set: Set<E>): SetView<E> {
        if (!set.isEmpty()) {
            this.sets.add(set)
            _size += set.size
        }
        return this;
   }
   // cjlint-ignore -end !G.ITF.04

   public override func isEmpty(): Bool {
      return _size == 0
   }

   public override func toArray(): Array<E> {
      let r = ArrayList<E>(_size)
      for (s in sets) {
         s.iterator().forEach({ item => r.add(item) })
      }
      return r.toArray()
   }

   // Methods of ReadOnlySet<E>
   public override func contains(element: E): Bool {
      for (s in sets) {
         if (s.contains(element)) {
            return true
         }
      }
      return false
   }

   // cjlint-ignore -start !G.ITF.04
   public override func contains(all!: Collection<E>): Bool {
      for (item in all) {
         if (!contains(item)) {
            return false
         }
      }
      return true
   }

   public override func subsetOf(other: ReadOnlySet<E>): Bool {
      for (s in sets) {
         if (!other.contains(all: s)) {
            return false
         }
      }
      return true
   }
   // cjlint-ignore -end !G.ITF.04

   // Methods of Set<E>

   /**
    * @throw UnsupportedException 
    */
    // cjlint-ignore -start !G.FUN.02
    // cjlint-ignore -start !G.ITF.04
   public override func add(element: E): Bool {
      throw UnsupportedException()
   }

   /**
    * @throw UnsupportedException 
    */
   public override func add(all!: Collection<E>): Unit {
      throw UnsupportedException()
   }

   /**
    * @throw UnsupportedException 
    */
   public override func remove(element: E): Bool {
      throw UnsupportedException()
   }

   /**
    * @throw UnsupportedException 
    */
   public override func remove(all!: Collection<E>): Unit {
      throw UnsupportedException()
   }

   /**
    * @throw UnsupportedException 
    */
   public override func removeIf(predicate: (E) -> Bool): Unit {
      throw UnsupportedException()
   }

   /**
    * @throw UnsupportedException 
    */
   public override func retain(all!: Set<E>): Unit {
      throw UnsupportedException()
   }
   // cjlint-ignore -end !G.FUN.02
   // cjlint-ignore -end !G.ITF.04

   /**
    * @throw UnsupportedException 
    */
   public override func clear(): Unit {
      throw UnsupportedException()
   }

   public override func iterator(): Iterator<E> {
      return SetViewIterator(this)
   }
 }

 class SetViewIterator<E> <: Iterator<E> {

   private let sv: SetView<E>
   private var currentSetIndex: Int64 = -1
   private var currentSetIterator: Option<Iterator<E>> = Option<Iterator<E>>.None

   init(sv: SetView<E>) {
      this.sv = sv
      if (this.sv.size > 0) {
         currentSetIndex = 0
         currentSetIterator = getCurrentIterator(currentSetIndex)
      }
   }

   private func getCurrentIterator(index: Int64): Option<Iterator<E>> {
      return match (sv.sets.get(index)) {
         case Option<Set<E>>.None => Option<Iterator<E>>.None
         case Option<Set<E>>.Some(currentSet: Set<E>) => Option<Iterator<E>>.Some(currentSet.iterator())
      }
   }

   public func next(): Option<E> {
      match (currentSetIterator) {
         case Option<Iterator<E>>.None =>
               return Option<E>.None

         case Option<Iterator<E>>.Some(iter: Iterator<E>) => 
               let itemOpt = iter.next()
               if (itemOpt.isSome()) {
                  return itemOpt
               } else {
                  // case Option<E>.None
                  currentSetIndex++
                  currentSetIterator = getCurrentIterator(currentSetIndex)
                  return next()
               }
      }
   }
 }