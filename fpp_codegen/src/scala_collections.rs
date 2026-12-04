//! Iteration order of the immutable hash collections of the Scala runtime.
//!
//! The Scala implementation keeps some of its data in immutable hash sets and
//! maps and writes them in iteration order. That order is a pure function of
//! the hash codes of the elements, so it is reproduced here: the hash code of
//! `scala.math.BigInt` and the iteration order of
//! `scala.collection.immutable.HashSet` and `HashMap` (compressed hash-array
//! mapped prefix trees).

/// `java.math.BigInteger.hashCode` of the integer with the given sign and
/// decimal digits.
pub fn big_integer_hash(negative: bool, digits: &str) -> i32 {
    // The magnitude as 32-bit words, least significant first
    let mut words: Vec<u32> = Vec::new();
    for digit in digits.bytes() {
        let mut carry = u64::from(digit - b'0');
        for word in &mut words {
            let value = u64::from(*word) * 10 + carry;
            *word = value as u32;
            carry = value >> 32;
        }
        if carry != 0 {
            words.push(carry as u32);
        }
    }
    let hash = words.iter().rev().fold(0i32, |h, word| {
        h.wrapping_mul(31).wrapping_add(*word as i32)
    });
    if negative { hash.wrapping_neg() } else { hash }
}

/// The hash of a `scala.math.BigInt`: the value itself if it is an `Int`, the
/// hash of a `Long` if it is one, and the `BigInteger` hash otherwise.
pub fn big_int_hash(value: i128) -> i32 {
    if let Ok(int) = i32::try_from(value) {
        int
    } else if let Ok(long) = i64::try_from(value) {
        (long ^ (long >> 32)) as i32
    } else {
        big_integer_hash(value < 0, &value.unsigned_abs().to_string())
    }
}

/// The hash a Scala hash collection derives from the hash code of an element
/// (`scala.collection.Hashing.improve`).
fn improve(hcode: i32) -> u32 {
    let hcode = hcode as u32;
    let mut h = hcode.wrapping_add(!(hcode << 9));
    h ^= h >> 14;
    h = h.wrapping_add(h << 4);
    h ^ (h >> 10)
}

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

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn small_collections_keep_insertion_order() {
        assert_eq!(collection_order(vec![3, 1, 2, 0], |i| *i), [3, 1, 2, 0]);
    }

    /// The order in which the reference lists the telemetry channels with
    /// these identifiers (`TwoInstances_P1TlmPacketsAc.ref.cpp` of the
    /// `fpp-to-cpp` topology tests).
    #[test]
    fn big_int_keys_iterate_in_hash_order() {
        let ids: Vec<i128> = (0x100..0x106).chain(0x200..0x206).collect();
        let ordered = collection_order(ids, |id| big_int_hash(*id));
        let position = |id: i128| ordered.iter().position(|other| *other == id);
        assert!(position(0x200) < position(0x100));
        assert!(position(0x101) < position(0x201));
        assert!(position(0x202) < position(0x102));
        assert!(position(0x203) < position(0x103));
        assert!(position(0x104) < position(0x204));
        assert!(position(0x105) < position(0x205));
    }

    #[test]
    fn big_int_hash_follows_the_width_of_the_value() {
        assert_eq!(big_int_hash(-7), -7);
        assert_eq!(big_int_hash(1 << 32), 1);
        assert_eq!(big_int_hash(1 << 64), 31 * 31);
    }
}
