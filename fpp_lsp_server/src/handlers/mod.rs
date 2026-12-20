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

/// The text of an open document, its source file if it has been analyzed, and
/// its lossless parse with the entry point that its include context gives.
fn parse_text_document(
    state: &GlobalState,
    uri: &Uri,
) -> Result<(String, Option<SourceFile>, fpp_lsp_parser::Parse)> {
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

    let parse = fpp_lsp_parser::parse(&text, entry_kind);
    Ok((text, source_file, parse))
}

/// The LSP range of a text range, in the encoding negotiated with the client.
fn text_range_to_range(lines: &LineIndex, encoding: PositionEncoding, range: TextRange) -> Range {
    crate::lsp::utils::range(lines, encoding, range.start(), range.end())
}
