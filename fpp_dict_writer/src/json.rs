//! A JSON value and its pretty-printer.
//!
//! The dictionary is built as a JSON value and printed once. The value type
//! mirrors `io.circe.Json`, the JSON library of the Scala implementation: an
//! object keeps its fields in insertion order, and [`Json::deep_merge`] and
//! [`Json::print`] behave like `Json.deepMerge` and `Printer.spaces2`.

use crate::number::JsonNumber;
use num_bigint::BigInt;
use std::io::{self, Write};

/// A JSON value.
#[derive(Clone, Debug)]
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
    /// An array of `count` copies of one element. It is the same value as
    /// the [`Json::Array`] of these copies (equal to it, with the same hash
    /// and the same text), in constant space: the size of a member array of
    /// a struct is not bounded by the memory of the machine.
    Repeat(Box<Json>, usize),
    /// An object: its fields in insertion order, without duplicate keys.
    Object(Vec<(String, Json)>),
}

impl PartialEq for Json {
    fn eq(&self, other: &Json) -> bool {
        match (self, other) {
            (Json::Null, Json::Null) => true,
            (Json::Bool(a), Json::Bool(b)) => a == b,
            (Json::Number(a), Json::Number(b)) => a == b,
            (Json::String(a), Json::String(b)) => a == b,
            (Json::Object(a), Json::Object(b)) => a == b,
            (Json::Array(a), Json::Array(b)) => a == b,
            (Json::Repeat(a, n), Json::Repeat(b, m)) => n == m && (*n == 0 || a == b),
            (Json::Array(elements), Json::Repeat(element, count))
            | (Json::Repeat(element, count), Json::Array(elements)) => {
                elements.len() == *count && elements.iter().all(|e| e == &**element)
            }
            _ => false,
        }
    }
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
    #[cfg(test)]
    pub fn print(&self) -> String {
        let mut out = Vec::new();
        self.write(&mut out)
            .expect("writing to memory does not fail");
        String::from_utf8(out).expect("the printer writes UTF-8")
    }

    /// Write the value to `out` in the format of [`Self::print`], without
    /// building the text in memory.
    pub fn write(&self, out: &mut impl Write) -> io::Result<()> {
        self.write_at(0, out)
    }

    fn write_at(&self, depth: usize, out: &mut impl Write) -> io::Result<()> {
        match self {
            Json::Null => out.write_all(b"null"),
            Json::Bool(value) => write!(out, "{value}"),
            Json::Number(number) => write!(out, "{number}"),
            Json::String(value) => write_string(value, out),
            Json::Array(elements) => write_array(elements.iter(), depth, out),
            Json::Repeat(element, count) => {
                write_array(std::iter::repeat_n(&**element, *count), depth, out)
            }
            Json::Object(fields) => {
                out.write_all(b"{")?;
                new_line(depth + 1, out)?;
                for (i, (key, value)) in fields.iter().enumerate() {
                    if i > 0 {
                        out.write_all(b",")?;
                        new_line(depth + 1, out)?;
                    }
                    write_string(key, out)?;
                    out.write_all(b" : ")?;
                    value.write_at(depth + 1, out)?;
                }
                new_line(depth, out)?;
                out.write_all(b"}")
            }
        }
    }
}

/// Write an array of the given elements; an empty array has a line break
/// between its brackets.
fn write_array<'a>(
    elements: impl Iterator<Item = &'a Json>,
    depth: usize,
    out: &mut impl Write,
) -> io::Result<()> {
    out.write_all(b"[")?;
    for (i, element) in elements.enumerate() {
        if i > 0 {
            out.write_all(b",")?;
        }
        new_line(depth + 1, out)?;
        element.write_at(depth + 1, out)?;
    }
    new_line(depth, out)?;
    out.write_all(b"]")
}

/// Add a field to an object as `JsonObject.add` does: a new key goes to the
/// end, an existing key keeps its position.
fn add(object: &mut Vec<(String, Json)>, key: String, value: Json) {
    match object.iter_mut().find(|(k, _)| *k == key) {
        Some(field) => field.1 = value,
        None => object.push((key, value)),
    }
}

fn new_line(depth: usize, out: &mut impl Write) -> io::Result<()> {
    out.write_all(b"\n")?;
    (0..depth).try_for_each(|_| out.write_all(b"  "))
}

/// Write a string literal. Control characters without a short escape are
/// written as `\uXXXX`; everything else is written as is.
fn write_string(value: &str, out: &mut impl Write) -> io::Result<()> {
    out.write_all(b"\"")?;
    for c in value.chars() {
        match c {
            '"' => out.write_all(b"\\\"")?,
            '\\' => out.write_all(b"\\\\")?,
            '\u{8}' => out.write_all(b"\\b")?,
            '\u{c}' => out.write_all(b"\\f")?,
            '\n' => out.write_all(b"\\n")?,
            '\r' => out.write_all(b"\\r")?,
            '\t' => out.write_all(b"\\t")?,
            c if c.is_control() => write!(out, "\\u{:04x}", c as u32)?,
            c => write!(out, "{c}")?,
        }
    }
    out.write_all(b"\"")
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
    fn a_repetition_is_the_array_of_its_copies() {
        let copies = |count| Json::Array(vec![Json::int(7); count]);
        let repeat = |count| Json::Repeat(Box::new(Json::int(7)), count);
        for count in [0, 1, 2, 3, 5] {
            assert_eq!(repeat(count), copies(count));
            assert_eq!(copies(count), repeat(count));
            assert_eq!(repeat(count).print(), copies(count).print());
            assert_eq!(
                crate::json_hash::json_hash(&repeat(count)),
                crate::json_hash::json_hash(&copies(count))
            );
        }
        assert_ne!(repeat(2), copies(3));
        assert_ne!(repeat(2), Json::Array(vec![Json::int(7), Json::int(8)]));
        assert_eq!(repeat(0), Json::Repeat(Box::new(Json::Null), 0));
    }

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
