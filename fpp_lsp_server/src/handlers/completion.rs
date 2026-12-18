//! Completion.

use crate::global_state::GlobalState;
use crate::util::{
    completion_items_for_port_instance, completion_items_for_port_match,
    completion_items_for_postfix_expr, completion_items_for_qual_ident, completion_items_for_sm,
    completion_items_for_sm_state, completion_items_for_tlm_channel,
    completion_items_in_name_group, position_to_offset,
};
use anyhow::Result;
use fpp_analysis::semantics::NameGroup;
use fpp_lsp_parser::{SyntaxKind, SyntaxNode, SyntaxToken, TextRange, TokenAtOffset};
use lsp_types::{CompletionItem, CompletionItemKind, CompletionParams, CompletionResponse};

/// Determine the required port direction for a port-instance identifier, based
/// on which connection endpoint (if any) encloses it.
///
/// The `from` side of a connection accepts only output ports and the `to` side
/// only input ports. A topology port alias (`port Foo = i.p`) may re-export a
/// port of either direction, so it is left unfiltered (`None`) — the direction
/// of the port being *used* is still surfaced via each item's detail.
fn connection_endpoint_direction(pii: &SyntaxNode) -> Option<fpp_analysis::semantics::Direction> {
    use fpp_analysis::semantics::Direction;
    pii.ancestors().find_map(|s| match s.kind() {
        SyntaxKind::CONNECTION_FROM => Some(Direction::Output),
        SyntaxKind::CONNECTION_TO => Some(Direction::Input),
        _ => None,
    })
}

/// Classify a state machine completion context from the token to the left of
/// the cursor.
///
/// State machine transitions reference four kinds of definitions in distinct
/// syntactic positions:
///   * actions in `do { <here> }`
///   * a guard after `if <here>`
///   * a signal after `on <here>`
///   * a state or choice after `enter <here>`
///
/// The context is recognized either from the keyword just typed (`do`/`if`/
/// `on`/`enter`, when nothing follows yet) or from the enclosing grammar rule
/// (when a partial name is being typed). `enter` targets are checked before the
/// dot-qualified `QUAL_IDENT` handling elsewhere, since that path returns early
/// for `TRANSITION_EXPR`.
fn state_machine_completion_kind(
    left_token: &SyntaxToken,
    cursor_pos: fpp_lsp_parser::TextSize,
) -> Option<crate::util::SmCompletionKind> {
    use crate::util::SmCompletionKind;

    // A `do { ... }` action list: the cursor is within the do-expression, and
    // any preceding `enter` (which would make this a transition target) is not
    // an ancestor of a do-expression member.
    let in_do_expr = left_token
        .parent_ancestors()
        .take_while(|s| s.kind() != SyntaxKind::TRANSITION_EXPR)
        .any(|s| s.kind() == SyntaxKind::DO_EXPR);
    if in_do_expr {
        return Some(SmCompletionKind::Action);
    }

    // Directly after one of the introducing keywords, before a name is typed.
    match left_token.kind() {
        SyntaxKind::DO_KW => return Some(SmCompletionKind::Action),
        SyntaxKind::IF_KW => return Some(SmCompletionKind::Guard),
        SyntaxKind::ON_KW => return Some(SmCompletionKind::Signal),
        SyntaxKind::ENTER_KW => return Some(SmCompletionKind::StateOrChoice),
        _ => {}
    }

    // A state/choice transition target: `enter <qual ident>`.
    if left_token
        .parent_ancestors()
        .any(|s| s.kind() == SyntaxKind::TRANSITION_EXPR)
    {
        return Some(SmCompletionKind::StateOrChoice);
    }

    // Within a state transition (`on <signal> [if <guard>] ...`): a `NAME_REF`
    // is the guard; the bare signal identifier sits directly under the spec.
    if let Some(spec) = left_token
        .parent_ancestors()
        .find(|s| s.kind() == SyntaxKind::SPEC_STATE_TRANSITION)
    {
        if left_token
            .parent_ancestors()
            .any(|s| s.kind() == SyntaxKind::NAME_REF)
        {
            return Some(SmCompletionKind::Guard);
        }
        // The signal is the first identifier of the spec; only treat the cursor
        // as the signal position while it is at or before that identifier.
        if let Some(signal_ident) = spec
            .children_with_tokens()
            .filter_map(|c| c.into_token())
            .find(|t| t.kind() == SyntaxKind::IDENT)
            && cursor_pos <= signal_ident.text_range().end()
        {
            return Some(SmCompletionKind::Signal);
        }
    }

    // The guard of a choice definition: `choice C { if <here> ... }`.
    if left_token
        .parent_ancestors()
        .any(|s| s.kind() == SyntaxKind::NAME_REF)
        && left_token
            .parent_ancestors()
            .any(|s| s.kind() == SyntaxKind::DEF_CHOICE)
    {
        return Some(SmCompletionKind::Guard);
    }

    None
}

/// Whether the cursor starts a name of the implements clause of a topology: the
/// token to its left is the `implements` keyword or a comma between the port
/// interface names of the clause.
///
/// The list of names may be empty, so a missing name there is no syntax error
/// and the error-driven completion does not reach it.
fn starts_implements_clause_name(left_token: &SyntaxToken) -> bool {
    matches!(
        left_token.kind(),
        SyntaxKind::IMPLEMENTS_KW | SyntaxKind::COMMA
    ) && left_token
        .parent()
        .is_some_and(|p| p.kind() == SyntaxKind::IMPLEMENTS_CLAUSE)
}

/// The names of the types of the language, then those of the model, where
/// a type name starts
fn type_name_items(
    state: &GlobalState,
    element: fpp_lsp_parser::SyntaxElement,
    cursor_pos: fpp_lsp_parser::TextSize,
    uri: &lsp_types::Uri,
) -> Vec<CompletionItem> {
    const BUILT_IN: [&str; 12] = [
        "U8", "I8", "U16", "I16", "U32", "I32", "U64", "I64", "F32", "F64", "string", "bool",
    ];
    let built_in = BUILT_IN.into_iter().map(|name| CompletionItem {
        label: name.to_string(),
        kind: Some(CompletionItemKind::CLASS),
        ..Default::default()
    });
    let of_the_model =
        completion_items_for_qual_ident(state, element, cursor_pos, NameGroup::Type, uri)
            .unwrap_or_default();
    built_in.chain(of_the_model).collect()
}

/// Whether a connection of a connection graph starts at the cursor: the
/// cursor is in the list of connections, and the token before it is the
/// `{` of the list or the end of the connection before
fn starts_connection(
    root: &SyntaxNode,
    left: &SyntaxToken,
    cursor_pos: fpp_lsp_parser::TextSize,
) -> bool {
    let nearest = |node: Option<SyntaxNode>| {
        node.into_iter()
            .flat_map(|node| node.ancestors())
            .find(|node| {
                matches!(
                    node.kind(),
                    SyntaxKind::CONNECTION | SyntaxKind::CONNECTION_MEMBER_LIST
                )
            })
    };
    let at = root.covering_element(TextRange::new(cursor_pos, cursor_pos));
    let at = at.as_node().cloned().or_else(|| at.parent());
    let in_list = |node: Option<SyntaxNode>| {
        nearest(node).is_some_and(|node| node.kind() == SyntaxKind::CONNECTION_MEMBER_LIST)
    };
    let ends_one = left.kind() == SyntaxKind::LEFT_CURLY && in_list(left.parent())
        || nearest(left.parent()).is_some_and(|node| {
            node.kind() == SyntaxKind::CONNECTION
                && node.text_range().end() == left.text_range().end()
                && left.kind() != SyntaxKind::RIGHT_ARROW
        });
    ends_one && (in_list(at) || left.text_range().end() < cursor_pos)
}

/// Whether `left` is the `=` of `type A =`
fn starts_alias_type(left: &SyntaxToken) -> bool {
    let before = |token: &SyntaxToken| {
        std::iter::successors(token.prev_token(), SyntaxToken::prev_token).find(|token| {
            !matches!(
                token.kind(),
                SyntaxKind::EOL
                    | SyntaxKind::COMMENT
                    | SyntaxKind::WHITESPACE
                    | SyntaxKind::PRE_ANNOTATION
                    | SyntaxKind::POST_ANNOTATION
            )
        })
    };
    left.kind() == SyntaxKind::EQUALS
        && before(left)
            .filter(|name| name.kind() == SyntaxKind::IDENT)
            .and_then(|name| before(&name))
            .is_some_and(|token| token.kind() == SyntaxKind::TYPE_KW)
}

/// Whether an expression may start after `left` where the parser asks for
/// none: after the `[` of an array, of a size or of an index, and after
/// the `,` of an array
fn starts_optional_expression(left: &SyntaxToken) -> bool {
    match left.kind() {
        SyntaxKind::LEFT_SQUARE => true,
        SyntaxKind::COMMA => {
            left.parent().map(|p| p.kind()) == Some(SyntaxKind::EXPR_ARRAY_MEMBER_LIST)
        }
        _ => false,
    }
}

/// A name that stands at the cursor while its place is read
const PLACEHOLDER: &str = "fppCursorPlace";

/// The text in which the place of the cursor is read, and where the place
/// starts. What may be written at a place does not depend on how much of
/// a name is written there: the word at the cursor (a name or a keyword
/// that the cursor is in or at the end of, else a name or a number that
/// starts at the cursor) is replaced by [`PLACEHOLDER`], and where there is no word the
/// placeholder is inserted. So a name is always written at the place, the
/// text around it is read as it is, and the rule of the grammar that the
/// placeholder is in says what the place is. The candidates are those of
/// the place; the client keeps the ones that start as the word does.
/// `None` inside a token that is no word (a string, a comment, a number).
fn place_text(
    mut text: String,
    entry_kind: fpp_lsp_parser::TopEntryPoint,
    cursor_pos: fpp_lsp_parser::TextSize,
) -> Option<(String, fpp_lsp_parser::TextSize)> {
    let root = fpp_lsp_parser::parse(&text, entry_kind).syntax_node();
    let word = |token: &SyntaxToken| token.kind() == SyntaxKind::IDENT || token.kind().is_keyword();
    let blank =
        |token: &SyntaxToken| matches!(token.kind(), SyntaxKind::WHITESPACE | SyntaxKind::EOL);
    let replaced = match root.token_at_offset(cursor_pos) {
        TokenAtOffset::None => TextRange::empty(cursor_pos),
        TokenAtOffset::Single(token) if word(&token) => token.text_range(),
        TokenAtOffset::Single(token)
            if blank(&token)
                || token.text_range().start() == cursor_pos
                || token.text_range().end() == cursor_pos =>
        {
            TextRange::empty(cursor_pos)
        }
        TokenAtOffset::Single(_) => return None,
        TokenAtOffset::Between(left, _) if word(&left) => left.text_range(),
        TokenAtOffset::Between(_, right)
            if matches!(
                right.kind(),
                SyntaxKind::IDENT | SyntaxKind::LITERAL_INT | SyntaxKind::LITERAL_FLOAT
            ) =>
        {
            right.text_range()
        }
        TokenAtOffset::Between(..) => TextRange::empty(cursor_pos),
    };
    text.replace_range(
        usize::from(replaced.start())..usize::from(replaced.end()),
        &format!("{PLACEHOLDER} "),
    );
    Some((text, replaced.start()))
}

/// The names that a qualified identifier may name, by the rule that it is
/// written in
fn name_group_of(rule: SyntaxKind) -> Option<NameGroup> {
    match rule {
        SyntaxKind::DEF_COMPONENT_INSTANCE => Some(NameGroup::Component),
        // A topology is in the name group of the instances
        SyntaxKind::DEF_SYSTEM => Some(NameGroup::PortInterfaceInstance),
        SyntaxKind::IMPLEMENTS_CLAUSE => Some(NameGroup::PortInterface),
        SyntaxKind::SPEC_CONNECTION_GRAPH_PATTERN => Some(NameGroup::PortInterfaceInstance),
        SyntaxKind::PATTERN_TARGET_MEMBER_LIST => Some(NameGroup::PortInterfaceInstance),
        SyntaxKind::SPEC_INTERFACE_IMPORT => Some(NameGroup::PortInterface),
        SyntaxKind::SPEC_INSTANCE => Some(NameGroup::PortInterfaceInstance),
        SyntaxKind::SPEC_LOC => None,
        SyntaxKind::SPEC_PORT_INSTANCE_GENERAL => Some(NameGroup::Port),
        SyntaxKind::SPEC_STATE_MACHINE_INSTANCE => Some(NameGroup::StateMachine),
        SyntaxKind::SPEC_TEMPLATE_EXPAND => Some(NameGroup::Template),
        // The only template argument written as a bare qualified identifier
        // is an interface instance; a constant argument is an expression and
        // a type argument is a type name, both of which nest deeper.
        SyntaxKind::TEMPLATE_ARG => Some(NameGroup::PortInterfaceInstance),
        // Likewise, the only qualified identifier in a template parameter is
        // the port interface an instance parameter declares.
        SyntaxKind::TEMPLATE_PARAM => Some(NameGroup::PortInterface),
        SyntaxKind::TYPE_NAME => Some(NameGroup::Type),
        _ => None,
    }
}

/// The names before the last dot that ends at or before the cursor in a
/// flat `IDENT (DOT IDENT)*` identifier (the receiver of the name at the
/// cursor), and whether there is such a dot
fn receiver_at(
    identifier: &SyntaxNode,
    cursor_pos: fpp_lsp_parser::TextSize,
) -> (Vec<SyntaxToken>, bool) {
    let tokens = || {
        identifier
            .descendants_with_tokens()
            .filter_map(|s| s.as_token().cloned())
    };
    let last_dot_start = tokens()
        .filter(|t| t.kind() == SyntaxKind::DOT && t.text_range().end() <= cursor_pos)
        .map(|t| t.text_range().start())
        .max();
    let receiver = match last_dot_start {
        Some(dot_start) => tokens()
            .filter(|t| t.kind() == SyntaxKind::IDENT && t.text_range().end() <= dot_start)
            .collect(),
        None => vec![],
    };
    (receiver, last_dot_start.is_some())
}

pub fn handle_completion(
    state: &GlobalState,
    request: CompletionParams,
) -> Result<Option<CompletionResponse>> {
    let uri = request.text_document_position.text_document.uri;

    let text: String = state.vfs.read_sync(uri.as_str())?;

    let Some(cursor_pos) =
        position_to_offset(state, &uri, &request.text_document_position.position)
    else {
        return Ok(None);
    };
    let cursor_pos = fpp_lsp_parser::TextSize::from(cursor_pos);

    let parse_kind = match state.files.get(uri.as_str()) {
        None => fpp_parser::IncludeParentKind::Module,
        Some(source_files) => {
            // This file may have been included in multiple spots
            // We should choose the most 'permissive' syntax entry point
            source_files
                .iter()
                .map(|f| match state.analysis.include_context_map.get(f) {
                    Some(kind) => *kind,
                    None => fpp_parser::IncludeParentKind::Module,
                })
                .max()
                .unwrap_or(fpp_parser::IncludeParentKind::Module)
        }
    };

    let entry_kind = match parse_kind {
        fpp_parser::IncludeParentKind::Component => fpp_lsp_parser::TopEntryPoint::Component,
        fpp_parser::IncludeParentKind::Module => fpp_lsp_parser::TopEntryPoint::Module,
        fpp_parser::IncludeParentKind::TlmPacket => fpp_lsp_parser::TopEntryPoint::TlmPacket,
        fpp_parser::IncludeParentKind::TlmPacketSet => fpp_lsp_parser::TopEntryPoint::TlmPacketSet,
        fpp_parser::IncludeParentKind::Topology => fpp_lsp_parser::TopEntryPoint::Topology,
        fpp_parser::IncludeParentKind::StateMachine => fpp_lsp_parser::TopEntryPoint::StateMachine,
        fpp_parser::IncludeParentKind::State => fpp_lsp_parser::TopEntryPoint::State,
    };

    let Some((text, cursor_pos)) = place_text(text, entry_kind, cursor_pos) else {
        return Ok(None);
    };

    let parse = fpp_lsp_parser::parse(&text, entry_kind);

    fn non_white_space_left(root: &SyntaxNode, mut l: SyntaxToken) -> SyntaxToken {
        loop {
            match l.kind() {
                SyntaxKind::EOL
                | SyntaxKind::COMMENT
                | SyntaxKind::WHITESPACE
                | SyntaxKind::PRE_ANNOTATION
                | SyntaxKind::POST_ANNOTATION => {
                    // `prev_token()` dead-ends on trailing zero-width nodes (e.g.
                    // an empty `CONNECTION_TO` after `->`). Fall back to
                    // `token_at_offset` at this token's start, which crosses
                    // empty nodes; the range guard prevents looping on self.
                    let prev = l.prev_token().or_else(|| {
                        match root.token_at_offset(l.text_range().start()) {
                            TokenAtOffset::Between(a, _) => Some(a),
                            TokenAtOffset::Single(t) => Some(t),
                            TokenAtOffset::None => None,
                        }
                        .filter(|t| t.text_range() != l.text_range())
                    });
                    l = match prev {
                        Some(ll) => ll,
                        None => return l,
                    };
                }
                _ => return l,
            }
        }
    }

    fn non_white_space_right(mut r: SyntaxToken) -> SyntaxToken {
        loop {
            match r.kind() {
                SyntaxKind::EOL
                | SyntaxKind::COMMENT
                | SyntaxKind::WHITESPACE
                | SyntaxKind::PRE_ANNOTATION
                | SyntaxKind::POST_ANNOTATION => {
                    r = match r.next_token() {
                        Some(ll) => ll,
                        None => return r,
                    };
                }
                _ => return r,
            }
        }
    }

    let root = parse.syntax_node();
    let cursor_token = root.token_at_offset(cursor_pos);

    // Don't offer completions when the cursor sits inside a comment. Comments are
    // trivia the generic branches below happily skip over (via
    // `non_white_space_left`), so without this guard we'd complete against the
    // preceding code token as if the comment weren't there. A comment spans
    // `[start, end)`; treat the cursor as "inside" it anywhere past the leading
    // `#` (`Single`), and at the trailing edge (`Between` with the comment on the
    // left). The leading boundary itself (`Between` with the comment on the
    // right) is still real code position, so completion is allowed there.
    let in_comment = match &cursor_token {
        TokenAtOffset::None => false,
        TokenAtOffset::Single(tok) => tok.kind() == SyntaxKind::COMMENT,
        TokenAtOffset::Between(l, _) => l.kind() == SyntaxKind::COMMENT,
    };
    if in_comment {
        return Ok(None);
    }

    let expected_error_range = match &cursor_token {
        TokenAtOffset::None => return Ok(None),
        TokenAtOffset::Single(tok) => non_white_space_left(&root, tok.clone())
            .text_range()
            .cover(non_white_space_right(tok.clone()).text_range()),
        TokenAtOffset::Between(l, r) => non_white_space_left(&root, l.clone())
            .text_range()
            .cover(non_white_space_right(r.clone()).text_range()),
    };

    let left_token = match &cursor_token {
        TokenAtOffset::None => return Ok(None),
        TokenAtOffset::Single(tok) => non_white_space_left(&root, tok.clone()),
        TokenAtOffset::Between(l, _) => non_white_space_left(&root, l.clone()),
    };

    // The name at the place: the placeholder, when it is read as a name
    let placeholder = match &cursor_token {
        TokenAtOffset::Single(token) | TokenAtOffset::Between(_, token)
            if token.text() == PLACEHOLDER =>
        {
            Some(token.clone())
        }
        _ => None,
    };
    // State/choice transition targets (`enter A.B.C`) descend one nesting level
    // at a time. This is handled before the generic qualified-identifier branch
    // and independently of whether the cursor follows a dot, so it covers the
    // first segment (`enter A`), a partial child (`enter A.B`), and just after a
    // dot (`enter A.`). The qualifier is every identifier before the final dot;
    // the (possibly partial) segment at the cursor is excluded.
    if let Some(qual_ident) = left_token
        .parent_ancestors()
        .find(|s| s.kind() == SyntaxKind::QUAL_IDENT)
        && qual_ident.parent().map(|p| p.kind()) == Some(SyntaxKind::TRANSITION_EXPR)
    {
        let last_dot_end = qual_ident
            .descendants_with_tokens()
            .filter_map(|s| s.as_token().cloned())
            .filter(|t| t.kind() == SyntaxKind::DOT && t.text_range().end() <= cursor_pos)
            .map(|t| t.text_range().end())
            .max();

        let qualifier: Vec<String> = qual_ident
            .descendants_with_tokens()
            .filter_map(|s| s.as_token().cloned())
            .filter(|t| {
                t.kind() == SyntaxKind::IDENT
                    && last_dot_end.is_some_and(|dot_end| t.text_range().end() < dot_end)
            })
            .map(|t| t.text().to_string())
            .collect();

        return Ok(
            completion_items_for_sm_state(state, &uri, cursor_pos.into(), &qualifier)
                .map(CompletionResponse::Array),
        );
    }

    // The qualified identifier at the place, in a rule that says what it
    // names: every part of it, the first as the ones after a dot
    let named = (placeholder.iter().chain([&left_token]))
        .filter_map(|token| {
            token
                .parent_ancestors()
                .find(|s| s.kind() == SyntaxKind::QUAL_IDENT)
        })
        .find_map(|qual_ident| {
            let group = name_group_of(qual_ident.parent()?.kind())?;
            Some((qual_ident, group))
        })
        .filter(|_| placeholder.is_some() || left_token.kind() == SyntaxKind::DOT);

    if let Some((qual_ident, ng)) = named {
        let first = left_token.kind() != SyntaxKind::DOT;
        Ok(if first && matches!(ng, NameGroup::Type) {
            Some(type_name_items(state, qual_ident.into(), cursor_pos, &uri))
        } else {
            completion_items_for_qual_ident(state, qual_ident.into(), cursor_pos, ng, &uri)
        }
        .map(CompletionResponse::Array))
    } else if left_token.kind() == SyntaxKind::DOT
        && let Some(postfix_expr) = left_token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::EXPR_POSTFIX)
    {
        // Member selection on value expressions (e.g. `a.b.c.`)
        Ok(
            completion_items_for_postfix_expr(state, &postfix_expr, cursor_pos, &uri)
                .map(CompletionResponse::Array),
        )
    } else if let Some(channel) = (placeholder.iter().chain([&left_token])).find_map(|token| {
        token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::TLM_CHANNEL_IDENTIFIER)
    }) {
        // A channel of a packet (`instance.channel`): as a port instance
        // identifier, with the channels of the instance for its ports
        let (receiver_tokens, after_dot) = receiver_at(&channel, cursor_pos);
        Ok(
            completion_items_for_tlm_channel(state, &receiver_tokens, after_dot, cursor_pos, &uri)
                .map(CompletionResponse::Array),
        )
    } else if let Some(pii) = (placeholder.iter().chain([&left_token])).find_map(|token| {
        token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::PORT_INSTANCE_IDENTIFIER)
    }) {
        // Completion inside a port-instance identifier (`instance.PortName`),
        // used by topology connection endpoints and topology port aliases.
        //
        // The identifier is a flat `IDENT (DOT IDENT)*` sequence. If the cursor
        // follows a dot we are completing a port name (or a nested instance);
        // otherwise we are on the first bare segment and complete instance names.
        let (receiver_tokens, after_dot) = receiver_at(&pii, cursor_pos);

        // Ports on the `from` side of `->` must be outputs, the `to` side
        // inputs. Topology port aliases (and anything else) are unfiltered.
        let direction_filter = connection_endpoint_direction(&pii);

        Ok(completion_items_for_port_instance(
            state,
            &receiver_tokens,
            after_dot,
            direction_filter,
            cursor_pos,
            &uri,
        )
        .map(CompletionResponse::Array))
    } else if left_token.kind() == SyntaxKind::RIGHT_ARROW
        && left_token
            .parent_ancestors()
            .any(|s| s.kind() == SyntaxKind::CONNECTION)
    {
        // Just after the `->` in a connection (`a.b -> `), before any `to`
        // endpoint identifier has been typed. The empty CONNECTION_TO endpoint
        // does not contain the cursor, so complete the first segment (an
        // interface-instance name) directly.
        Ok(completion_items_for_port_instance(
            state,
            &[],
            false,
            Some(fpp_analysis::semantics::Direction::Input),
            cursor_pos,
            &uri,
        )
        .map(CompletionResponse::Array))
    } else if starts_connection(&root, &left_token, cursor_pos) {
        // Where a connection starts, nothing of it is written, so there
        // is no source endpoint that contains the cursor
        Ok(completion_items_for_port_instance(
            state,
            &[],
            false,
            Some(fpp_analysis::semantics::Direction::Output),
            cursor_pos,
            &uri,
        )
        .map(CompletionResponse::Array))
    } else if let Some(match_node) = left_token
        .parent_ancestors()
        .find(|s| s.kind() == SyntaxKind::MATCH_KW)
    {
        // Completion for a port-match specifier (`match a with b`). The node
        // (kind `MATCH_KW`) holds two `NAME_REF` port names. Per the matched
        // numbering convention the first is an output port and the second an
        // input port. Decide which name the cursor is on: everything up to and
        // including the `with` keyword is the first (output) name; after it is
        // the second (input) name.
        // Use `descendants_with_tokens` since an incomplete first name parks the
        // `with` keyword inside an ERROR node rather than as a direct child.
        let with_end = match_node
            .descendants_with_tokens()
            .filter_map(|c| c.into_token())
            .find(|t| t.kind() == SyntaxKind::WITH_KW)
            .map(|t| t.text_range().end());

        let direction = match with_end {
            Some(end) if cursor_pos >= end => fpp_analysis::semantics::Direction::Input,
            _ => fpp_analysis::semantics::Direction::Output,
        };

        Ok(
            completion_items_for_port_match(state, &uri, cursor_pos.into(), direction)
                .map(CompletionResponse::Array),
        )
    } else if let Some(sm_kind) = state_machine_completion_kind(&left_token, cursor_pos) {
        // Completion for state machine definitions: actions in `do { }`, guards
        // after `if`, signals after `on`, and states/choices after `enter`.
        Ok(
            completion_items_for_sm(state, &uri, cursor_pos.into(), sm_kind)
                .map(CompletionResponse::Array),
        )
    } else if let Some(expr) = placeholder.as_ref().and_then(|token| {
        token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::EXPR_IDENT)
    }) {
        // A name in an expression
        Ok(
            completion_items_for_qual_ident(state, expr.into(), cursor_pos, NameGroup::Value, &uri)
                .map(CompletionResponse::Array),
        )
    } else if starts_alias_type(&left_token) {
        // `type A =`: the parser reads `type A` as an abstract type and
        // then expects nothing at the `=`, so no error names a type here
        let element = root.covering_element(TextRange::new(cursor_pos, cursor_pos));
        Ok(Some(CompletionResponse::Array(type_name_items(
            state, element, cursor_pos, &uri,
        ))))
    } else if starts_optional_expression(&left_token) {
        // An element of an array or an index: the parser accepts the
        // brackets with nothing there, so no error names an expression
        let element = root.covering_element(TextRange::new(cursor_pos, cursor_pos));
        Ok(
            completion_items_for_qual_ident(state, element, cursor_pos, NameGroup::Value, &uri)
                .map(CompletionResponse::Array),
        )
    } else if left_token.kind() == SyntaxKind::EQUALS
        && left_token.parent().map(|p| p.kind()) == Some(SyntaxKind::SPEC_TOP_PORT)
    {
        // `port p =`: the port of an instance, of any direction. Nothing of
        // it is written, so no port instance identifier contains the cursor
        Ok(
            completion_items_for_port_instance(state, &[], false, None, cursor_pos, &uri)
                .map(CompletionResponse::Array),
        )
    } else if starts_implements_clause_name(&left_token) {
        // A port interface name of a topology's implements clause. An
        // implements clause is never inside a template parameter list.
        Ok(
            completion_items_in_name_group(
                state,
                cursor_pos,
                NameGroup::PortInterface,
                &uri,
                false,
            )
            .map(CompletionResponse::Array),
        )
    } else {
        // Check for parsing errors to extract the next expected token
        Ok(Some(CompletionResponse::Array(
            parse
                .errors()
                .iter()
                .filter_map(|e| {
                    if expected_error_range.intersect(e.range()).is_some()
                        && let Some(expected_kind) = e.expected()
                    {
                        match expected_kind {
                            keyword if keyword.is_keyword() => {
                                // The debug name of a keyword kind is its text in upper case plus `_KW`
                                let keyword_dbg = format!("{:?}", keyword);
                                assert!(keyword_dbg.ends_with("_KW"));
                                let keyword_s =
                                    keyword_dbg[..keyword_dbg.len() - 3].to_ascii_lowercase();

                                Some(vec![CompletionItem {
                                    label: keyword_s,
                                    kind: Some(CompletionItemKind::KEYWORD),
                                    ..Default::default()
                                }])
                            }
                            SyntaxKind::QUAL_IDENT => {
                                let element = parse
                                    .syntax_node()
                                    .covering_element(TextRange::new(cursor_pos, cursor_pos));

                                // The enclosing grammar rule decides which names
                                // may be written here. A cursor parked in the
                                // whitespace that follows the rule's opening
                                // keyword is covered only by that whitespace,
                                // which is a *sibling* of the rule rather than a
                                // descendant (nothing after the keyword parsed,
                                // so the rule ends at it). Fall back to the rule
                                // around the last real token to the left. The
                                // search stops at the module member list around
                                // the cursor: a rule outside it, such as the
                                // template expansion specifier whose members
                                // the list holds, does not decide the name.
                                let in_member =
                                    |n: &SyntaxNode| n.kind() != SyntaxKind::MODULE_MEMBER_LIST;
                                let mut ancestors = element
                                    .ancestors()
                                    .take_while(in_member)
                                    .chain(left_token.parent_ancestors().take_while(in_member));

                                if let Some(ng) = ancestors.find_map(|n| match n.kind() {
                                    SyntaxKind::DEF_COMPONENT_INSTANCE => {
                                        Some(NameGroup::Component)
                                    }
                                    SyntaxKind::IMPLEMENTS_CLAUSE => Some(NameGroup::PortInterface),
                                    SyntaxKind::SPEC_CONNECTION_GRAPH_PATTERN => {
                                        Some(NameGroup::PortInterfaceInstance)
                                    }
                                    SyntaxKind::PATTERN_TARGET_MEMBER_LIST => {
                                        Some(NameGroup::PortInterfaceInstance)
                                    }
                                    SyntaxKind::SPEC_INTERFACE_IMPORT => {
                                        Some(NameGroup::PortInterface)
                                    }
                                    SyntaxKind::SPEC_INSTANCE => {
                                        Some(NameGroup::PortInterfaceInstance)
                                    }
                                    SyntaxKind::SPEC_PORT_INSTANCE_GENERAL => Some(NameGroup::Port),
                                    SyntaxKind::SPEC_STATE_MACHINE_INSTANCE => {
                                        Some(NameGroup::StateMachine)
                                    }
                                    // An argument or parameter is nested inside
                                    // the specifier or definition it belongs to,
                                    // so it is found first and wins.
                                    SyntaxKind::TEMPLATE_ARG => {
                                        Some(NameGroup::PortInterfaceInstance)
                                    }
                                    SyntaxKind::TEMPLATE_PARAM => Some(NameGroup::PortInterface),
                                    SyntaxKind::SPEC_TEMPLATE_EXPAND => Some(NameGroup::Template),
                                    SyntaxKind::TYPE_NAME => Some(NameGroup::Type),
                                    _ => None,
                                }) {
                                    completion_items_in_name_group(
                                        state,
                                        cursor_pos,
                                        ng,
                                        &uri,
                                        crate::util::in_template_param_list(&element),
                                    )
                                } else {
                                    None
                                }
                            }
                            SyntaxKind::TYPE_NAME => {
                                let element = parse
                                    .syntax_node()
                                    .covering_element(TextRange::new(cursor_pos, cursor_pos));
                                Some(type_name_items(state, element, cursor_pos, &uri))
                            }
                            SyntaxKind::EXPR => {
                                let element = parse
                                    .syntax_node()
                                    .covering_element(TextRange::new(cursor_pos, cursor_pos));

                                completion_items_for_qual_ident(
                                    state,
                                    element,
                                    cursor_pos,
                                    NameGroup::Value,
                                    &uri,
                                )
                            }
                            _ => None,
                        }
                    } else {
                        None
                    }
                })
                .flatten()
                .collect(),
        )))
    }
}
