//! Completion.

use crate::global_state::GlobalState;
use crate::util::{
    completion_items_for_port_instance, completion_items_for_port_match,
    completion_items_for_postfix_expr, completion_items_for_qual_ident, completion_items_for_sm,
    completion_items_for_sm_state, completion_items_in_name_group, position_to_offset,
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

    if left_token.kind() == SyntaxKind::DOT
        && let Some(qual_ident) = left_token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::QUAL_IDENT)
    {
        // Complete member selection on qualified identifiers

        let parent_rule = match qual_ident.parent() {
            None => return Ok(None),
            Some(r) => r,
        };

        let ng = match parent_rule.kind() {
            SyntaxKind::DEF_COMPONENT_INSTANCE => NameGroup::Component,
            SyntaxKind::IMPLEMENTS_CLAUSE => NameGroup::PortInterface,
            SyntaxKind::SPEC_CONNECTION_GRAPH_PATTERN => NameGroup::PortInterfaceInstance,
            SyntaxKind::PATTERN_TARGET_MEMBER_LIST => NameGroup::PortInterfaceInstance,
            SyntaxKind::SPEC_INTERFACE_IMPORT => NameGroup::PortInterface,
            SyntaxKind::SPEC_INSTANCE => NameGroup::PortInterfaceInstance,
            SyntaxKind::SPEC_LOC => return Ok(None),
            SyntaxKind::SPEC_PORT_INSTANCE_GENERAL => NameGroup::Port,
            SyntaxKind::SPEC_STATE_MACHINE_INSTANCE => NameGroup::StateMachine,
            SyntaxKind::SPEC_TEMPLATE_EXPAND => NameGroup::Template,
            // The only template argument written as a bare qualified identifier
            // is an interface instance; a constant argument is an expression and
            // a type argument is a type name, both of which nest deeper.
            SyntaxKind::TEMPLATE_ARG => NameGroup::PortInterfaceInstance,
            // Likewise, the only qualified identifier in a template parameter is
            // the port interface an instance parameter declares.
            SyntaxKind::TEMPLATE_PARAM => NameGroup::PortInterface,
            SyntaxKind::TYPE_NAME => NameGroup::Type,
            _ => return Ok(None),
        };

        Ok(
            completion_items_for_qual_ident(state, qual_ident.into(), cursor_pos, ng, &uri)
                .map(CompletionResponse::Array),
        )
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
    } else if let Some(pii) = left_token
        .parent_ancestors()
        .find(|s| s.kind() == SyntaxKind::PORT_INSTANCE_IDENTIFIER)
    {
        // Completion inside a port-instance identifier (`instance.PortName`),
        // used by topology connection endpoints and topology port aliases.
        //
        // The identifier is a flat `IDENT (DOT IDENT)*` sequence. If the cursor
        // follows a dot we are completing a port name (or a nested instance);
        // otherwise we are on the first bare segment and complete instance names.
        let last_dot_start = pii
            .descendants_with_tokens()
            .filter_map(|s| s.as_token().cloned())
            .filter(|t| t.kind() == SyntaxKind::DOT && t.text_range().end() <= cursor_pos)
            .map(|t| t.text_range().start())
            .max();

        let after_dot = last_dot_start.is_some();

        // The receiver is every identifier before the final relevant dot.
        let receiver_tokens: Vec<SyntaxToken> = match last_dot_start {
            Some(dot_start) => pii
                .descendants_with_tokens()
                .filter_map(|s| s.as_token().cloned())
                .filter(|t| t.kind() == SyntaxKind::IDENT && t.text_range().end() <= dot_start)
                .collect(),
            None => vec![],
        };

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

                                let symbol_completions = completion_items_for_qual_ident(
                                    state,
                                    element,
                                    cursor_pos,
                                    NameGroup::Type,
                                    &uri,
                                )
                                .unwrap_or_default();

                                let keyword_completions: Vec<CompletionItem> = vec![
                                    "U8", "I8", "U16", "I16", "U32", "I32", "U64", "I64", "string",
                                    "bool",
                                ]
                                .into_iter()
                                .map(|kw| CompletionItem {
                                    label: kw.to_string(),
                                    kind: Some(CompletionItemKind::CLASS),
                                    ..Default::default()
                                })
                                .collect();

                                Some(
                                    keyword_completions
                                        .into_iter()
                                        .chain(symbol_completions)
                                        .collect(),
                                )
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
