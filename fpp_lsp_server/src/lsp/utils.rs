use std::{mem, ops::Range};

use fpp_core::{LineCol, LineIndex, TextRange, TextSize, WideLineCol};
use lsp_types::{SemanticToken, SemanticTokensEdit};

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
pub(crate) fn file_lines(file: &fpp_core::SourceFileData) -> std::borrow::Cow<'_, LineIndex> {
    if file.content.contains('\r') {
        std::borrow::Cow::Owned(client_lines(&file.content))
    } else {
        std::borrow::Cow::Borrowed(&file.lines)
    }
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

pub(crate) fn apply_document_changes(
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
}
