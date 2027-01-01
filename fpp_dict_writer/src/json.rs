//! A JSON value and its pretty-printer.
//!
//! The dictionary is built as a JSON value and printed once. The value type
//! mirrors `io.circe.Json`, the JSON library of the Scala implementation: an
//! object keeps its fields in insertion order, and [`Json::deep_merge`] and
//! [`Json::write`] behave like `Json.deepMerge` and `Printer.spaces2`.

use crate::java_string_builder::JavaStringBuilder;
pub use crate::java_string_builder::OutOfMemoryError;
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
    runs: Vec<(Json, u64)>,
}

impl JsonArray {
    /// Add `count` copies of `element` at the end.
    pub fn push_run(&mut self, element: Json, count: u64) {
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
    pub fn runs(&self) -> &[(Json, u64)] {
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
    pub fn repeat(element: Json, count: u64) -> Json {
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

    fn write_at<S: Sink>(&self, depth: usize, out: &mut S) -> Result<(), S::Error> {
        match self {
            Json::Null => out.text("null"),
            Json::Bool(value) => out.text(&value.to_string()),
            Json::Number(JsonNumber::Double(value)) => {
                out.double(&JsonNumber::Double(*value).to_string())
            }
            Json::Number(number) => out.text(&number.to_string()),
            Json::String(value) => write_string(value, out),
            Json::Array(array) => write_array(array, depth, out),
            Json::Object(fields) => {
                out.text(&piece("{", depth + 1, ""))?;
                for (i, (key, value)) in fields.iter().enumerate() {
                    if i > 0 {
                        out.text(&piece(",", depth + 1, ""))?;
                    }
                    write_string(key, out)?;
                    out.text(" : ")?;
                    value.write_at(depth + 1, out)?;
                }
                out.text(&piece("", depth, "}"))
            }
        }
    }

    /// Check that the reference can print the value on some machine.
    ///
    /// The reference prints a dictionary into one Java string before it
    /// writes it, so a dictionary whose text does not fit ends the reference
    /// with an `OutOfMemoryError`, whatever the memory of the machine (see
    /// [`JavaStringBuilder`]). Without this check the text would be written
    /// for as long as the disk has space. The check makes the appends of the
    /// printer of the reference, in its order, to a builder that only
    /// counts; a run of an array takes the time of a few of its elements. A
    /// dictionary that passes may still be too large for the heap of the
    /// Java runtime of a given machine; that limit is not a property of the
    /// model and is not reproduced.
    pub fn printable(&self) -> Result<(), OutOfMemoryError> {
        self.write_at(0, &mut Counter::default())
    }

    /// The number of JSON values that the reference allocates for this
    /// value: one for the value and one for each value in it, an element of
    /// a run once for each copy (`DictionaryJsonEncoder.valueAsJson` maps
    /// over the elements). Saturates.
    pub fn values(&self) -> u128 {
        let inner = match self {
            Json::Array(array) => array.runs().iter().fold(0u128, |sum, (element, count)| {
                sum.saturating_add(element.values().saturating_mul(u128::from(*count)))
            }),
            Json::Object(fields) => fields
                .iter()
                .fold(0u128, |sum, (_, value)| sum.saturating_add(value.values())),
            _ => 0,
        };
        inner.saturating_add(1)
    }
}

/// Where the printer writes: a file, or a model of the string builder of
/// the reference. Each call of [`Sink::text`] is one append of the printer
/// of the reference (`PrintingFolder` in `Printer.scala` of circe), which
/// matters to the model.
trait Sink: Sized {
    /// What stops the printer.
    type Error;

    /// Write text.
    fn text(&mut self, text: &str) -> Result<(), Self::Error>;

    /// Write the digits of a floating-point number.
    fn double(&mut self, digits: &str) -> Result<(), Self::Error> {
        self.text(digits)
    }

    /// Write `count` times what `write` writes.
    fn repeat(
        &mut self,
        count: u64,
        write: impl Fn(&mut Self) -> Result<(), Self::Error>,
    ) -> Result<(), Self::Error>;

    /// Write an element of an array at `depth`.
    fn element(&mut self, element: &Json, depth: usize) -> Result<(), Self::Error> {
        element.write_at(depth, self)
    }
}

/// The sink of [`Json::printable`]: the builder, and the length of the text
/// of each element of an array already appended, by the address of the
/// element and its depth. An element of a run of n is appended piece by
/// piece once; nested runs would otherwise take a step for each element of
/// the innermost level before the builder is full (2^126 for 126 arrays of
/// two elements).
#[derive(Default)]
struct Counter {
    builder: JavaStringBuilder,
    lengths: std::collections::HashMap<(*const Json, usize), u64>,
}

impl Sink for Counter {
    type Error = OutOfMemoryError;

    fn text(&mut self, text: &str) -> Result<(), OutOfMemoryError> {
        self.builder.text(text)
    }

    fn double(&mut self, digits: &str) -> Result<(), OutOfMemoryError> {
        self.builder.double(digits)
    }

    fn repeat(
        &mut self,
        count: u64,
        write: impl Fn(&mut Self) -> Result<(), OutOfMemoryError>,
    ) -> Result<(), OutOfMemoryError> {
        let mut left = count;
        while left > 0 {
            let before = self.builder.length();
            write(self)?;
            left -= 1;
            let once = self.builder.length() - before;
            if once == 0 {
                break;
            }
            let skipped = left.min(self.builder.copies_that_fit(once));
            self.builder.append_within_capacity(skipped * once);
            left -= skipped;
        }
        Ok(())
    }

    fn element(&mut self, element: &Json, depth: usize) -> Result<(), OutOfMemoryError> {
        let key = (std::ptr::from_ref(element), depth);
        match self.lengths.get(&key) {
            // The text was appended before, so its characters are in the
            // coding of the builder, and it fits: no append of it grows
            // the builder
            Some(length) if self.builder.copies_that_fit(*length) > 0 => {
                self.builder.append_within_capacity(*length);
                Ok(())
            }
            _ => {
                let before = self.builder.length();
                element.write_at(depth, self)?;
                self.lengths.insert(key, self.builder.length() - before);
                Ok(())
            }
        }
    }
}

/// The sink that writes the text.
struct Text<'a, W: Write>(&'a mut W);

impl<W: Write> Sink for Text<'_, W> {
    type Error = io::Error;

    fn text(&mut self, text: &str) -> io::Result<()> {
        self.0.write_all(text.as_bytes())
    }

    fn repeat(
        &mut self,
        count: u64,
        write: impl Fn(&mut Self) -> io::Result<()>,
    ) -> io::Result<()> {
        (0..count).try_for_each(|_| write(self))
    }
}

impl Sink for JavaStringBuilder {
    type Error = OutOfMemoryError;

    fn text(&mut self, text: &str) -> Result<(), OutOfMemoryError> {
        self.append(text)
    }

    fn double(&mut self, digits: &str) -> Result<(), OutOfMemoryError> {
        self.append_double(digits)
    }

    fn repeat(
        &mut self,
        count: u64,
        write: impl Fn(&mut Self) -> Result<(), OutOfMemoryError>,
    ) -> Result<(), OutOfMemoryError> {
        let mut left = count;
        while left > 0 {
            let before = self.length();
            write(self)?;
            left -= 1;
            let once = self.length() - before;
            if once == 0 {
                break;
            }
            let skipped = left.min(self.copies_that_fit(once));
            self.append_within_capacity(skipped * once);
            left -= skipped;
        }
        Ok(())
    }
}

/// Write an array; an empty array has a line break between its brackets.
fn write_array<S: Sink>(array: &JsonArray, depth: usize, out: &mut S) -> Result<(), S::Error> {
    if array.runs().is_empty() {
        return out.text(&piece("[", depth, "]"));
    }
    out.text(&piece("[", depth + 1, ""))?;
    for (i, (element, count)) in array.runs().iter().enumerate() {
        let first = u64::from(i == 0);
        if i == 0 {
            out.element(element, depth + 1)?;
        }
        out.repeat(*count - first, |out| {
            out.text(&piece(",", depth + 1, ""))?;
            out.element(element, depth + 1)
        })?;
    }
    out.text(&piece("", depth, "]"))
}

/// Add a field to an object as `JsonObject.add` does: a new key goes to the
/// end, an existing key keeps its position.
fn add(object: &mut Vec<(String, Json)>, key: String, value: Json) {
    match object.iter_mut().find(|(k, _)| *k == key) {
        Some(field) => field.1 = value,
        None => object.push((key, value)),
    }
}

/// The text between two values that the printer of the reference appends
/// at once: `before`, a line break, the indentation of `depth` and `after`.
fn piece(before: &str, depth: usize, after: &str) -> String {
    format!("{before}\n{}{after}", "  ".repeat(depth))
}

/// Write a string literal with the appends of the reference: the text
/// between two escaped characters at once, an escape character by
/// character. Control characters without a short escape are written as
/// `\uXXXX`; everything else is written as is.
fn write_string<S: Sink>(value: &str, out: &mut S) -> Result<(), S::Error> {
    out.text("\"")?;
    let mut offset = 0;
    for (i, c) in value.char_indices() {
        let escape = match c {
            '"' => '"',
            '\\' => '\\',
            '\u{8}' => 'b',
            '\u{c}' => 'f',
            '\n' => 'n',
            '\r' => 'r',
            '\t' => 't',
            c if c.is_control() => 'u',
            _ => continue,
        };
        if offset < i {
            out.text(&value[offset..i])?;
        }
        out.text("\\")?;
        out.text(escape.encode_utf8(&mut [0; 4]))?;
        if escape == 'u' {
            for digit in format!("{:04x}", c as u32).chars() {
                out.text(digit.encode_utf8(&mut [0; 4]))?;
            }
        }
        offset = i + c.len_utf8();
    }
    if offset < value.len() {
        out.text(&value[offset..])?;
    }
    out.text("\"")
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
            assert_eq!(repeat, copies(count as usize));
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
    fn the_two_zeros_are_different_elements() {
        let zeros = JsonArray::from_iter([Json::double(-0.0), Json::double(0.0)]);
        assert_eq!(zeros.runs().len(), 2);
    }

    /// The model of the builder, appending every copy of a run.
    struct EveryCopy(JavaStringBuilder);

    impl Sink for EveryCopy {
        type Error = OutOfMemoryError;

        fn text(&mut self, text: &str) -> Result<(), OutOfMemoryError> {
            self.0.append(text)
        }

        fn double(&mut self, digits: &str) -> Result<(), OutOfMemoryError> {
            self.0.append_double(digits)
        }

        fn repeat(
            &mut self,
            count: u64,
            write: impl Fn(&mut Self) -> Result<(), OutOfMemoryError>,
        ) -> Result<(), OutOfMemoryError> {
            (0..count).try_for_each(|_| write(self))
        }
    }

    #[test]
    fn the_builder_is_modelled_without_appending_every_copy() {
        let element = Json::obj([
            ("k\u{e9}", Json::repeat(Json::string("\n\u{1}"), 3)),
            ("d", Json::repeat(Json::double(1.5), 7)),
        ]);
        for count in [0, 1, 2, 3, 5, 17, 100, 1000, 4097] {
            for tail in [Json::Null, Json::string("\u{2603}\u{1f600}")] {
                let json = Json::array([
                    Json::repeat(element.clone(), count),
                    Json::repeat(Json::int(7), count * 13),
                    tail,
                    Json::repeat(Json::repeat(Json::double(0.25), count), 9),
                ]);
                let mut skipping = JavaStringBuilder::default();
                json.write_at(0, &mut skipping).unwrap();
                let mut every_copy = EveryCopy(JavaStringBuilder::default());
                json.write_at(0, &mut every_copy).unwrap();
                assert_eq!(skipping, every_copy.0, "{count}");
                assert_eq!(
                    skipping.length(),
                    json.print().encode_utf16().count() as u64
                );
            }
        }
    }

    #[test]
    fn a_text_that_no_java_string_holds_is_not_printable() {
        let message = |json: Json| json.printable().unwrap_err().0;
        // Larger than any machine: modelled, not written
        let huge = Json::repeat(Json::repeat(Json::int(0), u64::MAX), u64::MAX);
        assert_eq!(
            message(huge),
            "java.lang.OutOfMemoryError: Required length exceeds implementation limit"
        );
        // 603979774 characters is a capacity of the builder, and twice that
        // is too much for a text that has a character outside of Latin-1
        let null = |count: u64| Json::repeat(Json::Null, count);
        let fits = Json::array([null(50_000_000), Json::string("\u{2603}")]);
        assert_eq!(fits.printable(), Ok(()));
        let grows = Json::array([null(70_000_000), Json::string("\u{2603}")]);
        assert_eq!(
            message(grows),
            "java.lang.OutOfMemoryError: UTF16 String size is 1207959550, \
             should be less than 1073741823"
        );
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
