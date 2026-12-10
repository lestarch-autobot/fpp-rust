//! Utilities for writing lines (`LineUtils.scala`).

use crate::line::Line;

pub use crate::line::write_lines;

/// The number of spaces of one level of indentation in generated code.
pub const INDENT_INCREMENT: i32 = 2;

/// Indent a line in by one level.
#[must_use]
pub fn indent_in(line: Line) -> Line {
    line.indent_in(INDENT_INCREMENT)
}

/// A line with no indentation.
pub fn line(s: impl Into<String>) -> Line {
    Line::new(s)
}

/// The lines of a multi-line string.
///
/// As Scala's `stripMargin`, this removes from each line the leading
/// whitespace up to and including a `|` margin character, if there is one;
/// for that, a line ends at LF, CR or CRLF. As Scala's `split("\n")`, the
/// result is then cut at LF only, and trailing empty lines are dropped.
pub fn lines(s: &str) -> Vec<Line> {
    let stripped = strip_margin(s);
    let mut lines: Vec<Line> = stripped.split('\n').map(line).collect();
    while lines.last().is_some_and(|line| line.string.is_empty()) {
        lines.pop();
    }
    if stripped.is_empty() {
        // "".split("\n") is Array("") in Scala
        lines.push(Line::blank());
    }
    lines
}

/// Scala's `stripMargin`: its lines are those of `linesWithSeparators`, and
/// the whitespace before a margin may include the line end itself.
fn strip_margin(text: &str) -> String {
    let mut stripped = String::with_capacity(text.len());
    let mut rest = text;
    while !rest.is_empty() {
        let end = match rest.find(['\n', '\r']) {
            Some(at) if rest[at..].starts_with("\r\n") => at + 2,
            Some(at) => at + 1,
            None => rest.len(),
        };
        let (line, after) = rest.split_at(end);
        stripped.push_str(
            line.trim_start_matches(|c: char| c <= ' ')
                .strip_prefix('|')
                .unwrap_or(line),
        );
        rest = after;
    }
    stripped
}

/// The lines of an optional value; no lines for `None`.
pub fn lines_opt<T>(f: impl FnOnce(T) -> Vec<Line>, o: Option<T>) -> Vec<Line> {
    o.map(f).unwrap_or_default()
}

/// Put a blank line before a nonempty list of lines.
pub fn add_blank_prefix(lines: Vec<Line>) -> Vec<Line> {
    Line::add_prefix_line(Line::blank(), lines)
}

/// Put a blank line after a nonempty list of lines.
pub fn add_blank_postfix(lines: Vec<Line>) -> Vec<Line> {
    Line::add_postfix_line(Line::blank(), lines)
}

/// Append `sep` to every line but the last.
pub fn add_separators(sep: &str, mut lines: Vec<Line>) -> Vec<Line> {
    if let Some((_, init)) = lines.split_last_mut() {
        for line in init {
            line.string.push_str(sep);
        }
    }
    lines
}

/// Flatten lists of lines, putting a blank line before each nonempty list.
pub fn flatten_with_blank_prefix(lists: Vec<Vec<Line>>) -> Vec<Line> {
    Line::flatten_with_prefix_line(&Line::blank(), lists)
}

/// Insert a copy of `element` between the elements of `list`.
pub fn intersperse_list<T: Clone>(list: Vec<T>, element: &T) -> Vec<T> {
    let mut out = Vec::with_capacity(list.len() * 2);
    for (i, item) in list.into_iter().enumerate() {
        if i > 0 {
            out.push(element.clone());
        }
        out.push(item);
    }
    out
}

/// Flatten the nonempty lists of lines, with a blank line between them.
pub fn intersperse_blank_lines(lists: Vec<Vec<Line>>) -> Vec<Line> {
    let nonempty = lists
        .into_iter()
        .filter(|lines| !lines.is_empty())
        .collect();
    intersperse_list(nonempty, &vec![Line::blank()])
        .into_iter()
        .flatten()
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn strings(lines: &[Line]) -> Vec<&str> {
        lines.iter().map(|line| line.string.as_str()).collect()
    }

    #[test]
    fn lines_strips_margins_and_trailing_empty_lines() {
        assert_eq!(strings(&lines("a\n  |  b\n   c\n\n")), ["a", "  b", "   c"]);
        assert_eq!(strings(&lines("")), [""]);
        // a CR ends a line of `stripMargin`, but not a line of the result
        assert_eq!(
            strings(&lines("a\r |b\r\n|c\n\r|d")),
            ["a\rb\r", "c", "\rd"]
        );
        assert_eq!(strings(&lines(" \n|a\r")), [" ", "a\r"]);
        // a text that is a margin only is one empty line; a line end is none
        assert_eq!(strings(&lines(" \t|")), [""]);
        assert_eq!(strings(&lines("\n")), Vec::<&str>::new());
    }

    #[test]
    fn separators_and_blank_lines() {
        let l = |s: &[&str]| s.iter().map(|s| line(*s)).collect::<Vec<_>>();
        assert_eq!(
            strings(&add_separators(",", l(&["a", "b", "c"]))),
            ["a,", "b,", "c"]
        );
        assert_eq!(strings(&add_blank_prefix(vec![])), Vec::<&str>::new());
        assert_eq!(strings(&add_blank_postfix(l(&["a"]))), ["a", ""]);
        assert_eq!(
            strings(&intersperse_blank_lines(vec![l(&["a"]), vec![], l(&["b"])])),
            ["a", "", "b"]
        );
        assert_eq!(
            strings(&flatten_with_blank_prefix(vec![l(&["a"]), vec![]])),
            ["", "a"]
        );
        assert_eq!(indent_in(line("x")).to_string(), "  x");
    }
}
