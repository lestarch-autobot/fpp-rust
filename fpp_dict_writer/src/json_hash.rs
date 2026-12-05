//! The hash code of a JSON value, as `io.circe.Json.hashCode` computes it.
//!
//! The Scala implementation collects the type definitions and the constants
//! of a dictionary in a set of JSON values, so their order in the dictionary
//! is given by these hash codes.

use crate::json::Json;
use crate::number::JsonNumber;
use fpp_scala::hash::{
    big_integer_hash, boolean_hash, indexed_seq_hash, indexed_seq_hash_of, map_hash, product_hash,
    string_hash,
};

/// `Json.hashCode`.
pub fn json_hash(json: &Json) -> i32 {
    match json {
        Json::Null => string_hash("JNull"),
        Json::Bool(value) => product_hash("JBoolean", &[boolean_hash(*value)]),
        Json::Number(number) => product_hash("JNumber", &[number_hash(number)]),
        Json::String(value) => product_hash("JString", &[string_hash(value)]),
        Json::Array(elements) => {
            let hashes: Vec<i32> = elements.iter().map(json_hash).collect();
            product_hash("JArray", &[indexed_seq_hash(&hashes)])
        }
        Json::Repeat(element, count) => {
            let hashes = std::iter::repeat_n(json_hash(element), *count);
            product_hash("JArray", &[indexed_seq_hash_of(hashes)])
        }
        Json::Object(fields) => {
            let entries = fields
                .iter()
                .map(|(key, value)| (string_hash(key), json_hash(value)));
            product_hash("JObject", &[map_hash(entries)])
        }
    }
}

/// `JsonNumber.hashCode`: the hash of the number in the form
/// `unscaled * 10^-scale` without trailing zeros.
fn number_hash(number: &JsonNumber) -> i32 {
    match number.sig_and_exp() {
        Some((negative, unscaled, scale)) => {
            let scale_hash = big_integer_hash(scale < 0, &scale.unsigned_abs().to_string());
            scale_hash.wrapping_add(big_integer_hash(negative, &unscaled))
        }
        None => match number {
            // The hash of the double -0.0
            JsonNumber::Double(value) if value.is_sign_negative() => i32::MIN,
            _ => 0,
        },
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use fpp_scala::collections::collection_order;

    /// JSON values with the hash codes that circe 0.14.3 on Scala 3.9.0
    /// computes for them.
    fn reference_hashes() -> Vec<(Json, i32)> {
        let ints = |values: &[i64]| Json::Array(values.iter().map(|v| Json::int(*v)).collect());
        vec![
            (Json::Null, 70780145),
            (Json::Bool(true), 187229726),
            (Json::Bool(false), 1154023614),
            (Json::string("abc"), 2096327600),
            (Json::string(""), 1687755094),
            (Json::int(0), 359995475),
            (Json::int(1), 1509059564),
            (Json::int(-7), 1220721762),
            (Json::int(1200), 410201346),
            (Json::double(2.5), -1280049077),
            (Json::double(1.0e10), -732772278),
            (Json::int(123456789012345678901234567890_i128), -1356821820),
            (ints(&[]), -1933030536),
            (ints(&[1]), -1681002062),
            (ints(&[1, 2, 3]), 167785),
            (
                Json::Array(vec![
                    Json::int(1),
                    Json::int(2),
                    Json::int(4),
                    Json::string("x"),
                ]),
                -1421654740,
            ),
            (Json::obj::<&str>([]), 1937522024),
            (Json::obj([("a", Json::int(1))]), -53492400),
            (
                Json::obj([
                    ("a", Json::int(1)),
                    ("b", Json::Array(vec![Json::Bool(true), Json::Null])),
                    ("c", Json::obj([("d", Json::string("é"))])),
                ]),
                -452310613,
            ),
            (Json::double(0.001), -696440590),
            (Json::int(4294967296_i64), -965253096),
            (Json::double(-0.0), 1780532012),
        ]
    }

    #[test]
    fn hashes_match_circe() {
        for (json, expected) in reference_hashes() {
            assert_eq!(json_hash(&json), expected, "{json:?}");
        }
    }

    #[test]
    fn set_order_matches_scala() {
        let indices: Vec<usize> = (0..reference_hashes().len()).collect();
        let hashes = reference_hashes();
        let order = collection_order(indices, |i| hashes[*i].1);
        assert_eq!(
            order,
            [
                2, 19, 11, 0, 1, 13, 4, 10, 21, 16, 5, 20, 8, 3, 12, 9, 7, 14, 15, 18, 17, 6
            ]
        );
    }
}
