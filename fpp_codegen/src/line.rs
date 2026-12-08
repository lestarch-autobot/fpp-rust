//! A line of formatted output (`Line.scala`).

use std::io::Write;

/// How [`Line::join_lists`] indents the lines after the joined one.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum IndentMode {
    /// Indent the following lines to line up after the joined prefix.
    Indent,
    /// Leave the following lines as they are.
    NoIndent,
}

/// A line of formatted output: a string and the number of spaces before it.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Line {
    /// The text of the line, without indentation or newline.
    pub string: String,
    /// The indentation in spaces. May be transiently negative while lines are
    /// indented out and back in; a negative indentation writes no spaces.
    pub indent: i32,
}

impl std::fmt::Display for Line {
    /// Format the line. A blank line has no indentation.
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        use std::fmt::Write;
        if self.string.is_empty() {
            return Ok(());
        }
        // Not a format width, which is limited to 65,535
        for _ in 0..self.indent.max(0) {
            f.write_char(' ')?;
        }
        f.write_str(&self.string)
    }
}

impl Line {
    /// A line with no indentation.
    pub fn new(string: impl Into<String>) -> Line {
        Line {
            string: string.into(),
            indent: 0,
        }
    }

    /// A blank line.
    pub fn blank() -> Line {
        Line::default()
    }

    /// Indent in by `n` spaces.
    #[must_use]
    pub fn indent_in(mut self, n: i32) -> Line {
        self.indent += n;
        self
    }

    /// Indent out by `n` spaces.
    #[must_use]
    pub fn indent_out(self, n: i32) -> Line {
        self.indent_in(-n)
    }

    /// Set the indentation to `n` spaces.
    #[must_use]
    pub fn with_indent(mut self, n: i32) -> Line {
        self.indent = n;
        self
    }

    /// The size of the line: the indentation plus the length of the string in
    /// UTF-16 code units, as Scala's `String.length` counts it.
    pub fn size(&self) -> i32 {
        self.indent.saturating_add(utf16_length(&self.string))
    }

    /// Join two lines with a separator, keeping the indentation of the first.
    #[must_use]
    pub fn join(sep: &str, l1: &Line, l2: &Line) -> Line {
        Line {
            string: format!("{}{sep}{}", l1.string, l2.string),
            indent: l1.indent,
        }
    }

    /// Flatten a list of lines into one line, with a separator.
    pub fn flatten(sep: &str, lines: &[Line]) -> Line {
        match lines.split_first() {
            None => Line::blank(),
            Some((head, tail)) => Line {
                string: std::iter::once(head)
                    .chain(tail)
                    .map(|line| line.string.as_str())
                    .collect::<Vec<_>>()
                    .join(sep),
                indent: head.indent,
            },
        }
    }

    /// Join two lists of lines: the last line of `lines1` and the first line of
    /// `lines2` become one line, with `sep` between them.
    pub fn join_lists(
        mode: IndentMode,
        lines1: Vec<Line>,
        sep: &str,
        lines2: Vec<Line>,
    ) -> Vec<Line> {
        let mut out = lines1;
        let Some(last) = out.pop() else {
            return lines2;
        };
        let mut rest = lines2.into_iter();
        let Some(first) = rest.next() else {
            out.push(last);
            return out;
        };
        let mut rest = rest.peekable();
        // The size is taken only where a line follows: a long chain of joins
        // then appends to one line without measuring it at each step
        let indent = match mode {
            IndentMode::Indent if rest.peek().is_some() => {
                last.size().saturating_add(utf16_length(sep))
            }
            _ => 0,
        };
        let mut joined = last;
        joined.string.push_str(sep);
        joined.string.push_str(&first.string);
        out.push(joined);
        out.extend(rest.map(|line| line.indent_in(indent)));
        out
    }

    /// Put `prefix` before the first line.
    pub fn add_prefix(prefix: &str, lines: Vec<Line>) -> Vec<Line> {
        Line::join_lists(IndentMode::NoIndent, vec![Line::new(prefix)], "", lines)
    }

    /// Put `prefix` before the first line and indent the other lines to line
    /// up after it.
    pub fn add_prefix_indent(prefix: &str, lines: Vec<Line>) -> Vec<Line> {
        Line::join_lists(IndentMode::Indent, vec![Line::new(prefix)], "", lines)
    }

    /// Put `suffix` after the last line.
    pub fn add_suffix(lines: Vec<Line>, suffix: &str) -> Vec<Line> {
        Line::join_lists(IndentMode::NoIndent, lines, "", vec![Line::new(suffix)])
    }

    /// Put `prefix` before the first line and `suffix` after the last line.
    pub fn add_prefix_and_suffix(prefix: &str, lines: Vec<Line>, suffix: &str) -> Vec<Line> {
        Line::add_prefix(prefix, Line::add_suffix(lines, suffix))
    }

    /// Put the line `prefix` before a nonempty list of lines.
    pub fn add_prefix_line(prefix: Line, mut lines: Vec<Line>) -> Vec<Line> {
        if !lines.is_empty() {
            lines.insert(0, prefix);
        }
        lines
    }

    /// Put the line `postfix` after a nonempty list of lines.
    pub fn add_postfix_line(postfix: Line, mut lines: Vec<Line>) -> Vec<Line> {
        if !lines.is_empty() {
            lines.push(postfix);
        }
        lines
    }

    /// Flatten lists of lines, putting the line `prefix` before each nonempty
    /// list.
    pub fn flatten_with_prefix_line(prefix: &Line, lists: Vec<Vec<Line>>) -> Vec<Line> {
        lists
            .into_iter()
            .flat_map(|lines| Line::add_prefix_line(prefix.clone(), lines))
            .collect()
    }

    /// Generate the lines of each element, with a blank line between elements.
    ///
    /// As in the Scala implementation, an element that generates no lines
    /// still gets its separating blank line.
    pub fn blank_separated<T>(f: impl Fn(&T) -> Vec<Line>, elements: &[T]) -> Vec<Line> {
        let mut out = Vec::new();
        for (i, element) in elements.iter().enumerate() {
            if i > 0 {
                out.push(Line::blank());
            }
            out.extend(f(element));
        }
        out
    }
}

/// The length of a string in UTF-16 code units, at most `i32::MAX`.
fn utf16_length(s: &str) -> i32 {
    i32::try_from(s.encode_utf16().count()).unwrap_or(i32::MAX)
}

/// Write lines to `writer`, each followed by a newline.
///
/// # Errors
///
/// Returns the error of the underlying writer.
pub fn write_lines(writer: &mut impl Write, lines: &[Line]) -> std::io::Result<()> {
    for line in lines {
        writeln!(writer, "{line}")?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn lines(strings: &[&str]) -> Vec<Line> {
        strings.iter().map(|s| Line::new(*s)).collect()
    }

    fn text(lines: &[Line]) -> String {
        let mut out = Vec::new();
        write_lines(&mut out, lines).unwrap();
        String::from_utf8(out).unwrap()
    }

    #[test]
    fn blank_lines_are_not_indented() {
        assert_eq!(Line::blank().indent_in(4).to_string(), "");
        assert_eq!(Line::new("x").indent_in(2).to_string(), "  x");
        assert_eq!(Line::new("x").indent_out(2).to_string(), "x");
    }

    #[test]
    fn join_lists_indents_continuation_lines() {
        let joined = Line::add_prefix_indent("f(", lines(&["a,", "b", ""]));
        assert_eq!(text(&joined), "f(a,\n  b\n\n");
        let joined = Line::add_prefix_and_suffix("[", lines(&["a,", "b"]), "]");
        assert_eq!(text(&joined), "[a,\nb]\n");
        assert_eq!(Line::add_suffix(vec![], ";"), lines(&[";"]));
    }

    #[test]
    fn flatten_and_separators() {
        assert_eq!(
            Line::flatten(", ", &lines(&["a", "b", "c"])),
            Line::new("a, b, c")
        );
        assert_eq!(Line::flatten(", ", &[]), Line::blank());
        let separated = Line::blank_separated(|s: &&str| lines(&[s]), &["a", "b"]);
        assert_eq!(text(&separated), "a\n\nb\n");
        let flat = Line::flatten_with_prefix_line(
            &Line::blank(),
            vec![lines(&["a"]), vec![], lines(&["b"])],
        );
        assert_eq!(text(&flat), "\na\n\nb\n");
    }
}
