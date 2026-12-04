//! A JSON value and its pretty-printer.
//!
//! The dictionary is built as a JSON value and printed once. The value type
//! mirrors `io.circe.Json`, the JSON library of the Scala implementation: an
//! object keeps its fields in insertion order, and [`Json::deep_merge`] and
//! [`Json::print`] behave like `Json.deepMerge` and `Printer.spaces2`.

use crate::number::JsonNumber;
use num_bigint::BigInt;

/// A JSON value.
#[derive(Clone, Debug, PartialEq)]
pub enum Json {
    /// `null`.
    Null,
    /// `true` or `false`.
    Bool(bool),
    /// A number.
    Number(JsonNumber),
    /// A string.
    String(String),
    /// An array.
    Array(Vec<Json>),
    /// An object: its fields in insertion order, without duplicate keys.
    Object(Vec<(String, Json)>),
}

impl Json {
    /// An object with the given fields. A repeated key keeps its first
    /// position and takes its last value.
    pub fn obj<K: Into<String>>(fields: impl IntoIterator<Item = (K, Json)>) -> Json {
        let mut object = Vec::new();
        for (key, value) in fields {
            add(&mut object, key.into(), value);
        }
        Json::Object(object)
    }

    /// A string value.
    pub fn string(value: impl Into<String>) -> Json {
        Json::String(value.into())
    }

    /// An integer value.
    pub fn int(value: impl Into<BigInt>) -> Json {
        Json::Number(JsonNumber::Integer(value.into()))
    }

    /// A floating-point value; `null` if it is not finite.
    pub fn double(value: f64) -> Json {
        if value.is_finite() {
            Json::Number(JsonNumber::Double(value))
        } else {
            Json::Null
        }
    }

    /// An array of strings.
    pub fn strings<S: Into<String>>(values: impl IntoIterator<Item = S>) -> Json {
        Json::Array(values.into_iter().map(Json::string).collect())
    }

    /// Merge `self` into `that`: the result has the fields of `that`, in
    /// their order, followed by the fields only `self` has. For a field of
    /// both, the values are merged in the same way. Unless both are objects,
    /// the result is `that`.
    pub fn deep_merge(self, that: Json) -> Json {
        match (self, that) {
            (Json::Object(lhs), Json::Object(mut rhs)) => {
                for (key, value) in lhs {
                    let merged = match rhs.iter().find(|(k, _)| *k == key) {
                        Some((_, r)) => value.deep_merge(r.clone()),
                        None => value,
                    };
                    add(&mut rhs, key, merged);
                }
                Json::Object(rhs)
            }
            (_, that) => that,
        }
    }

    /// The object `{ key: value }` merged into `self`: `self` with the field
    /// `key` added at the end.
    pub fn with_field(self, key: &str, value: Json) -> Json {
        Json::obj([(key, value)]).deep_merge(self)
    }

    /// Print the value indented by two spaces, as `Printer.spaces2` does.
    pub fn print(&self) -> String {
        let mut out = String::new();
        self.print_at(0, &mut out);
        out
    }

    fn print_at(&self, depth: usize, out: &mut String) {
        match self {
            Json::Null => out.push_str("null"),
            Json::Bool(value) => out.push_str(if *value { "true" } else { "false" }),
            Json::Number(number) => out.push_str(&number.to_string()),
            Json::String(value) => print_string(value, out),
            Json::Array(elements) if elements.is_empty() => {
                out.push('[');
                new_line(depth, out);
                out.push(']');
            }
            Json::Array(elements) => {
                out.push('[');
                for (i, element) in elements.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    new_line(depth + 1, out);
                    element.print_at(depth + 1, out);
                }
                new_line(depth, out);
                out.push(']');
            }
            Json::Object(fields) => {
                out.push('{');
                new_line(depth + 1, out);
                for (i, (key, value)) in fields.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                        new_line(depth + 1, out);
                    }
                    print_string(key, out);
                    out.push_str(" : ");
                    value.print_at(depth + 1, out);
                }
                new_line(depth, out);
                out.push('}');
            }
        }
    }
}

/// Add a field to an object as `JsonObject.add` does: a new key goes to the
/// end, an existing key keeps its position.
fn add(object: &mut Vec<(String, Json)>, key: String, value: Json) {
    match object.iter_mut().find(|(k, _)| *k == key) {
        Some(field) => field.1 = value,
        None => object.push((key, value)),
    }
}

fn new_line(depth: usize, out: &mut String) {
    out.push('\n');
    for _ in 0..depth {
        out.push_str("  ");
    }
}

/// Print a string literal. Control characters without a short escape are
/// written as `\uXXXX`; everything else is written as is.
fn print_string(value: &str, out: &mut String) {
    out.push('"');
    for c in value.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\u{8}' => out.push_str("\\b"),
            '\u{c}' => out.push_str("\\f"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if c.is_control() => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn prints_like_circe_spaces2() {
        let json = Json::obj([
            ("a", Json::Array(vec![])),
            ("b", Json::Array(vec![Json::int(1), Json::Bool(true)])),
            ("c", Json::obj::<&str>([])),
            ("d", Json::string("x\"y\n\u{1}\u{7f}é")),
            ("e", Json::Null),
        ]);
        assert_eq!(
            json.print(),
            "{\n  \"a\" : [\n  ],\n  \"b\" : [\n    1,\n    true\n  ],\n  \"c\" : {\n    \n  },\n  \
             \"d\" : \"x\\\"y\\n\\u0001\\u007fé\",\n  \"e\" : null\n}"
        );
    }

    /// Strings with the output of the Circe printer, computed by a JVM.
    #[test]
    fn strings_print_like_circe() {
        let cases = [
            ("", r#""""#),
            ("é \u{2603} \u{1f600}", "\"é \u{2603} \u{1f600}\""),
            ("quote\"back\\slash", r#""quote\"back\\slash""#),
            ("tab\tnl\ncr\rbs\u{8}ff\u{c}", r#""tab\tnl\ncr\rbs\bff\f""#),
            (
                "\0\u{1}\u{1f}\u{7f}\u{80}\u{9f}\u{a0}",
                "\"\\u0000\\u0001\\u001f\\u007f\\u0080\\u009f\u{a0}\"",
            ),
            (
                "</script>\u{2028}\u{2029}a/b",
                "\"</script>\u{2028}\u{2029}a/b\"",
            ),
        ];
        for (string, expected) in cases {
            assert_eq!(Json::string(string).print(), expected, "{string:?}");
        }
    }

    #[test]
    fn deep_merge_appends_new_fields_and_keeps_positions() {
        let json = Json::obj([("a", Json::int(1)), ("b", Json::int(2))]);
        assert_eq!(
            json.clone().with_field("c", Json::int(3)),
            Json::obj([
                ("a", Json::int(1)),
                ("b", Json::int(2)),
                ("c", Json::int(3))
            ])
        );
        assert_eq!(json.clone().with_field("a", Json::int(3)), json);
        let low = Json::obj([("limits", Json::obj([("low", Json::int(1))]))]);
        let high = Json::obj([("limits", Json::obj([("high", Json::int(2))]))]);
        assert_eq!(
            low.deep_merge(high),
            Json::obj([(
                "limits",
                Json::obj([("high", Json::int(2)), ("low", Json::int(1))])
            )])
        );
    }
}
