//! Formatting and code actions, the requests that answer with text edits.

use super::{parse_text_document, text_range_to_range};
use crate::global_state::GlobalState;
use crate::lsp::capabilities::PositionEncoding;
use crate::util::{nodes_at_offset, position_to_offset};
use anyhow::Result;
use fpp_analysis::semantics::{NameGroup, Symbol as SymbolKind, TlmPacketSet};
use fpp_ast::{AstNode, Node, TopologyMember};
use fpp_core::LineIndex;
use fpp_lsp_parser::{SyntaxKind, SyntaxNode, TextRange};
use lsp_types::{
    CodeAction, CodeActionKind, CodeActionOrCommand, CodeActionParams, CodeActionResponse,
    DocumentFormattingParams, TextEdit, WorkspaceEdit,
};

/// Resolve the [`fpp_format::FormatOptions`] for a document by discovering the
/// nearest `.fpp-format` file, walking up from the document's own directory.
///
/// The language server never applies command-line overrides, so the profile is
/// the discovered file layered over the built-in defaults. A missing config
/// yields defaults; a malformed config is logged and defaults are used (a
/// format-on-save must not fail the editor over a bad config file).
fn resolve_format_options(uri: &lsp_types::Uri) -> fpp_format::FormatOptions {
    let path = crate::uri::disk_path(uri);
    let dir = path.parent().unwrap_or_else(|| std::path::Path::new("."));
    match fpp_format::load_config(dir) {
        Ok(config) => config.into_options(),
        Err(err) => {
            tracing::warn!(
                "ignoring malformed {}: {}",
                fpp_format::CONFIG_FILE_NAME,
                err
            );
            fpp_format::FormatOptions::default()
        }
    }
}

/// The leading whitespace of the line that `offset` falls on
fn line_indent(text: &str, offset: usize) -> &str {
    let line_start = text[..offset].rfind('\n').map_or(0, |i| i + 1);
    let line = &text[line_start..];
    &line[..line.len() - line.trim_start_matches([' ', '\t']).len()]
}

fn first_child(node: &SyntaxNode, kind: SyntaxKind) -> Option<SyntaxNode> {
    node.children().find(|child| child.kind() == kind)
}

fn last_child(node: &SyntaxNode, kind: SyntaxKind) -> Option<SyntaxNode> {
    node.children().filter(|child| child.kind() == kind).last()
}

/// The edit that adds `channels` to the `omit` block of the telemetry packet set
/// `set`, opening a block if the set does not have one yet.
/// The line end that an edit of `text` writes: that of its first line
/// (`\r\n`, or `\n`, which a text of one line gets as well), so that an
/// edit leaves a file with the line ends it had
fn line_end(text: &str) -> &'static str {
    match text.find('\n') {
        Some(at) if text[..at].ends_with('\r') => "\r\n",
        _ => "\n",
    }
}

fn omit_channels_edit(
    text: &str,
    lines: &LineIndex,
    encoding: PositionEncoding,
    set: &SyntaxNode,
    channels: &[String],
    indent_width: usize,
) -> Option<TextEdit> {
    let indent = line_indent(text, set.text_range().start().into());
    let eol = line_end(text);
    let omit_list = first_child(set, SyntaxKind::TLM_PACKET_OMIT)
        .as_ref()
        .and_then(|omit| first_child(omit, SyntaxKind::TLM_PACKET_OMIT_MEMBER_LIST));
    let last_omitted = omit_list
        .as_ref()
        .and_then(|list| last_child(list, SyntaxKind::TLM_CHANNEL_IDENTIFIER));

    // A list written on one line stays on it
    if let (Some(list), Some(last)) = (&omit_list, &last_omitted)
        && !text[list.text_range()].contains('\n')
    {
        return Some(TextEdit {
            range: text_range_to_range(lines, encoding, TextRange::empty(last.text_range().end())),
            new_text: (channels.iter())
                .map(|channel| format!(", {channel}"))
                .collect(),
        });
    }

    // Lay the channels out the way the set already lays out a member on a line
    // of its own: a channel already marked omitted, else one of its packets. A
    // set with neither falls back to the configured indent width.
    let sibling = last_omitted.clone().or_else(|| {
        first_child(set, SyntaxKind::TLM_PACKET_SET_MEMBER_LIST)
            .as_ref()
            .and_then(|list| first_child(list, SyntaxKind::SPEC_TLM_PACKET))
    });
    let own_indent = sibling.and_then(|sibling| {
        let start = usize::from(sibling.text_range().start());
        let line_start = text[..start].rfind('\n').map_or(0, |i| i + 1);
        let before = &text[line_start..start];
        (before.trim_start_matches([' ', '\t']).is_empty()).then(|| before.to_string())
    });
    let member_indent = match own_indent {
        Some(own_indent) => own_indent,
        None => format!("{indent}{}", " ".repeat(indent_width)),
    };
    // The canonical style separates omitted channels by newlines rather than by
    // commas; see the `omit` blocks the formatter emits.
    let members: String = channels
        .iter()
        .map(|channel| format!("{eol}{member_indent}{channel}"))
        .collect();

    let (range, new_text) = match (&omit_list, &last_omitted) {
        // No `omit` block yet: open one after the packet set's member list.
        (None, _) => {
            let set_list = first_child(set, SyntaxKind::TLM_PACKET_SET_MEMBER_LIST)?;
            (
                TextRange::empty(set_list.text_range().end()),
                format!(" omit {{{members}{eol}{indent}}}"),
            )
        }
        // Append after the last channel already marked omitted, so that anything
        // else in the block is left alone.
        (Some(_), Some(last)) => (TextRange::empty(last.text_range().end()), members),
        // An empty block has no member to append to: fill in its body.
        (Some(list), None) => {
            let open = list.first_child_or_token_by_kind(&|kind| kind == SyntaxKind::LEFT_CURLY)?;
            let close =
                list.first_child_or_token_by_kind(&|kind| kind == SyntaxKind::RIGHT_CURLY)?;
            (
                TextRange::new(open.text_range().end(), close.text_range().start()),
                format!("{members}{eol}{indent}"),
            )
        }
    };

    Some(TextEdit {
        range: text_range_to_range(lines, encoding, range),
        new_text,
    })
}

/// The position of the packet set that a code action request is about: the
/// start of the first packet set (from `telemetry` to its `}`) that shares a
/// position with the range of the request. The ends count, of the range and
/// of the packet set: a cursor (an empty range) right before `telemetry` or
/// right after the `}` is in the set, and so is a selection that ends where
/// the set starts.
fn packet_set_in_range(
    state: &GlobalState,
    request: &CodeActionParams,
) -> Option<(u32, SyntaxNode)> {
    let uri = &request.text_document.uri;
    let start = position_to_offset(state, uri, &request.range.start)?;
    let end = position_to_offset(state, uri, &request.range.end)?;
    let (_, _, parse) = parse_text_document(state, uri).ok()?;
    let written = |node: &fpp_lsp_parser::SyntaxNode| {
        let mut tokens = (node.descendants_with_tokens())
            .filter_map(|element| element.into_token())
            .filter(|token| {
                !matches!(
                    token.kind(),
                    SyntaxKind::WHITESPACE | SyntaxKind::COMMENT | SyntaxKind::EOL
                ) && !token.text().trim().is_empty()
            });
        let first = tokens.next()?;
        let last = tokens.last().unwrap_or_else(|| first.clone());
        Some((
            u32::from(first.text_range().start()),
            u32::from(last.text_range().end()),
        ))
    };
    (parse.syntax_node().descendants())
        .filter(|node| node.kind() == SyntaxKind::TLM_PACKET_SET)
        .filter_map(|node| Some((written(&node)?, node)))
        .find(|((first, last), _)| *first <= end && start <= *last)
        .map(|((first, _), node)| (first, node))
}

/// The shortest name of `instance` that resolves to it where the members
/// of the topology `topology` are written, as the analysis resolves a
/// qualified identifier there (the first identifier in the scopes around
/// the topology, innermost first; each one after it in the scope of what
/// the one before names). `None` when no name does.
///
/// The fully qualified name is not such a name in general: in
/// `module Ref { topology Ref { ... } }`, as every F Prime deployment is
/// written, `Ref.c` names the topology `Ref`, which is no qualifier
/// (fifteenth review, finding 2).
fn instance_name_at(
    analysis: &fpp_analysis::Analysis,
    topology: &SymbolKind,
    instance: &fpp_analysis::semantics::ComponentInstance,
) -> Option<String> {
    let group = NameGroup::PortInterfaceInstance;
    let symbol = analysis.get_symbol(&*instance.node)?;
    let qualified = instance.get_qualified_name();
    let parts: Vec<&str> = qualified.split('.').collect();
    let scopes = analysis.nested_scope_at(topology);
    let resolves = |name: &[&str]| {
        let (first, rest) = name.split_first()?;
        let mut named = scopes.get(false, |owner| analysis.get_scope(owner)?.get(group, first))?;
        for part in rest {
            named = analysis.lookup_scope(&named)?.get(group, part)?;
        }
        Some(named == symbol)
    };
    (0..parts.len())
        .rev()
        .map(|start| &parts[start..])
        .find(|name| resolves(name) == Some(true))
        .map(|name| fpp_name(name.iter().copied()))
}

/// A name as FPP text: every identifier of it through the one function that
/// escapes a keyword (`CdhCore.$health`).
fn fpp_name<'a>(parts: impl Iterator<Item = &'a str>) -> String {
    parts
        .map(fpp_lexer::escaped_identifier)
        .collect::<Vec<_>>()
        .join(".")
}

/// The quick fix that marks every telemetry channel left uncovered by the packet
/// set under the request's cursor as omitted.
///
/// The fix is offered wherever the range of the request shares a position with
/// the packet set (`packet_set_in_range`) rather than on the channels
/// themselves: an uncovered channel has no mention in the packet set at all, and
/// that is where the error is reported.
fn omit_uncovered_channels_action(
    state: &GlobalState,
    request: &CodeActionParams,
) -> Option<CodeAction> {
    let uri = &request.text_document.uri;
    let (offset, set) = packet_set_in_range(state, request)?;
    let set_node =
        nodes_at_offset(state, uri, offset)?
            .into_iter()
            .find_map(|node| match node {
                Node::SpecTlmPacketSet(node) => Some(node),
                _ => None,
            })?;

    // The topology whose dictionary the packet set has to cover. Only deployment
    // topologies have a dictionary, and `include` members have already been
    // spliced into `members`, so the packet set is a direct member of the
    // topology even when it is written in a separate file.
    let analysis = &state.analysis;
    let (symbol, topology, dictionary) =
        analysis.dictionary_map.iter().find_map(|(symbol, d)| {
            let SymbolKind::Topology(def) = symbol else {
                return None;
            };
            let contains_set = def.members.iter().any(|member| {
            matches!(member, TopologyMember::SpecTlmPacketSet(node) if node.id() == set_node.id())
        });
            if !contains_set {
                return None;
            }
            Some((symbol, analysis.topology_map.get(symbol)?, d))
        })?;

    // Each channel as its name resolves where the packet set is written: a
    // name that the edit writes is read there by `fpp-check`. A channel of
    // an instance that no name reaches from there (every qualifier of it
    // is hidden by a nearer definition) cannot be written, and then no
    // edit is offered: one that omits the others would not make the set
    // complete.
    let channels: Vec<String> =
        TlmPacketSet::get_uncovered_channels_for_node(analysis, dictionary, topology, set_node)
            .into_iter()
            .map(|entry| {
                let instance = instance_name_at(analysis, symbol, &entry.instance)?;
                let channel = fpp_lexer::escaped_identifier(entry.tlm_channel.get_name());
                Some(format!("{instance}.{channel}"))
            })
            .collect::<Option<_>>()?;
    if channels.is_empty() {
        return None;
    }

    let (text, _, parse) = parse_text_document(state, uri).ok()?;
    if !parse.errors().is_empty() {
        tracing::warn!(
            "Cannot edit an omit block with parse errors: {:?}",
            parse.errors()
        );
        return None;
    }
    let lines = state.vfs.get_lines(uri.as_str()).ok()?;
    let indent_width = resolve_format_options(uri).indent_width;
    let edit = omit_channels_edit(
        &text,
        &lines,
        state.capabilities.negotiated_encoding(),
        &set,
        &channels,
        indent_width,
    )?;

    // Attaching the diagnostics the fix addresses lets the client surface the
    // action on the squiggle rather than only in the refactor menu.
    let set_range = text_range_to_range(
        &lines,
        state.capabilities.negotiated_encoding(),
        set.text_range(),
    );
    let diagnostics: Vec<lsp_types::Diagnostic> = request
        .context
        .diagnostics
        .iter()
        .filter(|diagnostic| {
            diagnostic.source.as_deref() == Some("fpp")
                && diagnostic.range.start <= set_range.end
                && diagnostic.range.end >= set_range.start
        })
        .cloned()
        .collect();

    Some(CodeAction {
        title: format!(
            "Omit {} telemetry channel{}",
            channels.len(),
            if channels.len() == 1 { "" } else { "s" }
        ),
        kind: Some(CodeActionKind::QUICKFIX),
        diagnostics: (!diagnostics.is_empty()).then_some(diagnostics),
        edit: Some(WorkspaceEdit {
            changes: Some([(uri.clone(), vec![edit])].into_iter().collect()),
            ..Default::default()
        }),
        ..Default::default()
    })
}

pub fn handle_code_action(
    state: &GlobalState,
    request: CodeActionParams,
) -> Result<Option<CodeActionResponse>> {
    let lines = state.vfs.get_lines(request.text_document.uri.as_str())?;
    crate::lsp::utils::text_range(
        &lines,
        state.capabilities.negotiated_encoding(),
        request.range,
    )?;
    let actions: Vec<CodeActionOrCommand> = omit_uncovered_channels_action(state, &request)
        .map(CodeActionOrCommand::CodeAction)
        .into_iter()
        .collect();

    if actions.is_empty() {
        Ok(None)
    } else {
        Ok(Some(actions))
    }
}

pub fn handle_formatting(
    state: &GlobalState,
    request: DocumentFormattingParams,
) -> Result<Option<Vec<TextEdit>>> {
    let lines = state.vfs.get_lines(request.text_document.uri.as_str())?;
    let (original, _, parse) = parse_text_document(state, &request.text_document.uri)?;

    if !parse.errors().is_empty() {
        tracing::warn!("Cannot format with parse errors: {:?}", parse.errors());
        return Ok(None);
    }

    // Format the entire document
    let syntax = parse.syntax_node();
    let options = resolve_format_options(&request.text_document.uri);
    let text = fpp_format::Formatter::new(options).format(&syntax);
    // The formatter ends lines with `\n`: a file of `\r\n` keeps its own
    let text = match line_end(&original) {
        "\n" => text,
        eol => text.replace("\r\n", "\n").replace('\n', eol),
    };

    // No edit for a file that is formatted: a client that applies one marks
    // the file as changed, and drops its folds and marks
    if text == original {
        return Ok(Some(vec![]));
    }

    // Replace the range spanning the entire *original* document. The range must
    // be derived from the original length, not the formatted length, otherwise
    // a shorter result leaves trailing original bytes (e.g. a stray `}`) behind.
    let orig_len = fpp_lsp_parser::TextSize::from(original.len() as u32);
    let text_range = fpp_lsp_parser::TextRange::new(0.into(), orig_len);
    let range = text_range_to_range(&lines, state.capabilities.negotiated_encoding(), text_range);

    Ok(Some(vec![TextEdit {
        range,
        new_text: text,
    }]))
}
