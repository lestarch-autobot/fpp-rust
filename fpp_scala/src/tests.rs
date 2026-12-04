//! Hashes and iteration orders computed by a JVM.

use crate::collections::*;
use crate::hash::*;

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
