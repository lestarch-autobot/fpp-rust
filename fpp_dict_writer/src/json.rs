//! A JSON value and its pretty-printer.
//!
//! The dictionary is built as a JSON value and printed once. The value type
//! mirrors `io.circe.Json`, the JSON library of the Scala implementation: an
//! object keeps its fields in insertion order, and [`Json::deep_merge`] and
//! [`Json::write`] behave like `Json.deepMerge` and `Printer.spaces2`.

use crate::number::JsonNumber;
use num_bigint::BigInt;
use std::io::{self, Write};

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
    Array(JsonArray),
    /// An object: its fields in insertion order, without duplicate keys.
    Object(Vec<(String, Json)>),
}

/// The elements of a JSON array, held as runs of equal elements.
///
/// The default value of an array type is one element repeated up to
/// 2^31 - 1 times, and arrays nest, so the number of elements of an array is
/// not bounded by the memory of the machine. A run stores its element once.
/// There is one representation of an array: adjacent runs hold different
/// elements, so equal arrays have equal runs.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct JsonArray {
    /// Each element with the number of times it is repeated, which is not
    /// zero.
    runs: Vec<(Json, usize)>,
}

impl JsonArray {
    /// Add `count` copies of `element` at the end.
    pub fn push_run(&mut self, element: Json, count: usize) {
        if count == 0 {
            return;
        }
        match self.runs.last_mut() {
            Some((last, last_count)) if *last == element => {
                // An array type has at most 2^31 - 1 elements, so two runs
                // of a 64-bit count do not overflow on any model that fits
                // on a disk; saturating keeps the value too large to write
                *last_count = last_count.saturating_add(count);
            }
            _ => self.runs.push((element, count)),
        }
    }

    /// The runs of equal elements, in order.
    pub fn runs(&self) -> &[(Json, usize)] {
        &self.runs
    }
}

impl FromIterator<Json> for JsonArray {
    fn from_iter<I: IntoIterator<Item = Json>>(elements: I) -> JsonArray {
        let mut array = JsonArray::default();
        for element in elements {
            array.push_run(element, 1);
        }
        array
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

    /// An array of the given elements.
    pub fn array(elements: impl IntoIterator<Item = Json>) -> Json {
        Json::Array(elements.into_iter().collect())
    }

    /// An array of `count` copies of `element`.
    pub fn repeat(element: Json, count: usize) -> Json {
        let mut array = JsonArray::default();
        array.push_run(element, count);
        Json::Array(array)
    }

    /// An array of strings.
    pub fn strings<S: Into<String>>(values: impl IntoIterator<Item = S>) -> Json {
        Json::array(values.into_iter().map(Json::string))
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

    /// Write the value to `out` in the format of `Printer.spaces2`, without
    /// building the text in memory.
    pub fn write(&self, out: &mut impl Write) -> io::Result<()> {
        self.write_at(0, &mut Text(out))
    }

    /// The length of the text that [`Self::write`] writes, in the time it
    /// takes to write each run of an array once.
    pub fn text_length(&self) -> TextLength {
        let mut length = TextLength::default();
        self.write_at(0, &mut length)
            .expect("counting does not fail");
        length
    }

    fn write_at<S: Sink>(&self, depth: usize, out: &mut S) -> io::Result<()> {
        match self {
            Json::Null => out.text(b"null"),
            Json::Bool(value) => out.text(value.to_string().as_bytes()),
            Json::Number(number) => out.text(number.to_string().as_bytes()),
            Json::String(value) => write_string(value, out),
            Json::Array(array) => write_array(array, depth, out),
            Json::Object(fields) => {
                out.text(b"{")?;
                new_line(depth + 1, out)?;
                for (i, (key, value)) in fields.iter().enumerate() {
                    if i > 0 {
                        out.text(b",")?;
                        new_line(depth + 1, out)?;
                    }
                    write_string(key, out)?;
                    out.text(b" : ")?;
                    value.write_at(depth + 1, out)?;
                }
                new_line(depth, out)?;
                out.text(b"}")
            }
        }
    }
}

/// The error of the Java runtime of the reference for a dictionary that is
/// too large: the text after `Exception in thread "main" `.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OutOfMemoryError(pub String);

/// The largest number of UTF-16 code units of a Java string of Latin-1
/// characters: `ArraysSupport.SOFT_MAX_ARRAY_LENGTH`.
const MAX_LATIN1_LENGTH: u128 = (1 << 31) - 9;

/// The largest number of UTF-16 code units of any other Java string, which
/// takes two bytes for each (`StringUTF16.MAX_LENGTH`).
const MAX_UTF16_LENGTH: u128 = (1 << 30) - 1;

impl Json {
    /// Check that the reference can print the value on some machine.
    ///
    /// The reference prints a dictionary into one Java string before it
    /// writes it, so a dictionary whose text is longer than a Java string
    /// can be ends the reference with an `OutOfMemoryError`, whatever the
    /// memory of the machine. Without this check the text would be written
    /// for as long as the disk has space. A dictionary that passes may still
    /// be too large for the heap of the Java runtime of a given machine;
    /// that limit is not a property of the model and is not reproduced.
    pub fn printable(&self) -> Result<(), OutOfMemoryError> {
        let length = self.text_length();
        let units = length.utf16_units;
        let message = if length.beyond_latin1 && units > MAX_UTF16_LENGTH {
            format!("UTF16 String size is {units}, should be less than {MAX_UTF16_LENGTH}")
        } else if units > MAX_LATIN1_LENGTH {
            "Required length exceeds implementation limit".to_string()
        } else {
            return Ok(());
        };
        Err(OutOfMemoryError(format!(
            "java.lang.OutOfMemoryError: {message}"
        )))
    }
}

/// Where the printer writes: a file, or a counter of what a file would
/// receive.
trait Sink {
    /// Write UTF-8 text; a character is not split between two calls.
    fn text(&mut self, text: &[u8]) -> io::Result<()>;

    /// Write `count` times what `write` writes.
    fn repeat(
        &mut self,
        count: usize,
        write: impl Fn(&mut Self) -> io::Result<()>,
    ) -> io::Result<()>;
}

/// The sink that writes the text.
struct Text<'a, W: Write>(&'a mut W);

impl<W: Write> Sink for Text<'_, W> {
    fn text(&mut self, text: &[u8]) -> io::Result<()> {
        self.0.write_all(text)
    }

    fn repeat(
        &mut self,
        count: usize,
        write: impl Fn(&mut Self) -> io::Result<()>,
    ) -> io::Result<()> {
        (0..count).try_for_each(|_| write(self))
    }
}

/// The length of a text as the Java runtime of the reference measures it.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct TextLength {
    /// The number of UTF-16 code units; `u128::MAX` if it is larger.
    pub utf16_units: u128,
    /// Whether a character is outside of Latin-1, so that a Java string
    /// holds the text in two bytes per code unit.
    pub beyond_latin1: bool,
}

impl Sink for TextLength {
    fn text(&mut self, text: &[u8]) -> io::Result<()> {
        // One unit per character, two for a character of four bytes
        let units = text.iter().filter(|byte| **byte & 0xC0 != 0x80).count()
            + text.iter().filter(|byte| **byte >= 0xF0).count();
        self.utf16_units = self.utf16_units.saturating_add(units as u128);
        // A character above U+00FF starts with a byte above 0xC3
        self.beyond_latin1 |= text.iter().any(|byte| *byte > 0xC3);
        Ok(())
    }

    fn repeat(
        &mut self,
        count: usize,
        write: impl Fn(&mut Self) -> io::Result<()>,
    ) -> io::Result<()> {
        if count > 0 {
            let before = self.utf16_units;
            write(self)?;
            let once = self.utf16_units.saturating_sub(before);
            let rest = once.saturating_mul(count as u128 - 1);
            self.utf16_units = self.utf16_units.saturating_add(rest);
        }
        Ok(())
    }
}

/// Write an array; an empty array has a line break between its brackets.
fn write_array<S: Sink>(array: &JsonArray, depth: usize, out: &mut S) -> io::Result<()> {
    out.text(b"[")?;
    for (i, (element, count)) in array.runs().iter().enumerate() {
        let write_element = |separated: bool, out: &mut S| {
            if separated {
                out.text(b",")?;
            }
            new_line(depth + 1, out)?;
            element.write_at(depth + 1, out)
        };
        let first = usize::from(i == 0);
        if i == 0 {
            write_element(false, out)?;
        }
        out.repeat(*count - first, |out| write_element(true, out))?;
    }
    new_line(depth, out)?;
    out.text(b"]")
}

/// Add a field to an object as `JsonObject.add` does: a new key goes to the
/// end, an existing key keeps its position.
fn add(object: &mut Vec<(String, Json)>, key: String, value: Json) {
    match object.iter_mut().find(|(k, _)| *k == key) {
        Some(field) => field.1 = value,
        None => object.push((key, value)),
    }
}

fn new_line(depth: usize, out: &mut impl Sink) -> io::Result<()> {
    out.text(b"\n")?;
    (0..depth).try_for_each(|_| out.text(b"  "))
}

/// Write a string literal. Control characters without a short escape are
/// written as `\uXXXX`; everything else is written as is.
fn write_string(value: &str, out: &mut impl Sink) -> io::Result<()> {
    out.text(b"\"")?;
    let mut buffer = [0; 4];
    for c in value.chars() {
        match c {
            '"' => out.text(b"\\\"")?,
            '\\' => out.text(b"\\\\")?,
            '\u{8}' => out.text(b"\\b")?,
            '\u{c}' => out.text(b"\\f")?,
            '\n' => out.text(b"\\n")?,
            '\r' => out.text(b"\\r")?,
            '\t' => out.text(b"\\t")?,
            c if c.is_control() => out.text(format!("\\u{:04x}", c as u32).as_bytes())?,
            c => out.text(c.encode_utf8(&mut buffer).as_bytes())?,
        }
    }
    out.text(b"\"")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn prints_like_circe_spaces2() {
        let json = Json::obj([
            ("a", Json::array([])),
            ("b", Json::array([Json::int(1), Json::Bool(true)])),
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

    #[test]
    fn a_repetition_is_the_array_of_its_copies() {
        let copies = |count| Json::array(vec![Json::int(7); count]);
        for count in [0, 1, 2, 3, 5] {
            let repeat = Json::repeat(Json::int(7), count);
            assert_eq!(repeat, copies(count));
        }
        assert_ne!(Json::repeat(Json::int(7), 2), copies(3));
        assert_eq!(Json::repeat(Json::Null, 0), Json::array([]));
        // Adjacent runs of one element are one run
        let mut array = JsonArray::default();
        array.push_run(Json::int(7), 2);
        array.push_run(Json::int(7), 3);
        array.push_run(Json::int(8), 1);
        assert_eq!(array.runs(), [(Json::int(7), 5), (Json::int(8), 1)]);
    }

    #[test]
    fn the_length_of_the_text_is_computed_without_writing_it() {
        let nested = Json::repeat(
            Json::obj([("k\u{e9}", Json::repeat(Json::string("\n\u{1}"), 3))]),
            4,
        );
        let mixed = Json::array([Json::int(1), Json::int(1), Json::Null, Json::int(1)]);
        for json in [nested, mixed, Json::repeat(Json::Null, 0), Json::Null] {
            let length = json.text_length();
            assert_eq!(
                length.utf16_units,
                json.print().encode_utf16().count() as u128
            );
            assert!(!length.beyond_latin1);
        }
        let snowman = Json::string("\u{2603}\u{1f600}").text_length();
        assert_eq!((snowman.utf16_units, snowman.beyond_latin1), (5, true));
        // Larger than any machine: computed, not written
        let huge = Json::repeat(Json::repeat(Json::int(0), usize::MAX), usize::MAX);
        assert_eq!(huge.text_length().utf16_units, u128::MAX);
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
