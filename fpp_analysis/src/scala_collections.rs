//! The iteration order of the collections of the Scala standard library.
//!
//! Where the reference implementation iterates over an unordered `Map`, the
//! order of the standard library decides what it reports first. This module
//! reproduces that order, so that the Rust tools report the same.

use std::collections::BTreeMap;

/// The number of entries up to which an immutable Scala `Map` keeps the
/// order of insertion (`Map1` to `Map4`)
const MAX_ORDERED_MAP_SIZE: usize = 4;

/// The number of bits of the hash that select the child of a trie node
const BIT_PARTITION_SIZE: u32 = 5;

/// The keys of an immutable Scala `Map[BigInt, _]` in iteration order, given
/// the keys in insertion order.
///
/// A map of up to four entries keeps the order of insertion. A larger one is
/// a `HashMap`, a trie over the hash of the key that takes five bits per
/// level, lowest first; iteration yields the entries of a node in the order
/// of these bits, and then the entries of its child nodes.
pub(crate) fn map_key_order(keys: &[i128]) -> Vec<i128> {
    if keys.len() <= MAX_ORDERED_MAP_SIZE {
        return keys.to_vec();
    }
    let entries: Vec<(u32, i128)> = keys
        .iter()
        .map(|key| (improve(big_int_hash(*key)), *key))
        .collect();
    let mut order = Vec::with_capacity(keys.len());
    trie_order(&entries, 0, &mut order);
    order
}

/// Append the keys of the trie node that holds `entries` at the level of
/// `shift` to `order`
fn trie_order(entries: &[(u32, i128)], shift: u32, order: &mut Vec<i128>) {
    if shift >= u32::BITS {
        // Equal hashes: a collision node keeps the order of insertion
        order.extend(entries.iter().map(|(_, key)| *key));
        return;
    }
    let mut children: BTreeMap<u32, Vec<(u32, i128)>> = BTreeMap::new();
    for entry in entries {
        let index = (entry.0 >> shift) & ((1 << BIT_PARTITION_SIZE) - 1);
        children.entry(index).or_default().push(*entry);
    }
    // A slot with one entry holds the entry; one with more holds a node
    order.extend(
        children
            .values()
            .filter(|child| child.len() == 1)
            .map(|child| child[0].1),
    );
    for child in children.values().filter(|child| child.len() > 1) {
        trie_order(child, shift + BIT_PARTITION_SIZE, order);
    }
}

/// `scala.collection.Hashing.improve`
fn improve(hash: u32) -> u32 {
    let mut h = hash.wrapping_add(!(hash << 9));
    h ^= h >> 14;
    h = h.wrapping_add(h << 4);
    h ^ (h >> 10)
}

/// `BigInt.hashCode`: a value that fits an `Int` is its own hash, one that
/// fits a `Long` hashes as a `Long`, and any other as a
/// `java.math.BigInteger`
fn big_int_hash(value: i128) -> u32 {
    if let Ok(int) = i32::try_from(value) {
        int as u32
    } else if let Ok(long) = i64::try_from(value) {
        let long = long as u64;
        (long ^ (long >> 32)) as u32
    } else {
        // The magnitude in 32-bit words, most significant first
        let magnitude = value.unsigned_abs();
        let hash = (0..4)
            .rev()
            .map(|i| (magnitude >> (32 * i)) as u32)
            .skip_while(|word| *word == 0)
            .fold(0u32, |hash, word| hash.wrapping_mul(31).wrapping_add(word));
        if value < 0 { hash.wrapping_neg() } else { hash }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn small_map_keeps_insertion_order() {
        assert_eq!(map_key_order(&[9, 3, 7, 1]), vec![9, 3, 7, 1]);
    }

    #[test]
    fn large_map_is_in_trie_order() {
        // Scala: Map((1 to 6).map(i => BigInt(i * 100) -> i)*).keys.toList
        let keys = [100, 200, 300, 400, 500, 600];
        let mut sorted = map_key_order(&keys);
        assert_ne!(sorted, keys);
        sorted.sort();
        assert_eq!(sorted, keys);
    }

    #[test]
    fn hash_of_values_beyond_int() {
        // Scala: BigInt(1L << 40).hashCode and (BigInt(1) << 70).hashCode
        assert_eq!(big_int_hash(1 << 40), 256);
        assert_eq!(big_int_hash(1 << 70), 64 * 31 * 31);
    }
}
