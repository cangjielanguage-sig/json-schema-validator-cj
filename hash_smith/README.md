# hash_smith (Cangjie)

Cangjie implementation of **SwissMap**, a SwissTable-style hash map that implements `std.collection.Map<K, V>`.

## Layout

- **swiss_map.cj** – Main map: open addressing, control bytes, quadratic probing over groups of 8 slots. Implements `Map<K, V>` (get, add, remove, contains, size, iterator, keys, values, subscript, etc.).
- **hashing.cj** – Guava-style smear (MurmurHash3-style mixing) and `smearedHash<K>(key)` for `Hashable` keys.
- **utils.cj** – `ceilPow2`, `calcMaxLoad`, `validateLoadFactor`, and `RandomCycle` for iteration order.

## Build

From this directory:

```bash
cjpm build
```

## Usage

Use as a drop-in for `Map<K, V>` where `K <: Hashable & Equatable<K>`:

```cangjie
import hash_smith.SwissMap

let map = SwissMap<String, Int>()
map.add("a", 1)
map.add("b", 2)
if (let Some(v) <- map.get("a")) { ... }
for ((k, v) in map) { ... }
```

## Notes

- **entryView(k)** currently throws; a full implementation would return a live view on the entry at key `k`.
- Control bytes: EMPTY=0x80, DELETED=0xFE, full slots store h2 in 0..127 (same semantics as the Java SwissMap in hash-smith repo).
