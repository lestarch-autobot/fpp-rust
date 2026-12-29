//! Discoverability: `--json` and `--fields`.
//!
//! `--json` prints the whole model; `--fields KIND` finds a real node of that
//! kind in the inputs and lists what it offers.

use fpp_ast::{MoveWalkable, Node, TransUnit, Visitor};
use serde_json::Value;
use std::ops::ControlFlow;

/// The whole syntax model as JSON: exactly the data a `$`-rooted path navigates.
///
/// The value is as large as the model. Its text is not: every level of
/// nesting indents all that is below it, so the text of a model nested `n`
/// deep has on the order of `n * n` bytes. It is therefore written with
/// [`write_json`] and never held.
pub fn json(units: &[TransUnit]) -> Value {
    Value::Array(
        units
            .iter()
            .map(|unit| serde_json::to_value(unit).expect("fpp_ast unit is not serializable"))
            .collect(),
    )
}

/// The deepest level that [`write_json`] indents further. Deeper levels are
/// indented as this one, so the text of a model is at most this many times
/// two bytes per line larger than its content, however deep it is nested.
/// It is the depth beyond which `serde_json` refuses to read a text.
pub const MAX_INDENT: usize = 128;

/// Write the model of [`json`] as indented text, without holding the text.
///
/// The text is that of `serde_json::to_string_pretty` for a model that is
/// nested at most [`MAX_INDENT`] deep.
pub fn write_json(model: &Value, out: impl std::io::Write) -> std::io::Result<()> {
    use serde::Serialize;
    let mut out = std::io::BufWriter::new(out);
    let mut serializer = serde_json::Serializer::with_formatter(&mut out, Indented::default());
    model
        .serialize(&mut serializer)
        .map_err(std::io::Error::from)?;
    std::io::Write::flush(&mut out)
}

/// The pretty format of `serde_json`, with the indentation bounded
#[derive(Default)]
struct Indented {
    depth: usize,
    has_value: bool,
}

impl Indented {
    fn open<W: ?Sized + std::io::Write>(
        &mut self,
        out: &mut W,
        bracket: &[u8],
    ) -> std::io::Result<()> {
        self.depth += 1;
        self.has_value = false;
        out.write_all(bracket)
    }

    fn close<W: ?Sized + std::io::Write>(
        &mut self,
        out: &mut W,
        bracket: &[u8],
    ) -> std::io::Result<()> {
        self.depth -= 1;
        if self.has_value {
            self.line(out, b"\n")?;
        }
        out.write_all(bracket)
    }

    fn line<W: ?Sized + std::io::Write>(&mut self, out: &mut W, end: &[u8]) -> std::io::Result<()> {
        out.write_all(end)?;
        for _ in 0..self.depth.min(MAX_INDENT) {
            out.write_all(b"  ")?;
        }
        Ok(())
    }

    fn item<W: ?Sized + std::io::Write>(
        &mut self,
        out: &mut W,
        first: bool,
    ) -> std::io::Result<()> {
        self.line(out, if first { b"\n" } else { b",\n" })
    }
}

impl serde_json::ser::Formatter for Indented {
    fn begin_array<W: ?Sized + std::io::Write>(&mut self, out: &mut W) -> std::io::Result<()> {
        self.open(out, b"[")
    }

    fn end_array<W: ?Sized + std::io::Write>(&mut self, out: &mut W) -> std::io::Result<()> {
        self.close(out, b"]")
    }

    fn begin_array_value<W: ?Sized + std::io::Write>(
        &mut self,
        out: &mut W,
        first: bool,
    ) -> std::io::Result<()> {
        self.item(out, first)
    }

    fn end_array_value<W: ?Sized + std::io::Write>(&mut self, _: &mut W) -> std::io::Result<()> {
        self.has_value = true;
        Ok(())
    }

    fn begin_object<W: ?Sized + std::io::Write>(&mut self, out: &mut W) -> std::io::Result<()> {
        self.open(out, b"{")
    }

    fn end_object<W: ?Sized + std::io::Write>(&mut self, out: &mut W) -> std::io::Result<()> {
        self.close(out, b"}")
    }

    fn begin_object_key<W: ?Sized + std::io::Write>(
        &mut self,
        out: &mut W,
        first: bool,
    ) -> std::io::Result<()> {
        self.item(out, first)
    }

    fn begin_object_value<W: ?Sized + std::io::Write>(
        &mut self,
        out: &mut W,
    ) -> std::io::Result<()> {
        out.write_all(b": ")
    }

    fn end_object_value<W: ?Sized + std::io::Write>(&mut self, _: &mut W) -> std::io::Result<()> {
        self.has_value = true;
        Ok(())
    }
}

/// With no kind, every selectable kind name. With a kind, the fields of the first
/// node of that kind found in the inputs. The error is a kind that is none.
pub fn describe(kind: &str, units: &[TransUnit]) -> Result<String, String> {
    if kind.is_empty() {
        let mut out = String::from("Selectable node kinds (use as a group's `node`):\n\n");
        for name in Node::KIND_NAMES {
            if crate::naming::kind_is_selectable(name) {
                out.push_str("  ");
                out.push_str(name);
                out.push('\n');
            }
        }
        out.push_str(
            "\n`--fields <KIND> <FILES>` lists one node's fields; `--json <FILES>` dumps the model.\n",
        );
        return Ok(out);
    }

    if !crate::naming::kind_is_selectable(kind) {
        let (problem, notes) = crate::naming::kind_problem(kind);
        let kinds: Vec<&str> = (Node::KIND_NAMES.iter().copied())
            .filter(|name| crate::naming::kind_is_selectable(name))
            .collect();
        let notes = notes.join("; ");
        return Err(format!(
            "{problem}: {notes}\nthe kinds are {}",
            kinds.join(", ")
        ));
    }

    let Some(found) = first_of_kind(kind, units) else {
        let where_to_look = if units.is_empty() {
            "name a file that contains one"
        } else {
            "the given files contain none; name one that does"
        };
        return Ok(format!(
            "`{kind}` fields are read from a real node, so {where_to_look}:\n\
             \x20   fpp-query --fields {kind} <FILES>\n\
             `--json <FILES>` dumps the whole model.\n"
        ));
    };

    let mut out = format!("{kind}\n\n  fields (`$.<name>`):\n");
    match &found {
        Value::Object(map) => {
            let width = map.keys().map(String::len).max().unwrap_or(0);
            for (name, value) in map {
                out.push_str(&format!(
                    "    {name:<width$}  {}\n",
                    shape(value),
                    width = width
                ));
            }
        }
        other => out.push_str(&format!("    (this kind serializes as {})\n", shape(other))),
    }
    out.push_str(
        "\n  metadata (available on every kind):\n\
         \x20   $@          all annotation lines        $@post      `@<` lines\n\
         \x20   $@pre       `@` lines                   $@kind      this kind's name\n\
         \x20   $@file      source file URI             $@line      1-based start line\n\
         \x20   $@included  came from an `include`      $@scope     dotted enclosing scope\n\
         \x20   $@qualified scope and name              $@stem      default filename stem\n\
         \x20   $^          immediate parent            $^Kind      nearest enclosing Kind\n",
    );
    Ok(out)
}

/// A one-word description of a serialized field's shape.
fn shape(value: &Value) -> String {
    match value {
        Value::Null => "absent here (an optional field)".to_string(),
        Value::Bool(x) => format!("boolean (here: {x})"),
        Value::Number(n) => format!("number (here: {n})"),
        Value::String(s) => format!("string (here: {s:?})"),
        Value::Array(items) => format!("list of {} here; use [i], len(), contains", items.len()),
        Value::Object(map) => match map.get("data") {
            // The string-leaf collapse: `Name`, `Ident`, and `LitString` compare
            // directly against a string.
            Some(Value::String(s)) => format!("string (here: {s:?})"),
            _ => format!(
                "record {{{}}}",
                map.keys().cloned().collect::<Vec<_>>().join(", ")
            ),
        },
    }
}

fn first_of_kind(kind: &str, units: &[TransUnit]) -> Option<Value> {
    struct Find<'k> {
        kind: &'k str,
    }
    impl<'ast> Visitor<'ast> for Find<'_> {
        type Break = Value;
        type State = ();

        fn super_visit(&self, a: &mut (), node: Node<'ast>) -> ControlFlow<Value> {
            if node.kind_name() == self.kind {
                return ControlFlow::Break(
                    serde_json::to_value(node).expect("fpp_ast node is not serializable"),
                );
            }
            node.walk(a, self)
        }
    }

    let find = Find { kind };
    match find.visit_trans_units(&mut (), units.iter()) {
        ControlFlow::Break(value) => Some(value),
        ControlFlow::Continue(()) => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn nested(depth: usize) -> Value {
        let mut value = serde_json::json!({"leaf": [], "none": {}, "text": "a\"b"});
        for level in 0..depth {
            value = match level % 2 {
                0 => serde_json::json!({"a": 1, "inner": value, "z": [1, 2]}),
                _ => serde_json::json!([null, value, true]),
            };
        }
        value
    }

    fn written(model: &Value) -> String {
        let mut out = Vec::new();
        write_json(model, &mut out).unwrap();
        String::from_utf8(out).unwrap()
    }

    #[test]
    fn the_text_is_the_pretty_text_up_to_the_greatest_indentation() {
        for depth in [0, 1, 2, 7, MAX_INDENT - 2] {
            let model = nested(depth);
            assert_eq!(
                written(&model),
                serde_json::to_string_pretty(&model).unwrap()
            );
        }
    }

    #[test]
    fn deeper_text_is_the_same_value_and_grows_with_the_model_only() {
        // The value is as deep as the model: its own stack, as the tool has
        let test = std::thread::Builder::new().stack_size(256 << 20);
        let test = test.spawn(deeper_text);
        test.unwrap().join().unwrap();
    }

    fn deeper_text() {
        let size = |depth: usize| {
            let model = nested(depth);
            let text = written(&model);
            let longest = text.lines().map(str::len).max().unwrap();
            assert!(longest <= 2 * MAX_INDENT + 32, "a line of {longest} bytes");
            // The same text but for the indentation
            let flat = |text: &str| {
                text.lines()
                    .map(str::trim_start)
                    .collect::<Vec<_>>()
                    .join("\n")
            };
            assert_eq!(
                flat(&text),
                flat(&serde_json::to_string_pretty(&model).unwrap())
            );
            text.len()
        };
        size(2 * MAX_INDENT);
        let (small, large) = (size(8 * MAX_INDENT), size(16 * MAX_INDENT));
        assert!(
            large <= 2 * small + small / 8,
            "{small} bytes, then {large}"
        );
    }
}
