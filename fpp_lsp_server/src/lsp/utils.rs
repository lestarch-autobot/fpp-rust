use std::mem;

use fpp_core::{LineCol, LineIndex, TextRange, TextSize, WideEncoding, WideLineCol};
use lsp_types::{SemanticToken, SemanticTokensEdit};
use ropey::Rope;

use crate::lsp::capabilities::PositionEncoding;

/// The lines of `text` as the client counts them. LSP 3.17 ends a line at
/// `\n`, `\r\n` and a `\r` alone; the compiler, like the reference, only at
/// `\n`. A lone `\r` is indexed as a `\n`, which keeps every byte offset.
pub(crate) fn client_lines(text: &str) -> LineIndex {
    if !text.contains('\r') {
        return LineIndex::new(text);
    }
    let mut bytes = text.as_bytes().to_vec();
    for at in 0..bytes.len() {
        if bytes[at] == b'\r' && bytes.get(at + 1) != Some(&b'\n') {
            bytes[at] = b'\n';
        }
    }
    // Replacing one ASCII byte by another keeps the text valid UTF-8
    LineIndex::new(&String::from_utf8_lossy(&bytes))
}

/// The lines of a file of the compiler context as the client counts them:
/// see [`client_lines`].
///
/// The index of the file asked for last is kept (with its text, so that no
/// other text is taken for it): a file with a lone `\r` and one diagnostic
/// per line is then indexed once and not once per diagnostic.
pub(crate) fn file_lines(file: &fpp_core::SourceFileData) -> std::sync::Arc<LineIndex> {
    use std::sync::Arc;
    type Last = Option<(Arc<String>, Arc<LineIndex>)>;
    thread_local! {
        static LAST: std::cell::RefCell<Last> = const { std::cell::RefCell::new(None) };
    }
    if !file.content.contains('\r') {
        return file.lines.clone();
    }
    LAST.with_borrow_mut(|last| match last {
        Some((text, lines)) if Arc::ptr_eq(text, &file.content) => lines.clone(),
        _ => {
            let lines = Arc::new(client_lines(&file.content));
            *last = Some((file.content.clone(), lines.clone()));
            lines
        }
    })
}

pub(crate) fn offset(
    line_index: &LineIndex,
    enc: PositionEncoding,
    position: lsp_types::Position,
) -> anyhow::Result<TextSize> {
    let line_col = match enc {
        PositionEncoding::Utf8 => LineCol {
            line: position.line,
            col: position.character,
        },
        PositionEncoding::Wide(enc) => {
            let line_col = WideLineCol {
                line: position.line,
                col: position.character,
            };
            line_index
                .to_utf8(enc, line_col)
                .ok_or_else(|| anyhow::anyhow!("Invalid wide col offset"))?
        }
    };
    let line_range = line_index.line(line_col.line).ok_or_else(|| {
        anyhow::anyhow!(
            "Invalid offset {line_col:?} (line index length: {:?})",
            line_index.len()
        )
    })?;
    // A column past the end of the line means the end of the line (LSP 3.17,
    // "Position").
    let col = TextSize::from(line_col.col).min(line_range.len());
    Ok(line_range.start() + col)
}

/// The column of `line_col` as the client counts it: in bytes, or in the code
/// units of the negotiated wide encoding (UTF-16 unless the client asks for
/// another one).
pub(crate) fn column(line_index: &LineIndex, enc: PositionEncoding, line_col: LineCol) -> u32 {
    match enc {
        PositionEncoding::Utf8 => line_col.col,
        PositionEncoding::Wide(enc) => line_index
            .to_wide(enc, line_col)
            .map_or(line_col.col, |wide| wide.col),
    }
}

/// The position of the byte `offset`, in the encoding of the client.
pub(crate) fn position(
    line_index: &LineIndex,
    enc: PositionEncoding,
    offset: TextSize,
) -> lsp_types::Position {
    let line_col = line_index.line_col(offset);
    lsp_types::Position::new(line_col.line, column(line_index, enc, line_col))
}

/// The range of the bytes from `start` to `end`, in the encoding of the client.
/// Every range the server sends goes through here.
pub(crate) fn range(
    line_index: &LineIndex,
    enc: PositionEncoding,
    start: TextSize,
    end: TextSize,
) -> lsp_types::Range {
    lsp_types::Range::new(
        position(line_index, enc, start),
        position(line_index, enc, end),
    )
}

/// The byte range of a `range` that a request names. A position past the end
/// of the text is the end of the text (the client may be ahead of the server).
/// A range whose start is after its end is the fault of the client: the
/// request is answered with "invalid parameters". Every range a request
/// carries goes through here.
pub(crate) fn text_range(
    line_index: &LineIndex,
    enc: PositionEncoding,
    range: lsp_types::Range,
) -> anyhow::Result<TextRange> {
    let at = |position| offset(line_index, enc, position).unwrap_or_else(|_| line_index.len());
    let (start, end) = (at(range.start), at(range.end));
    if start > end {
        return Err(anyhow::Error::new(crate::dispatcher::InvalidParams(
            format!(
                "invalid range {}:{} to {}:{}: the start is after the end",
                range.start.line, range.start.character, range.end.line, range.end.character
            ),
        )));
    }
    Ok(TextRange::new(start, end))
}

/// The place of `position` in `text`, counted in characters, for an edit.
/// Unlike a request, an edit cannot be refused: the client has already
/// applied it, and dropping it would leave the server with another text than
/// the editor. So every position maps to some place, the way
/// `vscode-languageserver-textdocument` does it: a line past the end is the
/// end of the text, a column past the end of the line is the end of the line,
/// and a position inside a character is the start of that character.
fn edit_position(text: &Rope, enc: PositionEncoding, position: lsp_types::Position) -> usize {
    let line = position.line as usize;
    if line >= text.len_lines() {
        return text.len_chars();
    }
    let content = text.line(line);
    let column = position.character as usize;
    let column = match enc {
        PositionEncoding::Utf8 => content.byte_to_char(column.min(content.len_bytes())),
        PositionEncoding::Wide(WideEncoding::Utf16) => {
            content.utf16_cu_to_char(column.min(content.len_utf16_cu()))
        }
        // UTF-32, the only other encoding there is: a unit is a character
        PositionEncoding::Wide(_) => column.min(content.len_chars()),
    };
    text.line_to_char(line) + column
}

/// The text after the changes of one `textDocument/didChange`, each applied
/// to the result of the one before it.
///
/// The work is linear in the length of the text and of the changes: the text
/// is held as a rope, whose lines are the lines of the client (LSP 3.17 ends
/// a line at `\n`, `\r\n` and a `\r` alone), so no change costs more than
/// the logarithm of the text. A reversed range is read backwards.
pub(crate) fn apply_document_changes(
    encoding: PositionEncoding,
    file_contents: String,
    mut content_changes: Vec<lsp_types::TextDocumentContentChangeEvent>,
) -> String {
    // If at least one of the changes is a full document change, use the last
    // of them as the starting point and ignore all previous changes.
    let (text, content_changes) = match content_changes
        .iter()
        .rposition(|change| change.range.is_none())
    {
        Some(idx) => {
            let text = mem::take(&mut content_changes[idx].text);
            (text, &content_changes[idx + 1..])
        }
        None => (file_contents, &content_changes[..]),
    };
    if content_changes.is_empty() {
        return text;
    }
    let mut rope = Rope::from_str(&text);
    drop(text);
    for change in content_changes {
        // The None case can't happen as we have handled it above already
        if let Some(range) = change.range {
            let start = edit_position(&rope, encoding, range.start);
            let end = edit_position(&rope, encoding, range.end);
            let (start, end) = (start.min(end), start.max(end));
            rope.remove(start..end);
            rope.insert(start, &change.text);
        }
    }
    String::from(rope)
}

pub(crate) fn diff_tokens(old: &[SemanticToken], new: &[SemanticToken]) -> Vec<SemanticTokensEdit> {
    let offset = new
        .iter()
        .zip(old.iter())
        .take_while(|&(n, p)| n == p)
        .count();

    let (_, old) = old.split_at(offset);
    let (_, new) = new.split_at(offset);

    let offset_from_end = new
        .iter()
        .rev()
        .zip(old.iter().rev())
        .take_while(|&(n, p)| n == p)
        .count();

    let (old, _) = old.split_at(old.len() - offset_from_end);
    let (new, _) = new.split_at(new.len() - offset_from_end);

    if old.is_empty() && new.is_empty() {
        vec![]
    } else {
        // The lsp data field is actually a byte-diff but we
        // travel in tokens so `start` and `delete_count` are in multiples of the
        // serialized size of `SemanticToken`.
        vec![SemanticTokensEdit {
            start: 5 * offset as u32,
            delete_count: 5 * old.len() as u32,
            data: Some(new.into()),
        }]
    }
}

pub(crate) fn semantic_token_delta(
    previous: &lsp_types::SemanticTokens,
    current: &lsp_types::SemanticTokens,
) -> lsp_types::SemanticTokensDelta {
    let result_id = current.result_id.clone();
    let edits = diff_tokens(&previous.data, &current.data);
    lsp_types::SemanticTokensDelta { result_id, edits }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_lone_carriage_return_ends_a_line() {
        let lines = client_lines("a\rb\r\nc\nd");
        let line_of = |offset: u32| lines.line_col(offset.into()).line;
        assert_eq!([0, 2, 5, 7].map(line_of), [0, 1, 2, 3]);
    }

    /// How the changes were applied before the rope: the line index built
    /// anew and the text moved for every change. Kept as the oracle.
    mod one_by_one {
        use super::super::*;
        use std::ops::Range;

        /// The byte range of `range` in `text`, for an edit. Unlike a request, an edit
        /// cannot be refused: the client has already applied it, and dropping it would
        /// leave the server with another text than the editor. So every range maps to
        /// some place, the way `vscode-languageserver-textdocument` does it: a line
        /// past the end is the end of the text, a reversed range is read backwards,
        /// and a position inside a character is the start of that character.
        fn edit_range(
            text: &str,
            line_index: &LineIndex,
            enc: PositionEncoding,
            range: lsp_types::Range,
        ) -> Range<usize> {
            let at = |position| {
                let mut at = match offset(line_index, enc, position) {
                    Ok(offset) => usize::from(offset).min(text.len()),
                    Err(_) => text.len(),
                };
                while !text.is_char_boundary(at) {
                    at -= 1;
                }
                at
            };
            let (start, end) = (at(range.start), at(range.end));
            start.min(end)..start.max(end)
        }

        pub(super) fn apply(
            encoding: PositionEncoding,
            file_contents: String,
            mut content_changes: Vec<lsp_types::TextDocumentContentChangeEvent>,
        ) -> String {
            // If at least one of the changes is a full document change, use the last
            // of them as the starting point and ignore all previous changes.
            let (mut text, content_changes) = match content_changes
                .iter()
                .rposition(|change| change.range.is_none())
            {
                Some(idx) => {
                    let text = mem::take(&mut content_changes[idx].text);
                    (text, &content_changes[idx + 1..])
                }
                None => (file_contents, &content_changes[..]),
            };
            if content_changes.is_empty() {
                return text;
            }

            let mut line_index = client_lines(&text);

            // The changes we got must be applied sequentially, but can cross lines so we
            // have to keep our line index updated.
            // Some clients (e.g. Code) sort the ranges in reverse. As an optimization, we
            // remember the last valid line in the index and only rebuild it if needed.
            // The VFS will normalize the end of lines to `\n`.
            let mut index_valid = !0u32;
            for change in content_changes {
                // The None case can't happen as we have handled it above already
                if let Some(range) = change.range {
                    if index_valid <= range.end.line {
                        line_index = client_lines(&text);
                    }
                    index_valid = range.start.line.min(range.end.line);
                    let range = edit_range(&text, &line_index, encoding, range);
                    text.replace_range(range, &change.text);
                }
            }
            text
        }
    }

    /// A small generator of numbers: the same sequence on every run
    struct Numbers(u64);

    impl Numbers {
        fn below(&mut self, bound: usize) -> usize {
            self.0 = self
                .0
                .wrapping_mul(6364136223846793005)
                .wrapping_add(1442695040888963407);
            ((self.0 >> 33) as usize) % bound.max(1)
        }
    }

    #[test]
    fn the_rope_applies_changes_like_one_by_one() {
        use lsp_types::{Position, Range, TextDocumentContentChangeEvent};
        let pieces = [
            "a",
            "b ",
            "\n",
            "\r",
            "\r\n",
            "\u{e9}",
            "\u{1F600}",
            "\u{2028}",
            "x\u{b}y",
            "",
        ];
        let encodings = [
            PositionEncoding::Utf8,
            PositionEncoding::Wide(WideEncoding::Utf16),
            PositionEncoding::Wide(WideEncoding::Utf32),
        ];
        let mut numbers = Numbers(7);
        for round in 0..3000 {
            let encoding = encodings[round % 3];
            let mut text = String::new();
            for _ in 0..numbers.below(30) {
                text.push_str(pieces[numbers.below(pieces.len())]);
            }
            let mut changes = Vec::new();
            for _ in 0..numbers.below(12) {
                let position =
                    |n: &mut Numbers| Position::new(n.below(8) as u32, n.below(12) as u32);
                let range = Range::new(position(&mut numbers), position(&mut numbers));
                let mut inserted = String::new();
                for _ in 0..numbers.below(4) {
                    inserted.push_str(pieces[numbers.below(pieces.len())]);
                }
                changes.push(TextDocumentContentChangeEvent {
                    // Now and then the whole text is replaced
                    range: (numbers.below(15) != 0).then_some(range),
                    range_length: None,
                    text: inserted,
                });
            }
            // The oracle gets one change at a time: with several, it reads a
            // reversed range from a line index that is out of date
            let mut expected = text.clone();
            for change in &changes {
                expected = one_by_one::apply(encoding, expected, vec![change.clone()]);
            }
            let got = apply_document_changes(encoding, text.clone(), changes.clone());
            assert_eq!(got, expected, "round {round}: {text:?} {changes:?}");
        }
    }

    mod growth {
        include!(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/../fpp_core/tests/support/growth.rs"
        ));
    }

    /// Sixth review of unit F, finding 2: 100,000 changes in one message
    /// take linear time (one by one, the text moved for every change, it
    /// is quadratic). Sixteenth review, finding 6: no bound in seconds.
    #[test]
    fn many_changes_take_linear_time() {
        use lsp_types::{Position, Range, TextDocumentContentChangeEvent};
        growth::grows_linearly("changes in one message", 10_000, |count| {
            let text = "constant a = 1\n".repeat(2 * count);
            let changes = (0..count as u32)
                .map(|at| TextDocumentContentChangeEvent {
                    range: Some(Range::new(
                        Position::new(at * 2, 0),
                        Position::new(at * 2, 0),
                    )),
                    range_length: None,
                    text: "#".to_string(),
                })
                .collect::<Vec<_>>();
            let changed = apply_document_changes(PositionEncoding::Utf8, text.clone(), changes);
            assert_eq!(changed.len(), text.len() + count);
            assert!(changed.starts_with("#constant a = 1\nconstant a = 1\n#constant"));
        });
    }
}
