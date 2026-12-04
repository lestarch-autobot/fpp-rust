//! Locations in the format of the reference FPP implementation
//! (`Location.toString` in Scala), which the compiler tools print in errors.

use crate::context::SpanData;
use crate::interface::with;
use crate::{DiagnosticDataChainKind, Span};

impl Span {
    /// See [`SpanData::reference_location`]
    pub fn reference_location(&self) -> String {
        with(|w| w.span_data(self)).reference_location(false)
    }

    /// See [`SpanData::reference_position`]
    pub fn reference_position(&self) -> String {
        with(|w| w.span_data(self)).reference_position()
    }
}

impl SpanData {
    /// The name of the file of the span, as locations show it
    pub fn uri(&self) -> String {
        self.file
            .upgrade()
            .map(|file| file.uri.clone())
            .unwrap_or_default()
    }

    /// Render the location as `Location.toString` of the reference
    /// implementation does: the file and position, the source line with a
    /// caret under the position, and the chain of includes and expansions that
    /// lead to it. `is_low_surrogate` moves the position one column to the
    /// right.
    pub fn reference_location(&self, is_low_surrogate: bool) -> String {
        let file = self.file.upgrade();
        let content = file.as_ref().map_or("", |file| file.content.as_str());
        let start = (self.start as usize).min(content.len());
        let mut out = if self.length == 0 && start == content.len() {
            format!("{}: end of input", self.uri())
        } else {
            let (line, column, text, padding) = position(content, start, is_low_surrogate);
            format!("{}:{line}.{column}\n{text}\n{padding}^", self.uri())
        };
        self.push_includes_expands(&mut out);
        out
    }

    /// Render the file and position as the reference implementation does,
    /// `<file>:<line>.<column>`, without the source line
    pub fn reference_position(&self) -> String {
        let file = self.file.upgrade();
        let content = file.as_ref().map_or("", |file| file.content.as_str());
        let start = (self.start as usize).min(content.len());
        let (line, column, _, _) = position(content, start, false);
        format!("{}:{line}.{column}", self.uri())
    }

    fn push_includes_expands(&self, out: &mut String) {
        for link in &self.snippet().includes_expands {
            let how = match link.kind {
                DiagnosticDataChainKind::Included => "included",
                DiagnosticDataChainKind::Expanded => "expanded",
            };
            out.push_str(&format!(
                "\n  {how} at {}:{}.{}",
                link.loc.uri,
                link.loc.line + 1,
                link.loc.column + 1
            ));
        }
    }
}

/// The location of the byte offset `start` of `content`, a file that shows as
/// `uri`, as [`SpanData::reference_location`] renders it. For tools that have
/// the text of a file but no span in the compiler context. `at_end` says that
/// the location is the end of the input rather than a character of it.
pub fn reference_location_in(uri: &str, content: &str, start: usize, at_end: bool) -> String {
    let start = start.min(content.len());
    if at_end && start == content.len() {
        return format!("{uri}: end of input");
    }
    let (line, column, text, padding) = position(content, start, false);
    format!("{uri}:{line}.{column}\n{text}\n{padding}^")
}

/// The position of the byte offset `start` of `content` as the JVM sees it:
/// the one-based line and column, the text of the line, and the padding that
/// puts a caret under the column. Lines end at `\n` only, so the text keeps a
/// `\r`. A column is a UTF-16 code unit. The padding keeps tabs so that the
/// caret lines up in a terminal.
///
/// A position on a `\n` is that of an end-of-line token. The reference lexer
/// has already moved to the next line when it makes that token, so the
/// position is column 0 of the line after the `\n`.
fn position(content: &str, start: usize, is_low_surrogate: bool) -> (usize, usize, &str, String) {
    if content[start..].starts_with('\n') {
        let line_start = start + 1;
        let line_end = content[line_start..]
            .find('\n')
            .map_or(content.len(), |i| line_start + i);
        let line = content[..line_start].matches('\n').count() + 1;
        return (line, 0, &content[line_start..line_end], String::new());
    }
    let line_start = content[..start].rfind('\n').map_or(0, |i| i + 1);
    let line_end = content[start..]
        .find('\n')
        .map_or(content.len(), |i| start + i);
    let line = content[..line_start].matches('\n').count() + 1;
    let mut padding = String::new();
    for c in content[line_start..start].chars() {
        let unit = if c == '\t' { '\t' } else { ' ' };
        padding.extend(std::iter::repeat_n(unit, c.len_utf16()));
    }
    if is_low_surrogate {
        padding.push(' ');
    }
    let column = padding.chars().count() + 1;
    (line, column, &content[line_start..line_end], padding)
}

#[cfg(test)]
mod tests {
    use super::position;

    #[test]
    fn position_counts_utf16_units() {
        // The emoji is two UTF-16 code units, the accented letter one
        let content = "a\nx = \"h\u{e9}llo \u{1f600}\"; y\n";
        let start = content.find('y').unwrap();
        let (line, column, text, padding) = position(content, start, false);
        assert_eq!((line, column), (2, 17));
        assert_eq!(text, "x = \"h\u{e9}llo \u{1f600}\"; y");
        assert_eq!(padding, " ".repeat(16));
    }

    #[test]
    fn position_keeps_carriage_return_and_tabs() {
        let content = "a\r\n\tb\r\n";
        let (line, column, text, padding) = position(content, content.find('b').unwrap(), false);
        assert_eq!(
            (line, column, text, padding.as_str()),
            (2, 2, "\tb\r", "\t")
        );
    }

    #[test]
    fn position_on_a_newline_is_column_zero_of_the_next_line() {
        let content = "a\r\n\nb\n";
        assert_eq!(position(content, 2, false), (2, 0, "", String::new()));
        assert_eq!(position(content, 3, false), (3, 0, "b", String::new()));
        assert_eq!(position(content, 5, false), (4, 0, "", String::new()));
    }

    #[test]
    fn position_of_low_surrogate_is_one_column_right() {
        let content = "x \u{1f600}";
        let (_, column, _, padding) = position(content, 2, true);
        assert_eq!((column, padding.as_str()), (4, "   "));
    }

    #[test]
    fn position_on_last_line_without_newline() {
        assert_eq!(position("ab", 1, false), (1, 2, "ab", " ".to_string()));
    }
}
