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

    /// Make the collection a hashed one, as `map`, `filter` and `collect` on
    /// a hashed collection and `HashSet.from` do
    pub fn into_hashed(mut self) -> Self {
        self.hashed = true;
        self
    }

    /// The elements in iteration order
    pub fn into_ordered(self) -> Vec<T> {
        if !self.hashed {
            return self.elements.into_iter().map(|(_, e)| e).collect();
        }
        let hashed = self
            .elements
            .into_iter()
            .map(|(hash, element)| (improve(hash), element))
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
