//! Locations in the format of the reference FPP implementation
//! (`Location.toString` in Scala), which the compiler tools print in errors.

use crate::Span;
use crate::context::{SourceFileData, SpanData};
use crate::interface::with;
use line_index::{LineCol, LineIndex, TextSize};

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
        let index = file.as_ref().map(|file| Index::of(file));
        let start = (self.start as usize).min(content.len());
        let mut out = if self.length == 0 && start == content.len() {
            format!("{}: end of input", self.uri())
        } else {
            let (line, column, text, padding) =
                position(content, index.as_ref(), start, is_low_surrogate);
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
        let index = file.as_ref().map(|file| Index::of(file));
        let start = (self.start as usize).min(content.len());
        let (line, column, _) = line_column(content, index.as_ref(), start, false);
        format!("{}:{line}.{column}", self.uri())
    }

    /// The file and position that the reference implementation reports, as
    /// the tools that are not the compiler show a place: `<file>:<line>:<column>`
    /// with the line and column of [`SpanData::reference_position`], or
    /// `<file>: end of input`
    pub fn reference_place(&self) -> String {
        let file = self.file.upgrade();
        let content = file.as_ref().map_or("", |file| file.content.as_str());
        let start = (self.start as usize).min(content.len());
        if self.length == 0 && start == content.len() {
            return format!("{}: end of input", self.uri());
        }
        let index = file.as_ref().map(|file| Index::of(file));
        let (line, column, _) = line_column(content, index.as_ref(), start, false);
        format!("{}:{line}:{column}", self.uri())
    }

    /// Append the chain of include and template expansion locations: each
    /// including location followed by the locations that include and expand
    /// it, then the same for each expanding location. Each position is the
    /// one the reference lexer counts (see [`position`]), like the position
    /// of the span itself.
    fn push_includes_expands(&self, out: &mut String) {
        let links = [
            ("included", &self.include_span),
            ("expanded", &self.expand_span),
        ];
        for (how, link) in links {
            if let Some(link) = link {
                out.push_str(&format!("\n  {how} at {}", link.reference_position()));
                link.push_includes_expands(out);
            }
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
    let (line, column, text, padding) = position(content, None, start, false);
    format!("{uri}:{line}.{column}\n{text}\n{padding}^")
}

/// The line ends of a file, found once when the file was read, so that a
/// position costs a binary search instead of a scan of the file: an error
/// that shows many positions of a large file is then linear, not quadratic.
struct Index<'a> {
    /// The lines that `\n` ends
    lines: &'a LineIndex,
    /// The byte offsets of the form feeds, in order
    form_feeds: &'a [u32],
    /// See [`wide_samples`]
    wide: &'a [u32],
}

/// The distance in bytes between two samples of [`wide_samples`]
const SAMPLE: usize = 1024;

/// The UTF-16 code units of the characters of `content` that start in the
/// bytes `range`
fn utf16_units(content: &str, range: std::ops::Range<usize>) -> usize {
    content.as_bytes()[range]
        .iter()
        // A unit for each character and one more for each of four bytes
        .map(|byte| usize::from(byte & 0xc0 != 0x80) + usize::from(*byte >= 0xf0))
        .sum()
}

/// The number of UTF-16 code units of the characters of `content` that
/// start before each multiple of [`SAMPLE`] bytes; empty for ASCII, where a
/// byte is a unit. With it, a column costs a scan of at most two samples
/// rather than of the line: a line may be the whole file.
pub(crate) fn wide_samples(content: &str) -> Vec<u32> {
    if content.is_ascii() {
        return Vec::new();
    }
    let mut units = 0;
    (0..=content.len() / SAMPLE)
        .map(|sample| {
            let end = sample * SAMPLE;
            units += utf16_units(content, end.saturating_sub(SAMPLE)..end);
            units as u32
        })
        .collect()
}

impl<'a> Index<'a> {
    fn of(file: &'a SourceFileData) -> Index<'a> {
        Index {
            lines: &file.lines,
            form_feeds: &file.form_feeds,
            wide: &file.wide,
        }
    }

    /// The UTF-16 code units of the characters of `content` that start
    /// before the byte offset `end`
    fn units_before(&self, content: &str, end: usize) -> usize {
        match self.wide.get(end / SAMPLE) {
            None => end,
            Some(units) => *units as usize + utf16_units(content, end / SAMPLE * SAMPLE..end),
        }
    }

    /// The byte offset after the last line end before the byte offset
    /// `start`, or 0
    fn line_start(&self, start: usize) -> usize {
        let line = self.lines.line_col(TextSize::new(start as u32)).line;
        let newline = self.lines.offset(LineCol { line, col: 0 });
        let form_feed = self.form_feeds.partition_point(|i| (*i as usize) < start);
        let form_feed = form_feed
            .checked_sub(1)
            .map(|i| self.form_feeds[i] as usize + 1);
        newline.map_or(0, usize::from).max(form_feed.unwrap_or(0))
    }

    /// The number of line ends before the byte offset `start`
    fn line_ends_before(&self, start: usize) -> usize {
        let newlines = self.lines.line_col(TextSize::new(start as u32)).line as usize;
        newlines + self.form_feeds.partition_point(|i| (*i as usize) < start)
    }

    /// The text of the line with the zero-based number `line` of the lines
    /// that `\n` ends, or of the last line
    fn text<'c>(&self, content: &'c str, line: usize) -> &'c str {
        let line_col = LineCol {
            line: line as u32,
            col: 0,
        };
        let start = self
            .lines
            .offset(line_col)
            .map(usize::from)
            .filter(|start| *start <= content.len())
            .unwrap_or_else(|| content.rfind('\n').map_or(0, |i| i + 1));
        let rest = &content[start..];
        rest.find('\n').map_or(rest, |end| &rest[..end])
    }
}

/// The characters that start a new line for the line counter of the
/// reference lexer: a newline and a form feed
const LINE_ENDS: [char; 2] = ['\n', '\u{c}'];

/// The position of the byte offset `start` of `content` as the reference
/// lexer sees it: the one-based line and column, the text of the line, and
/// the padding that puts a caret under the column.
///
/// A column is a UTF-16 code unit. The padding keeps tabs so that the caret
/// lines up in a terminal.
///
/// A position on a `\n` is that of an end-of-line token. The reference lexer
/// has already moved to the next line when it makes that token, so the
/// position is column 0 of the line after the `\n`.
///
/// The line counter also counts form feeds, but the text of the line comes
/// from splitting the content at `\n` only (the text keeps a `\r`). After a
/// form feed, the reference therefore shows the text of a later line, or of
/// the last one.
fn position<'c>(
    content: &'c str,
    index: Option<&Index>,
    start: usize,
    is_low_surrogate: bool,
) -> (usize, usize, &'c str, String) {
    let (line, column, _) = line_column(content, index, start, is_low_surrogate);
    let text = match index {
        Some(index) => index.text(content, line - 1),
        None => content
            .split('\n')
            .nth(line - 1)
            .or_else(|| content.split('\n').next_back())
            .unwrap_or_default(),
    };
    let padding = text
        .encode_utf16()
        .take(column.saturating_sub(1))
        .map(|unit| if unit == u16::from(b'\t') { '\t' } else { ' ' })
        .collect();
    (line, column, text, padding)
}

/// The line and column of [`position`], and the byte offset the line starts
/// at for the line counter
fn line_column(
    content: &str,
    index: Option<&Index>,
    start: usize,
    is_low_surrogate: bool,
) -> (usize, usize, usize) {
    let is_eol = content[start..].starts_with('\n');
    let start = if is_eol { start + 1 } else { start };
    let before = &content[..start];
    let line_start = match index {
        Some(index) => index.line_start(start),
        None => before.rfind(LINE_ENDS).map_or(0, |i| i + 1),
    };
    let line = match index {
        Some(index) => index.line_ends_before(start),
        None => before.matches(LINE_ENDS).count(),
    } + 1;
    let column = if is_eol {
        0
    } else {
        let units = match index {
            Some(index) => {
                index.units_before(content, start) - index.units_before(content, line_start)
            }
            None => utf16_units(content, line_start..start),
        };
        units + 1 + usize::from(is_low_surrogate)
    };
    (line, column, line_start)
}

#[cfg(test)]
mod tests {
    use super::position;

    #[test]
    fn position_counts_utf16_units() {
        // The emoji is two UTF-16 code units, the accented letter one
        let content = "a\nx = \"h\u{e9}llo \u{1f600}\"; y\n";
        let start = content.find('y').unwrap();
        let (line, column, text, padding) = position(content, None, start, false);
        assert_eq!((line, column), (2, 17));
        assert_eq!(text, "x = \"h\u{e9}llo \u{1f600}\"; y");
        assert_eq!(padding, " ".repeat(16));
    }

    #[test]
    fn position_keeps_carriage_return_and_tabs() {
        let content = "a\r\n\tb\r\n";
        let (line, column, text, padding) =
            position(content, None, content.find('b').unwrap(), false);
        assert_eq!(
            (line, column, text, padding.as_str()),
            (2, 2, "\tb\r", "\t")
        );
    }

    #[test]
    fn position_on_a_newline_is_column_zero_of_the_next_line() {
        let content = "a\r\n\nb\n";
        assert_eq!(position(content, None, 2, false), (2, 0, "", String::new()));
        assert_eq!(
            position(content, None, 3, false),
            (3, 0, "b", String::new())
        );
        assert_eq!(position(content, None, 5, false), (4, 0, "", String::new()));
    }

    #[test]
    fn position_counts_form_feeds_as_lines() {
        let content = "a\u{c}\u{c}bc\nd\n";
        let (line, column, text, padding) =
            position(content, None, content.find('c').unwrap(), false);
        assert_eq!((line, column, text, padding.as_str()), (3, 2, "", ""));
        let (line, column, text, _) = position(content, None, content.find('d').unwrap(), false);
        assert_eq!((line, column, text), (4, 1, ""));
    }

    #[test]
    fn position_of_low_surrogate_is_one_column_right() {
        let content = "x \u{1f600}";
        let (_, column, _, padding) = position(content, None, 2, true);
        assert_eq!((column, padding.as_str()), (4, "   "));
    }

    #[test]
    fn position_on_last_line_without_newline() {
        assert_eq!(
            position("ab", None, 1, false),
            (1, 2, "ab", " ".to_string())
        );
    }

    /// The indexed position is the scanned one, at every offset
    #[test]
    fn indexed_position_is_the_scanned_one() {
        for content in [
            "",
            "a",
            "a\nb\u{c}c\n\u{c}\n\nd\r\ne\u{e9}\u{1f600} f",
            "\n\n",
            "\u{c}\u{c}a\nb\n",
            "a\nb\n",
            &"\u{e9}\u{1f600}a\u{4e16}\u{c}".repeat(700),
            &format!("{}\n\u{1f600}", "a".repeat(1023)),
        ] {
            let lines = super::LineIndex::new(content);
            let form_feeds: Vec<u32> = content
                .match_indices('\u{c}')
                .map(|(i, _)| i as u32)
                .collect();
            let wide = super::wide_samples(content);
            let index = super::Index {
                lines: &lines,
                form_feeds: &form_feeds,
                wide: &wide,
            };
            for start in (0..=content.len()).filter(|i| content.is_char_boundary(*i)) {
                assert_eq!(
                    position(content, Some(&index), start, false),
                    position(content, None, start, false),
                    "{content:?} at {start}"
                );
            }
        }
    }
}
