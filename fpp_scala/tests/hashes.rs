//! Differential test of [`fpp_scala::hash`] against the Scala runtime. The
//! cases come from `scripts/scala-oracle/hash-cases.py` and the expected
//! hashes from `scripts/scala-oracle/Hashes.java`, run on the Scala library
//! of the reference tools.

use fpp_scala::hash::*;

/// The hash of one case: the name of a hash and its arguments
fn hash(name: &str, args: &[&str]) -> i32 {
    let int = |arg: &&str| arg.parse::<i32>().unwrap();
    let ints = || args.iter().map(int).collect::<Vec<i32>>();
    match name {
        "mix" => mix(int(&args[0]), int(&args[1])),
        "mixLast" => mix_last(int(&args[0]), int(&args[1])),
        "finalize" => finalize_hash(int(&args[0]), int(&args[1])),
        "string" => {
            let hex = args.first().copied().unwrap_or("");
            let bytes = (0..hex.len())
                .step_by(2)
                .map(|i| u8::from_str_radix(&hex[i..i + 2], 16).unwrap())
                .collect();
            string_hash(&String::from_utf8(bytes).unwrap())
        }
        "product" => {
            let fields: Vec<i32> = args[1..].iter().map(int).collect();
            product_hash(args[0], &fields)
        }
        "tuple" => tuple_hash(&ints()),
        "some" => option_hash(Some(int(&args[0]))),
        "none" => option_hash(None),
        "list" => list_hash(&ints()),
        "vector" => indexed_seq_hash(&ints()),
        "map" => map_hash(args.iter().map(|entry| {
            let (key, value) = entry.split_once(':').unwrap();
            (key.parse().unwrap(), value.parse().unwrap())
        })),
        "long" => long_hash(args[0].parse().unwrap()),
        "double" => double_hash(f64::from_bits(u64::from_str_radix(args[0], 16).unwrap())),
        "boolean" => boolean_hash(args[0] == "true"),
        "bigint" => match args[0].parse::<i128>() {
            Ok(value) => big_int_hash(value),
            // Wider than `big_int_hash` takes: a `BigInt` hashes as its `BigInteger`
            Err(_) => big_integer_hash(args[0].starts_with('-'), args[0].trim_start_matches('-')),
        },
        "biginteger" => big_integer_hash(args[0].starts_with('-'), args[0].trim_start_matches('-')),
        _ => panic!("unknown hash {name}"),
    }
}

#[test]
fn hashes_are_those_of_the_scala_runtime() {
    let cases = include_str!("hashes.cases");
    let expected = include_str!("hashes.expected");
    assert_eq!(cases.lines().count(), expected.lines().count());
    for (case, expected) in cases.lines().zip(expected.lines()) {
        let words: Vec<&str> = case.split_whitespace().collect();
        let hash = hash(words[0], &words[1..]);
        assert_eq!(hash.to_string(), expected, "{case}");
    }
}
