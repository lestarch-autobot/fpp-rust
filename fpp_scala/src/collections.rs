//! Iteration order of the immutable sets and maps of the Scala library.
//!
//! A `Set` or `Map` of up to four elements is a specialized class (`Set1` to
//! `Set4`, `Map1` to `Map4`) that iterates in insertion order. A larger one
//! is a `HashSet` or `HashMap`: a compressed hash-array mapped prefix tree
//! (CHAMP) whose iteration order is a function of the hashes of the elements
//! alone, except among elements with equal hashes, which keep the order of
//! insertion. A collection that derives from a hashed one (`filter`, `-`)
//! stays hashed however small it gets.
//!
//! The functions take the elements in insertion order, without duplicates,
//! and return them in iteration order.

use crate::hash::improve;
use std::collections::{HashMap, HashSet};

/// The number of elements up to which a Scala immutable set or map is a
/// specialized class that iterates in insertion order.
const MAX_SMALL_COLLECTION: usize = 4;

/// Order `elements`, given in insertion order without duplicates, as a Scala
/// immutable `Set` (or the keys of an immutable `Map`) iterates over them:
/// up to four elements in insertion order, more in hash order.
///
/// This holds for a collection that only grew, one element at a time
/// (`+`, `updated`, a builder). A collection that derives from one of more
/// than four elements by `-`, `--`, `filter`, `map` or `collect` stays
/// hashed: order it with [`hash_set_order`]. For a set merged with another
/// (`++`, `union`), use a [`Collection`]. docs/SCALA-COLLECTIONS.md lists
/// the history of the collection of each site.
pub fn collection_order<T>(elements: Vec<T>, hash: impl Fn(&T) -> i32) -> Vec<T> {
    if elements.len() <= MAX_SMALL_COLLECTION {
        return elements;
    }
    hash_set_order(elements, hash)
}

/// Order `elements`, given in insertion order without duplicates, as a Scala
/// immutable `HashSet` iterates over them: in hash order, whatever their
/// number. A set is a `HashSet` even when it is small if it derives from one
/// (by `map`, `filter` or `collect`).
pub fn hash_set_order<T>(elements: Vec<T>, hash: impl Fn(&T) -> i32) -> Vec<T> {
    let hashed = elements
        .into_iter()
        .map(|element| (improve(hash(&element)), element))
        .collect();
    let mut ordered = Vec::new();
    champ_order(hashed, 0, &mut ordered);
    ordered
}

/// A Scala immutable `Set`, or the keys of a `Map`, built by adding elements,
/// by filtering and by merging with other sets (`++`, `union`) or maps with
/// other keys (`++`). Merging two hashed sets merges their
/// trees, which decides the order among elements with equal hashes: the
/// order of the result is not that of a set that received the same elements
/// one by one.
///
/// The set starts as a specialized small one; a fifth element makes it a
/// hashed one.
///
/// Only the operations that fpp-rust needs are here. Removing an element
/// (`-`, `removed`, `--`), updating the value of a key that is present and
/// `map` have no counterpart: the reference does not apply them to a
/// collection whose order reaches output (docs/SCALA-COLLECTIONS.md). They
/// change the tree of a hashed collection in their own way, so a new site
/// that needs one needs it implemented here and compared with the JVM
/// (`tests/collection_order.cases`), not emulated with `filter` or `insert`.
#[derive(Debug, Clone)]
pub struct Collection<T> {
    /// Whether this is a `HashSet`
    hashed: bool,
    /// The elements and their hashes, in insertion order
    elements: Vec<(i32, T)>,
    /// The indices in `elements` of the elements with each hash
    by_hash: HashMap<i32, Vec<usize>>,
}

impl<T> Default for Collection<T> {
    fn default() -> Self {
        Collection {
            hashed: false,
            elements: Vec::new(),
            by_hash: HashMap::default(),
        }
    }
}

impl<T: PartialEq> Collection<T> {
    /// The empty `Set`
    pub fn new() -> Self {
        Self::default()
    }

    /// Add `element` with the hash code `hash`: `+` or `incl`.
    /// An element that is present keeps its place.
    pub fn insert(&mut self, element: T, hash: i32) {
        let same_hash = self.by_hash.entry(hash).or_default();
        if same_hash.iter().any(|i| self.elements[*i].1 == element) {
            return;
        }
        same_hash.push(self.elements.len());
        self.elements.push((hash, element));
        self.hashed |= self.elements.len() > MAX_SMALL_COLLECTION;
    }

    /// Keep the elements that `keep` accepts: `filter`. A hashed collection
    /// stays hashed however few elements remain.
    pub fn filter(&mut self, keep: impl Fn(&T) -> bool) {
        self.elements.retain(|(_, element)| keep(element));
        self.index_by_hash();
    }

    /// Rebuild the index of the elements by hash after their places changed
    fn index_by_hash(&mut self) {
        self.by_hash.clear();
        for (i, (hash, _)) in self.elements.iter().enumerate() {
            self.by_hash.entry(*hash).or_default().push(i);
        }
    }

    /// Add the elements of the set `other`: `++`, `concat` or `union`
    /// (`Set.scala`, `HashSet.scala`)
    pub fn concat_set(&mut self, other: Collection<T>) {
        self.concat(other, false);
    }

    /// Add the keys of the map `other`, none of which is a key of this map:
    /// `++` or `concat` (`Map.scala`, `HashMap.scala`)
    pub fn concat_map(&mut self, other: Collection<T>) {
        // An empty map gives the other map as it is, with its history
        // (`EmptyMap.concat`; `HashMap.concat` of two hashed maps)
        if self.elements.is_empty() && (!self.hashed || other.hashed) {
            *self = other;
            return;
        }
        self.concat(other, true);
    }

    /// Add the elements of `other`. Where both collections hold several
    /// elements with one hash, those of `other` come first if
    /// `right_collisions_first`.
    fn concat(&mut self, other: Collection<T>, right_collisions_first: bool) {
        if !(self.hashed && other.hashed) {
            // The elements are added one by one, in the order of `other`
            for (hash, element) in other.into_ordered_entries() {
                self.insert(element, hash);
            }
            return;
        }
        // The two trees are merged. That decides the order among elements
        // with equal hashes, the only order a hashed collection keeps.
        let (left_depths, right_depths) = (self.depths(), other.depths());
        let mut hashes: Vec<i32> = Vec::new();
        let mut groups = |elements: Vec<(i32, T)>, depths: Vec<u32>| {
            let mut groups: HashMap<i32, (Vec<(i32, T)>, u32)> = HashMap::default();
            for (entry, depth) in elements.into_iter().zip(depths) {
                let group = groups.entry(entry.0).or_insert_with(|| {
                    hashes.push(entry.0);
                    (Vec::new(), depth)
                });
                group.0.push(entry);
                group.1 = depth;
            }
            groups
        };
        let mut left = groups(std::mem::take(&mut self.elements), left_depths);
        let mut right = groups(other.elements, right_depths);
        // The hashes in the order of their first element, left side first
        let mut seen = HashSet::new();
        hashes.retain(|hash| seen.insert(*hash));
        let mut merged: Vec<(i32, T)> = Vec::new();
        for hash in hashes {
            let (left, left_depth) = left.remove(&hash).unwrap_or_default();
            let (right, right_depth) = right.remove(&hash).unwrap_or_default();
            // A group of several elements is a collision node; one element is
            // an entry of the node at its depth, and a node absorbs an entry
            let right_first = match (left.len(), right.len()) {
                (0, _) => true,
                (_, 0) => false,
                (1, 1) => left_depth < right_depth,
                (1, _) => true,
                (_, 1) => false,
                // Collision nodes: `HashCollisionSetNode.concat` keeps the
                // left content first, `HashCollisionMapNode.concat` the right
                _ => right_collisions_first,
            };
            let (first, second) = if right_first {
                (right, left)
            } else {
                (left, right)
            };
            let at = merged.len();
            merged.extend(first);
            for entry in second {
                if !merged[at..].iter().any(|(_, e)| *e == entry.1) {
                    merged.push(entry);
                }
            }
        }
        self.elements = merged;
        self.index_by_hash();
    }

    /// For each element, the depth of the tree node that holds it: the
    /// number of five-bit digits its hash shares with the hash of another
    /// element
    fn depths(&self) -> Vec<u32> {
        let shared = |a: u32, b: u32| ((a ^ b).trailing_zeros() / 5).min(7);
        // The digits are shared from the low end, so among the hashes ordered
        // by their reversed bits a neighbor shares the most digits
        let mut order: Vec<(u32, usize)> = self
            .elements
            .iter()
            .enumerate()
            .map(|(i, (h, _))| (improve(*h).reverse_bits(), i))
            .collect();
        order.sort_unstable();
        let mut depths = vec![0; order.len()];
        for pair in order.windows(2) {
            let depth = shared(pair[0].0.reverse_bits(), pair[1].0.reverse_bits());
            depths[pair[0].1] = depths[pair[0].1].max(depth);
            depths[pair[1].1] = depths[pair[1].1].max(depth);
        }
        depths
    }

    /// The elements in iteration order
    pub fn into_ordered(self) -> Vec<T> {
        let entries = self.into_ordered_entries();
        entries.into_iter().map(|(_, e)| e).collect()
    }

    /// The hash codes and the elements in iteration order
    fn into_ordered_entries(self) -> Vec<(i32, T)> {
        if !self.hashed {
            return self.elements;
        }
        let hashed = self
            .elements
            .into_iter()
            .map(|(hash, element)| (improve(hash), (hash, element)))
            .collect();
        let mut ordered = Vec::new();
        champ_order(hashed, 0, &mut ordered);
        ordered
    }
}

/// Append the elements of one node of the prefix tree in iteration order.
/// The node at depth `shift / 5` indexes its elements by five bits of their
/// hashes: it first holds the elements that are alone at their index, by
/// index, then the subnodes of the elements that share an index, by index.
/// Elements with equal hashes stay in insertion order.
fn champ_order<T>(elements: Vec<(u32, T)>, shift: u32, ordered: &mut Vec<T>) {
    const BIT_PARTITION_SIZE: u32 = 5;
    const BRANCHING_FACTOR: usize = 1 << BIT_PARTITION_SIZE;
    if shift >= u32::BITS {
        ordered.extend(elements.into_iter().map(|(_, element)| element));
        return;
    }
    let mut buckets: Vec<Vec<(u32, T)>> = (0..BRANCHING_FACTOR).map(|_| Vec::new()).collect();
    for (hash, element) in elements {
        buckets[((hash >> shift) as usize) & (BRANCHING_FACTOR - 1)].push((hash, element));
    }
    let mut subnodes = Vec::new();
    for mut bucket in buckets {
        match bucket.len() {
            0 => {}
            1 => ordered.extend(bucket.pop().map(|(_, element)| element)),
            _ => subnodes.push(bucket),
        }
    }
    for subnode in subnodes {
        champ_order(subnode, shift + BIT_PARTITION_SIZE, ordered);
    }
}

/// The values of a Scala `Map[String, V]` in iteration order, given its
/// entries in insertion order.
pub fn string_map_values<'a, K: AsRef<str> + 'a, V: 'a>(
    entries: impl IntoIterator<Item = (&'a K, &'a V)>,
) -> Vec<&'a V> {
    let entries = collection_order(entries.into_iter().collect(), |(key, _)| {
        crate::hash::string_hash(key.as_ref())
    });
    entries.into_iter().map(|(_, value)| value).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The index by hash names exactly the places of the elements
    fn assert_indexed(collection: &Collection<u32>) {
        let mut expected: HashMap<i32, Vec<usize>> = HashMap::default();
        for (i, (hash, _)) in collection.elements.iter().enumerate() {
            expected.entry(*hash).or_default().push(i);
        }
        let mut actual = collection.by_hash.clone();
        actual.retain(|_, places| !places.is_empty());
        assert_eq!(actual, expected);
    }

    /// A collection of `size` elements from `first`, with few distinct hashes
    fn collection(first: u32, size: u32) -> Collection<u32> {
        let mut collection = Collection::new();
        for element in first..first + size {
            collection.insert(element, (element % 7) as i32);
        }
        collection
    }

    /// Every method that changes the elements keeps the index by hash, so
    /// that a later `insert` finds the elements that are there: in every
    /// order of two methods, on small and on hashed collections.
    #[test]
    fn every_mutation_keeps_the_index() {
        type Mutation = fn(&mut Collection<u32>, u32);
        let mutations: [Mutation; 6] = [
            |c, _| c.insert(1000, 3),
            |c, _| c.filter(|element| element % 3 != 0),
            |c, _| c.filter(|_| false),
            |c, size| c.concat_set(collection(2, size)),
            |c, size| c.concat_map(collection(500, size)),
            |c, size| {
                let mut left = Collection::new();
                left.concat_map(std::mem::take(c));
                left.concat_map(collection(700, size));
                *c = left;
            },
        ];
        for size in [0, 3, 4, 5, 40] {
            for first in mutations {
                for second in mutations {
                    let mut c = collection(0, size);
                    first(&mut c, size);
                    assert_indexed(&c);
                    second(&mut c, size);
                    assert_indexed(&c);
                    // An element that is there is not added again
                    let before = c.elements.clone();
                    for (hash, element) in before.clone() {
                        c.insert(element, hash);
                    }
                    assert_eq!(c.elements, before);
                    assert_indexed(&c);
                }
            }
        }
    }
}
