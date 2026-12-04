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

/// The number of elements up to which a Scala immutable set or map is a
/// specialized class that iterates in insertion order.
const MAX_SMALL_COLLECTION: usize = 4;

/// Order `elements`, given in insertion order without duplicates, as a Scala
/// immutable `Set` (or the keys of an immutable `Map`) iterates over them:
/// up to four elements in insertion order, more in hash order.
///
/// This holds for a collection that only grew, one element at a time. For
/// one that also shrank or was merged with another (`-`, `--`, `filter`,
/// `++`), replay the operations on a [`Collection`].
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

/// The keys of a Scala immutable `Set` or `Map` that is built step by
/// step, for the sites where the reference adds to and removes from a
/// collection and the kind of the collection depends on that history.
/// Merging two hashed collections also decides the order among elements
/// with equal hashes.
///
/// The collection starts as a specialized small one. Adding a fifth element
/// makes it a hashed one, and it stays so when elements are removed.
#[derive(Debug, Clone)]
pub struct Collection<T> {
    /// Whether this is a `HashSet` or `HashMap`
    hashed: bool,
    /// The elements and their hashes, in insertion order
    elements: Vec<(i32, T)>,
}

impl<T> Default for Collection<T> {
    fn default() -> Self {
        Collection {
            hashed: false,
            elements: Vec::new(),
        }
    }
}

impl<T: PartialEq> Collection<T> {
    /// The empty `Set` or `Map`
    pub fn new() -> Self {
        Self::default()
    }

    /// Add `element` with the hash code `hash`: `+`, `incl` or `updated`.
    /// An element that is present keeps its place.
    pub fn insert(&mut self, element: T, hash: i32) {
        if self.elements.iter().any(|(_, e)| *e == element) {
            return;
        }
        self.elements.push((hash, element));
        self.hashed |= self.elements.len() > MAX_SMALL_COLLECTION;
    }

    /// Remove `element`: `-`, `excl` or `removed`
    pub fn remove(&mut self, element: &T) {
        self.elements.retain(|(_, e)| e != element);
    }

    /// Add the elements of the set `other`: `++` or `concat` (`Set.scala`,
    /// `HashSet.scala`)
    pub fn concat_set(&mut self, other: Collection<T>) {
        self.concat(other, false)
    }

    /// Add the keys of the map `other`: `++` or `concat` (`Map.scala`,
    /// `HashMap.scala`)
    pub fn concat_map(&mut self, other: Collection<T>) {
        if self.elements.is_empty() && !self.hashed {
            // The empty `Map` returns the other map
            *self = other;
        } else {
            self.concat(other, true)
        }
    }

    fn concat(&mut self, other: Collection<T>, map: bool) {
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
        let left = std::mem::take(&mut self.elements);
        let mut right: Vec<Option<(i32, T)>> = other.elements.into_iter().map(Some).collect();
        let mut merged: Vec<(i32, T)> = Vec::new();
        let mut hashes: Vec<i32> = Vec::new();
        for (hash, _) in left.iter().chain(right.iter().flatten()) {
            if !hashes.contains(hash) {
                hashes.push(*hash);
            }
        }
        let mut left: Vec<Option<(i32, T)>> = left.into_iter().map(Some).collect();
        for hash in hashes {
            let take = |side: &mut Vec<Option<(i32, T)>>, depths: &[u32]| {
                let mut depth = 0;
                let mut group = Vec::new();
                for (entry, entry_depth) in side.iter_mut().zip(depths) {
                    if entry.as_ref().is_some_and(|(h, _)| *h == hash) {
                        depth = *entry_depth;
                        group.extend(entry.take());
                    }
                }
                (group, depth)
            };
            let (left, left_depth) = take(&mut left, &left_depths);
            let (right, right_depth) = take(&mut right, &right_depths);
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
                _ => map,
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
    }

    /// For each element, the depth of the tree node that holds it: the
    /// number of five-bit digits its hash shares with the hash of another
    /// element
    fn depths(&self) -> Vec<u32> {
        let improved: Vec<u32> = self.elements.iter().map(|(h, _)| improve(*h)).collect();
        let shared = |a: u32, b: u32| ((a ^ b).trailing_zeros() / 5).min(7);
        (0..improved.len())
            .map(|i| {
                let others = (0..improved.len()).filter(|j| *j != i);
                others
                    .map(|j| shared(improved[i], improved[j]))
                    .max()
                    .unwrap_or(0)
            })
            .collect()
    }

    /// Remove the elements of `other`: `--` or `removedAll`
    pub fn remove_all(&mut self, other: Collection<T>) {
        self.elements
            .retain(|(_, e)| !other.elements.iter().any(|(_, o)| o == e));
    }

    /// Keep the elements that `keep` holds for: `filter`. The collection
    /// stays of its kind.
    pub fn retain(&mut self, keep: impl Fn(&T) -> bool) {
        self.elements.retain(|(_, e)| keep(e));
    }

    /// The collection that `map` and `collect` build from the elements in
    /// iteration order: of the same kind, in the same order
    pub fn rebuilt(self) -> Self {
        self
    }

    /// Make the collection a hashed one, as `HashSet.from` does
    pub fn into_hashed(mut self) -> Self {
        self.hashed = true;
        self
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

/// The values of a Scala `Map[BigInt, V]` in iteration order, given its
/// entries in insertion order.
pub fn big_int_map_values<'a, V: 'a>(
    entries: impl IntoIterator<Item = (&'a i128, &'a V)>,
) -> Vec<&'a V> {
    let entries = collection_order(entries.into_iter().collect(), |(key, _)| {
        crate::hash::big_int_hash(**key)
    });
    entries.into_iter().map(|(_, value)| value).collect()
}
