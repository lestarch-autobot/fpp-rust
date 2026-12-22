//! The request and notification handlers of the language server, one module
//! per family of requests.

pub(crate) mod completion;
mod diagrams;
mod documents;
mod fault;
mod formatting;
mod links;
mod navigation;
mod tokens;

pub use completion::*;
pub use diagrams::*;
pub use documents::*;
pub use fault::*;
pub use formatting::*;
pub use links::*;
pub use navigation::*;
pub use tokens::*;

use crate::global_state::GlobalState;
use crate::lsp::capabilities::PositionEncoding;
use anyhow::Result;
use fpp_core::{LineIndex, SourceFile};
use fpp_lsp_parser::TextRange;
use lsp_types::{Range, Uri};
use std::sync::{Arc, Mutex};

/// The text of an open document, its source file if it has been analyzed, and
/// its lossless parse with the entry point that its include context gives.
fn parse_text_document(
    state: &GlobalState,
    uri: &Uri,
) -> Result<(String, Option<SourceFile>, Arc<fpp_lsp_parser::Parse>)> {
    let text: String = state.vfs.read_sync(uri.as_str())?;

    let source_file = state
        .files
        .get(uri.as_str())
        .and_then(|files| files.first().cloned());

    let parse_kind = source_file
        .and_then(|f| state.analysis.include_context_map.get(&f).cloned())
        .unwrap_or(fpp_parser::IncludeParentKind::Module);

    let entry_kind = match parse_kind {
        fpp_parser::IncludeParentKind::Component => fpp_lsp_parser::TopEntryPoint::Component,
        fpp_parser::IncludeParentKind::Module => fpp_lsp_parser::TopEntryPoint::Module,
        fpp_parser::IncludeParentKind::TlmPacket => fpp_lsp_parser::TopEntryPoint::TlmPacket,
        fpp_parser::IncludeParentKind::TlmPacketSet => fpp_lsp_parser::TopEntryPoint::TlmPacketSet,
        fpp_parser::IncludeParentKind::Topology => fpp_lsp_parser::TopEntryPoint::Topology,
        fpp_parser::IncludeParentKind::StateMachine => fpp_lsp_parser::TopEntryPoint::StateMachine,
        fpp_parser::IncludeParentKind::State => fpp_lsp_parser::TopEntryPoint::State,
    };

    let parse = state.parses.of(uri, &text, entry_kind);
    Ok((text, source_file, parse))
}

/// The lossless parses of the documents that were asked about last, so
/// that the requests a client sends after an edit (tokens, links, code
/// actions, completion) read the text once and not once each. A parse is
/// used again only for the same text and entry point of the same document.
#[derive(Default)]
pub(crate) struct Parses {
    last: Mutex<Vec<Parsed>>,
}

struct Parsed {
    uri: String,
    entry: fpp_lsp_parser::TopEntryPoint,
    text: String,
    parse: Arc<fpp_lsp_parser::Parse>,
}

impl Parses {
    /// The most documents whose parse is kept
    const KEPT: usize = 4;

    pub(crate) fn of(
        &self,
        uri: &Uri,
        text: &str,
        entry: fpp_lsp_parser::TopEntryPoint,
    ) -> Arc<fpp_lsp_parser::Parse> {
        self.of_text(uri.as_str(), text, entry)
    }

    /// The parse of the text in which completion reads the place of the
    /// cursor (`completion::place_text`): the word at the cursor is not in
    /// it, so it is the same text while the word is typed, and it is read
    /// once for the requests of every character of the word
    pub(crate) fn of_place(
        &self,
        uri: &Uri,
        text: &str,
        entry: fpp_lsp_parser::TopEntryPoint,
    ) -> Arc<fpp_lsp_parser::Parse> {
        // No URI has a space: the key is of no document
        self.of_text(&format!("{} place", uri.as_str()), text, entry)
    }

    fn of_text(
        &self,
        uri: &str,
        text: &str,
        entry: fpp_lsp_parser::TopEntryPoint,
    ) -> Arc<fpp_lsp_parser::Parse> {
        let mut last = self
            .last
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        let found = (last.iter())
            .position(|kept| kept.uri == uri && kept.entry == entry && kept.text == text);
        if let Some(found) = found {
            // The one asked about last is kept longest
            let kept = last.remove(found);
            let parse = kept.parse.clone();
            last.push(kept);
            return parse;
        }
        let parse = Arc::new(fpp_lsp_parser::parse(text, entry));
        last.retain(|kept| kept.uri != uri || kept.entry != entry);
        if last.len() >= Self::KEPT {
            last.remove(0);
        }
        last.push(Parsed {
            uri: uri.to_string(),
            entry,
            text: text.to_string(),
            parse: parse.clone(),
        });
        parse
    }
}

/// The LSP range of a text range, in the encoding negotiated with the client.
fn text_range_to_range(lines: &LineIndex, encoding: PositionEncoding, range: TextRange) -> Range {
    crate::lsp::utils::range(lines, encoding, range.start(), range.end())
}
