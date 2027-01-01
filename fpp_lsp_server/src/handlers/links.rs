//! Document links: the files that `include` names. A `locate` has no link:
//! it names where a definition is, and go to definition on a use goes there.

use super::{parse_text_document, text_range_to_range};
use crate::global_state::GlobalState;
use crate::lsp::capabilities::PositionEncoding;
use anyhow::Result;
use fpp_core::LineIndex;
use fpp_lsp_parser::{SyntaxKind, SyntaxNode, SyntaxToken, VisitorResult};
use lsp_types::{DocumentLink, Uri};
use serde::{Deserialize, Serialize};
use std::str::FromStr;

#[derive(Debug, Serialize, Deserialize)]
struct DocumentLinkData {
    pub origin_uri: Uri,
    pub relative_path: String,
}

struct DocumentLinksVisitor<'a> {
    uri: Uri,
    lines: &'a LineIndex,
    encoding: PositionEncoding,
}
impl<'a> fpp_lsp_parser::Visitor for DocumentLinksVisitor<'a> {
    type State = Vec<DocumentLink>;

    fn visit_node(&self, state: &mut Self::State, node: &SyntaxNode) -> VisitorResult {
        match node.kind() {
            SyntaxKind::ROOT => VisitorResult::Recurse,
            SyntaxKind::DEF_MODULE => VisitorResult::Recurse,
            SyntaxKind::DEF_MODULE_TEMPLATE => VisitorResult::Recurse,
            SyntaxKind::SPEC_TEMPLATE_EXPAND => VisitorResult::Recurse,
            SyntaxKind::MODULE_MEMBER_LIST => VisitorResult::Recurse,
            SyntaxKind::DEF_COMPONENT => VisitorResult::Recurse,
            SyntaxKind::COMPONENT_MEMBER_LIST => VisitorResult::Recurse,
            SyntaxKind::DEF_STATE_MACHINE => VisitorResult::Recurse,
            SyntaxKind::STATE_MACHINE_MEMBER_LIST => VisitorResult::Recurse,
            SyntaxKind::DEF_STATE => VisitorResult::Recurse,
            SyntaxKind::STATE_MEMBER_LIST => VisitorResult::Recurse,
            SyntaxKind::DEF_TOPOLOGY => VisitorResult::Recurse,
            SyntaxKind::TOPOLOGY_MEMBER_LIST => VisitorResult::Recurse,
            SyntaxKind::TLM_PACKET_SET => VisitorResult::Recurse,
            SyntaxKind::TLM_PACKET_SET_MEMBER_LIST => VisitorResult::Recurse,
            SyntaxKind::SPEC_TLM_PACKET => VisitorResult::Recurse,
            SyntaxKind::TLM_PACKET_MEMBER_LIST => VisitorResult::Recurse,

            SyntaxKind::SPEC_INCLUDE => {
                // Get the string literal noting the file to include
                match node.first_child_or_token_by_kind(&|t| t == SyntaxKind::LITERAL_STRING) {
                    None => {}
                    Some(file) => {
                        let link = DocumentLink {
                            range: text_range_to_range(
                                self.lines,
                                self.encoding,
                                file.text_range(),
                            ),
                            target: None,
                            tooltip: None,
                            data: Some(
                                serde_json::to_value(DocumentLinkData {
                                    origin_uri: self.uri.clone(),
                                    relative_path: fpp_parser::string_literal_value(
                                        &file.to_string(),
                                    ),
                                })
                                .unwrap(),
                            ),
                        };

                        state.push(link);
                    }
                }

                VisitorResult::Next
            }

            _ => VisitorResult::Next,
        }
    }

    fn visit_token(&self, _: &mut Self::State, _: &SyntaxToken) {}
}

pub fn handle_document_link_request(
    state: &GlobalState,
    request: lsp_types::DocumentLinkParams,
) -> Result<Option<Vec<DocumentLink>>> {
    let (_, _, parse) = parse_text_document(state, &request.text_document.uri)?;
    let lines = state.vfs.get_lines(request.text_document.uri.as_str())?;

    let mut links = vec![];
    parse.visit(
        &mut links,
        &DocumentLinksVisitor {
            uri: request.text_document.uri.clone(),
            lines: &lines,
            encoding: state.capabilities.negotiated_encoding(),
        },
    );
    if links.is_empty() {
        Ok(None)
    } else {
        Ok(Some(links))
    }
}

pub fn handle_document_link_resolve(
    state: &GlobalState,
    request: DocumentLink,
) -> Result<DocumentLink> {
    let data: DocumentLinkData = match request.data {
        None => {
            return Err(crate::dispatcher::InvalidParams(
                "Document link has no data to resolve".to_string(),
            )
            .into());
        }
        Some(data) => serde_json::from_value(data)?,
    };

    let resolved = state
        .vfs
        .resolve_uri_relative_path(data.origin_uri.as_str(), &data.relative_path)?;
    Ok(DocumentLink {
        range: request.range,
        target: Some(Uri::from_str(&resolved)?),
        tooltip: None,
        data: None,
    })
}

/// Folding ranges for init specifiers: each multi-line `phase ... """..."""`
/// block folds down to its first line.
pub fn handle_folding_range(
    state: &GlobalState,
    request: lsp_types::FoldingRangeParams,
) -> Result<Option<Vec<lsp_types::FoldingRange>>> {
    let (_, _, parse) = parse_text_document(state, &request.text_document.uri)?;
    let lines = state.vfs.get_lines(request.text_document.uri.as_str())?;
    let encoding = state.capabilities.negotiated_encoding();

    let ranges: Vec<lsp_types::FoldingRange> = parse
        .syntax_node()
        .descendants()
        .filter(|n| n.kind() == SyntaxKind::SPEC_INIT)
        .filter_map(|n| {
            let range = text_range_to_range(&lines, encoding, n.text_range());
            (range.end.line > range.start.line).then_some(lsp_types::FoldingRange {
                start_line: range.start.line,
                start_character: Some(range.start.character),
                end_line: range.end.line,
                end_character: Some(range.end.character),
                kind: Some(lsp_types::FoldingRangeKind::Region),
                collapsed_text: None,
            })
        })
        .collect();

    Ok((!ranges.is_empty()).then_some(ranges))
}
