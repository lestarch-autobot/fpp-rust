//! Hash codes and hash-collection iteration order of the Scala runtime.
//!
//! The Scala implementation keeps parts of its data in immutable hash
//! sets and maps, and writes them in iteration order. That order is a pure
//! function of the hash codes of the elements, so it is reproduced here: the
//! hash functions of `scala.util.hashing.MurmurHash3` and of the Java classes
//! involved, and the iteration order of `scala.collection.immutable.HashSet`
//! and `HashMap` (compressed hash-array mapped prefix trees).

/// The seed of case class hashes (`MurmurHash3.productSeed`).
pub const PRODUCT_SEED: i32 = 0xcafe_babe_u32 as i32;

/// `MurmurHash3.mix`.
pub fn mix(hash: i32, data: i32) -> i32 {
    let h = mix_last(hash, data).rotate_left(13);
    h.wrapping_mul(5).wrapping_add(0xe654_6b64_u32 as i32)
}

/// `MurmurHash3.mixLast`.
pub fn mix_last(hash: i32, data: i32) -> i32 {
    let k = data
        .wrapping_mul(0xcc9e_2d51_u32 as i32)
        .rotate_left(15)
        .wrapping_mul(0x1b87_3593);
    hash ^ k
}

/// `MurmurHash3.finalizeHash`.
pub fn finalize_hash(hash: i32, length: i32) -> i32 {
    avalanche(hash ^ length)
}

fn avalanche(hash: i32) -> i32 {
    let mut h = hash as u32;
    h ^= h >> 16;
    h = h.wrapping_mul(0x85eb_ca6b);
    h ^= h >> 13;
    h = h.wrapping_mul(0xc2b2_ae35);
    h ^= h >> 16;
    h as i32
}

/// `java.lang.String.hashCode`.
pub fn string_hash(s: &str) -> i32 {
    s.encode_utf16()
        .fold(0i32, |h, unit| h.wrapping_mul(31).wrapping_add(unit as i32))
}

/// The hash of a case class with one field (`MurmurHash3.caseClassHash`),
/// given the name of the class and the hash of the field.
pub fn case_class_hash(name: &str, field_hash: i32) -> i32 {
    let h = mix(PRODUCT_SEED, string_hash(name));
    finalize_hash(mix(h, field_hash), 1)
}

/// The hash of an indexed sequence (`MurmurHash3.indexedSeqHash` with the
/// sequence seed), given the hashes of its elements.
pub fn indexed_seq_hash(hashes: &[i32]) -> i32 {
    let seed = string_hash("Seq");
    match hashes {
        [] => finalize_hash(seed, 0),
        [only] => finalize_hash(mix(seed, *only), 1),
        [initial, second, rest @ ..] => {
            let h0 = mix(seed, *initial);
            let range_diff = second.wrapping_sub(*initial);
            let mut h = h0;
            let mut prev = *second;
            for (i, hash) in rest.iter().enumerate() {
                h = mix(h, prev);
                if range_diff != hash.wrapping_sub(prev) || range_diff == 0 {
                    h = rest[i..].iter().fold(h, |h, hash| mix(h, *hash));
                    return finalize_hash(h, hashes.len() as i32);
                }
                prev = *hash;
            }
            // The hashes form an arithmetic progression: hash it as a range
            avalanche(mix(mix(h0, range_diff), prev))
        }
    }
}

/// The hash of a map (`MurmurHash3.mapHash`), given the hashes of the keys
/// and values of its entries.
pub fn map_hash(entries: impl IntoIterator<Item = (i32, i32)>) -> i32 {
    let (mut a, mut b, mut c, mut n) = (0i32, 0i32, 1i32, 0i32);
    for (key_hash, value_hash) in entries {
        let h = mix(PRODUCT_SEED, string_hash("Tuple2"));
        let h = finalize_hash(mix(mix(h, key_hash), value_hash), 2);
        a = a.wrapping_add(h);
        b ^= h;
        c = c.wrapping_mul(h | 1);
        n += 1;
    }
    let h = mix(mix(string_hash("Map"), a), b);
    finalize_hash(mix_last(h, c), n)
}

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

#[cfg(test)]
mod tests {
    use super::*;

    /// Strings with their `String.hashCode`, computed by a JVM. The hash is
    /// over UTF-16 code units, so a character outside the basic plane counts
    /// as two.
    #[test]
    fn string_hashes_match_java() {
        let cases = [
            ("", 0),
            ("a", 97),
            ("abc", 96354),
            ("FW_FIXED_LENGTH_STRING_SIZE", -605144561),
            ("Fw.DpCfg.ProcType", 1934211971),
            ("Aa", 2112),
            ("BB", 2112),
            ("é", 233),
            ("\u{2603} snow", -549517952),
            ("\u{1f600} smile", -1559691765),
            ("quote\"back\\slash", 310988782),
            ("tab\tnl\ncr\rbs\u{8}ff\u{c}", -1150308965),
            ("\0\u{1}\u{1f}\u{7f}\u{80}\u{9f}\u{a0}", 61169856),
            ("</script>\u{2028}\u{2029}", -838922495),
        ];
        for (string, expected) in cases {
            assert_eq!(string_hash(string), expected, "{string:?}");
        }
    }

    /// Integers with the hash of the `scala.math.BigInt`, computed by a JVM.
    #[test]
    fn big_int_hashes_match_scala() {
        let cases: [(i128, i32); 16] = [
            (0, 0),
            (1, 1),
            (-1, -1),
            (2147483647, 2147483647),
            (-2147483648, -2147483648),
            (2147483648, -2147483648),
            (-2147483649, -2147483648),
            (4294967295, -1),
            (9223372036854775807, -2147483648),
            (-9223372036854775808, -2147483648),
            (9223372036854775808, -2147483648),
            (-9223372036854775809, 2147483647),
            (18446744073709551615, -32),
            (170141183460469231731687303715884105727, 2147452864),
            (-170141183460469231731687303715884105728, -2147483648),
            (123456789012345678901234567890, 1915528825),
        ];
        for (value, expected) in cases {
            assert_eq!(big_int_hash(value), expected, "{value}");
        }
    }

    /// Integers in insertion order, with the iteration order of the Scala
    /// immutable `HashSet` and of the Scala immutable `Set` that hold them,
    /// computed by a JVM. An integer is its own hash.
    #[test]
    fn collections_iterate_like_scala() {
        let cases: [(&[i32], &[i32], &[i32]); 5] = [
            (&[1, 2], &[1, 2], &[1, 2]),
            (&[2, 1], &[1, 2], &[2, 1]),
            (&[33, 1, 65], &[1, 33, 65], &[33, 1, 65]),
            (
                &[0, 32, 1024, 31, 63, -1],
                &[32, 31, 1024, 0, 63, -1],
                &[32, 31, 1024, 0, 63, -1],
            ),
            (
                &[
                    5,
                    4,
                    3,
                    2,
                    1,
                    0,
                    -1,
                    -2,
                    -3,
                    100000,
                    1048576,
                    1048608,
                    i32::MIN,
                    i32::MAX,
                ],
                &[
                    5,
                    -3,
                    1,
                    100000,
                    2,
                    1048608,
                    3,
                    1048576,
                    0,
                    i32::MIN,
                    i32::MAX,
                    -1,
                    4,
                    -2,
                ],
                &[
                    5,
                    -3,
                    1,
                    100000,
                    2,
                    1048608,
                    3,
                    1048576,
                    0,
                    i32::MIN,
                    i32::MAX,
                    -1,
                    4,
                    -2,
                ],
            ),
        ];
        for (elements, hash_set, set) in cases {
            assert_eq!(hash_set_order(elements.to_vec(), |i| *i), hash_set);
            assert_eq!(collection_order(elements.to_vec(), |i| *i), set);
        }
    }

    #[test]
    fn elements_with_equal_hashes_stay_in_insertion_order() {
        let elements = vec![("b", 7), ("a", 7), ("c", 7)];
        assert_eq!(hash_set_order(elements.clone(), |e| e.1), elements);
    }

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
