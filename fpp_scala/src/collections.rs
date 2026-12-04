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
