//! Hash codes of the Scala and Java runtimes: `scala.util.hashing.MurmurHash3`
//! as the Scala 3 compiler and the collections use it, and the `hashCode` of
//! the Java classes involved.
//!
//! All hashes are 32-bit integers with wrapping arithmetic, as on the JVM.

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

/// The hash of an indexed sequence (`MurmurHash3.indexedSeqHash` with the
/// sequence seed), given the hashes of its elements.
pub fn indexed_seq_hash(hashes: &[i32]) -> i32 {
    indexed_seq_hash_of(hashes.iter().copied())
}

/// [`indexed_seq_hash`] of the hashes that an iterator yields, for a
/// sequence that is too long to hold in memory.
pub fn indexed_seq_hash_of(mut hashes: impl Iterator<Item = i32>) -> i32 {
    let seed = string_hash("Seq");
    let Some(initial) = hashes.next() else {
        return finalize_hash(seed, 0);
    };
    let h0 = mix(seed, initial);
    let Some(second) = hashes.next() else {
        return finalize_hash(h0, 1);
    };
    let range_diff = second.wrapping_sub(initial);
    let mut h = h0;
    let mut prev = second;
    let mut length = 2i32;
    while let Some(hash) = hashes.next() {
        h = mix(h, prev);
        length = length.wrapping_add(1);
        if range_diff != hash.wrapping_sub(prev) || range_diff == 0 {
            h = mix(h, hash);
            for hash in hashes {
                h = mix(h, hash);
                length = length.wrapping_add(1);
            }
            return finalize_hash(h, length);
        }
        prev = hash;
    }
    // The hashes form an arithmetic progression: hash it as a range
    avalanche(mix(mix(h0, range_diff), prev))
}

/// The hash of a map (`MurmurHash3.mapHash`), given the hashes of the keys
/// and values of its entries.
pub fn map_hash(entries: impl IntoIterator<Item = (i32, i32)>) -> i32 {
    let (mut a, mut b, mut c, mut n) = (0i32, 0i32, 1i32, 0i32);
    for (key_hash, value_hash) in entries {
        let h = tuple_hash(&[key_hash, value_hash]);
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
///
/// The API documentation does not say how the hash is computed. This is what
/// a running Java runtime is seen to answer (`scripts/scala-oracle`,
/// `tests/hashes.cases`): the 32-bit digits of the magnitude, from the most
/// significant one, are the coefficients of a polynomial in 31, as the
/// characters of a string are in `String.hashCode`, and the hash of a
/// negative integer is the negation of the hash of its magnitude.
pub fn big_integer_hash(negative: bool, digits: &str) -> i32 {
    let hash = magnitude(digits).iter().rev().fold(0i32, |hash, digit| {
        hash.wrapping_mul(31).wrapping_add(*digit as i32)
    });
    if negative { hash.wrapping_neg() } else { hash }
}

/// The digits in base 2^32 of the natural number with the given decimal
/// digits, least significant first and without leading zeros.
fn magnitude(digits: &str) -> Vec<u32> {
    let mut magnitude: Vec<u32> = Vec::new();
    for digit in digits.bytes() {
        let mut carry = u64::from(digit - b'0');
        for word in &mut magnitude {
            let value = u64::from(*word) * 10 + carry;
            *word = value as u32;
            carry = value >> 32;
        }
        if carry != 0 {
            magnitude.push(carry as u32);
        }
    }
    magnitude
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

/// The hash of a case class or tuple (`MurmurHash3.productHash`), given its
/// name (`productPrefix`) and the hashes of its fields. A case class without
/// fields hashes as its name.
pub fn product_hash(prefix: &str, fields: &[i32]) -> i32 {
    if fields.is_empty() {
        return string_hash(prefix);
    }
    let h = fields
        .iter()
        .fold(mix(PRODUCT_SEED, string_hash(prefix)), |h, field| {
            mix(h, *field)
        });
    finalize_hash(h, fields.len() as i32)
}

/// The hash of a case object: the hash of its name, whatever its `toString`.
pub fn case_object_hash(name: &str) -> i32 {
    string_hash(name)
}

/// The hash of a tuple, given the hashes of its elements.
pub fn tuple_hash(elements: &[i32]) -> i32 {
    product_hash(&format!("Tuple{}", elements.len()), elements)
}

/// The hash of an `Option`, given the hash of its value.
pub fn option_hash(value: Option<i32>) -> i32 {
    match value {
        Some(value) => product_hash("Some", &[value]),
        None => case_object_hash("None"),
    }
}

/// `java.lang.Boolean.hashCode`.
pub fn boolean_hash(value: bool) -> i32 {
    if value { 1231 } else { 1237 }
}

/// The hash of a `List` (`MurmurHash3.listHash`), given the hashes of its
/// elements: sequences with equal elements have equal hashes, whatever their
/// class.
pub fn list_hash(hashes: &[i32]) -> i32 {
    indexed_seq_hash(hashes)
}

/// The hash a Scala hash collection derives from the hash code of an element
/// (`scala.collection.Hashing.improve`).
pub(crate) fn improve(hcode: i32) -> u32 {
    let hcode = hcode as u32;
    let mut h = hcode.wrapping_add(!(hcode << 9));
    h ^= h >> 14;
    h = h.wrapping_add(h << 4);
    h ^ (h >> 10)
}

/// The hash of a `Long` (`Statics.longHash`): that of the `Int` of the same
/// value if there is one
pub fn long_hash(value: i64) -> i32 {
    match i32::try_from(value) {
        Ok(int) => int,
        Err(_) => (value ^ ((value as u64) >> 32) as i64) as i32,
    }
}

/// The hash of a `Double` (`Statics.doubleHash`): that of the `Int`, `Long`
/// or `Float` of the same value if there is one
pub fn double_hash(value: f64) -> i32 {
    // Conversions saturate and map NaN to zero in Rust as on the JVM
    let int = value as i32;
    if f64::from(int) == value {
        return int;
    }
    let long = value as i64;
    if long as f64 == value {
        return (long ^ ((long as u64) >> 32) as i64) as i32;
    }
    let float = value as f32;
    if f64::from(float) == value {
        return float.to_bits() as i32;
    }
    let bits = if value.is_nan() {
        0x7ff8_0000_0000_0000
    } else {
        value.to_bits()
    };
    (bits ^ (bits >> 32)) as i32
}
