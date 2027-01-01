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
        // Not a name of the model: written as it is
        insert_text: Some(name.to_string()),
        ..Default::default()
    });
    let of_the_model =
        completion_items_for_qual_ident(state, element, cursor_pos, NameGroup::Type, uri)
            .unwrap_or_default();
    built_in.chain(of_the_model).collect()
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
    state: &GlobalState,
    uri: &lsp_types::Uri,
    text: String,
    written: &fpp_lsp_parser::Parse,
    entry_kind: fpp_lsp_parser::TopEntryPoint,
    cursor_pos: fpp_lsp_parser::TextSize,
) -> Option<(
    std::sync::Arc<fpp_lsp_parser::Parse>,
    fpp_lsp_parser::TextSize,
)> {
    let root = written.syntax_node();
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
    // The enclosures that are open at the place, innermost last
    let mut open = Vec::new();
    // And how many of them the rest of the text leaves open: an enclosure
    // that is closed after the place is read as it is written, so a text
    // whose enclosures are all closed is read once
    let mut after = 0usize;
    let mut closed_later = 0usize;
    // The tokens are those of the tree: read from the text, which costs
    // less than a walk of the tree for each request
    let lexed = fpp_lsp_parser::LexedStr::new(&text);
    for token in 0..lexed.len() {
        let before = lexed.text_start(token + 1) <= usize::from(replaced.start());
        match lexed.kind(token) {
            SyntaxKind::LEFT_CURLY if before => open.push('}'),
            SyntaxKind::LEFT_PAREN if before => open.push(')'),
            SyntaxKind::LEFT_SQUARE if before => open.push(']'),
            SyntaxKind::LEFT_ANGLE if before => open.push('>'),
            SyntaxKind::RIGHT_CURLY
            | SyntaxKind::RIGHT_PAREN
            | SyntaxKind::RIGHT_SQUARE
            | SyntaxKind::RIGHT_ANGLE
                if before =>
            {
                open.pop();
            }
            SyntaxKind::LEFT_CURLY
            | SyntaxKind::LEFT_PAREN
            | SyntaxKind::LEFT_SQUARE
            | SyntaxKind::LEFT_ANGLE => after += 1,
            SyntaxKind::RIGHT_CURLY
            | SyntaxKind::RIGHT_PAREN
            | SyntaxKind::RIGHT_SQUARE
            | SyntaxKind::RIGHT_ANGLE => match after {
                0 => closed_later += 1,
                _ => after -= 1,
            },
            _ => {}
        }
    }
    let unclosed = open.len().saturating_sub(closed_later);
    let placed = |closed: usize| {
        let closers: String = open.iter().rev().take(closed).collect();
        let mut text = text.clone();
        text.replace_range(
            usize::from(replaced.start())..usize::from(replaced.end()),
            &format!("{PLACEHOLDER} {closers}"),
        );
        text
    };
    // An enclosure that is not closed yet (`struct S { z: `, `port P(a: `)
    // leaves the tokens in it without a rule around them: the place is
    // read with the innermost enclosures closed after the name, as few of
    // them as give the name a rule
    let in_a_rule = |parse: &fpp_lsp_parser::Parse| {
        let root = parse.syntax_node();
        match root.token_at_offset(replaced.start()) {
            TokenAtOffset::Single(token) | TokenAtOffset::Between(_, token) => {
                token.text() == PLACEHOLDER
                    && token.parent().is_some_and(|rule| {
                        // (right in one of these it is of a member that is
                        // skipped)
                        !matches!(
                            rule.kind(),
                            SyntaxKind::ROOT
                                | SyntaxKind::MODULE_MEMBER_LIST
                                | SyntaxKind::COMPONENT_MEMBER_LIST
                                | SyntaxKind::INTERFACE_MEMBER_LIST
                                | SyntaxKind::TOPOLOGY_MEMBER_LIST
                                | SyntaxKind::STATE_MACHINE_MEMBER_LIST
                                | SyntaxKind::STATE_MEMBER_LIST
                                | SyntaxKind::STRUCT_MEMBER_LIST
                                | SyntaxKind::ENUM_MEMBER_LIST
                                | SyntaxKind::TLM_PACKET_MEMBER_LIST
                                | SyntaxKind::TLM_PACKET_SET_MEMBER_LIST
                        )
                    })
            }
            TokenAtOffset::None => false,
        }
    };
    // Each text is read once: the one that is kept is the one that is used
    let mut first = None;
    for closed in 0..=unclosed.min(ENCLOSURES_CLOSED) {
        let parse = state.parses.of_place(uri, &placed(closed), entry_kind);
        if in_a_rule(&parse) {
            return Some((parse, replaced.start()));
        }
        first.get_or_insert(parse);
    }
    Some((first?, replaced.start()))
}

/// The most enclosures that are closed after the name at the cursor
const ENCLOSURES_CLOSED: usize = 3;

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
        SyntaxKind::TYPE_NAME | SyntaxKind::TYPE_NAME_RANGE => Some(NameGroup::Type),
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

/// The place of the cursor that decides where the candidates come from:
/// one for each case of [`candidates_at`] (`docs/lsp-navigation.md`)
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub(crate) enum Arm {
    Nowhere,
    TransitionTarget,
    TypeName,
    QualifiedName,
    MemberOfExpression,
    Channel,
    PortInstance,
    MatchPort,
    StateMachineMember,
    NameInExpression,
    Keyword,
    ExpectedName,
    ExpectedType,
    ExpectedExpression,
}

impl Arm {
    /// Every case in which candidates are answered
    #[cfg(test)]
    pub(crate) const ALL: [Arm; 13] = [
        Arm::TransitionTarget,
        Arm::TypeName,
        Arm::QualifiedName,
        Arm::MemberOfExpression,
        Arm::Channel,
        Arm::PortInstance,
        Arm::MatchPort,
        Arm::StateMachineMember,
        Arm::NameInExpression,
        Arm::Keyword,
        Arm::ExpectedName,
        Arm::ExpectedType,
        Arm::ExpectedExpression,
    ];
}

fn tagged(
    arm: Arm,
    items: Option<CompletionResponse>,
) -> Result<(Arm, Option<CompletionResponse>)> {
    Ok((arm, items))
}

/// The candidates at a position (`candidates_at`), as they are answered:
///
/// - a name is offered once. Where a place has the same name from several
///   scopes (a parameter of a template and a constant around the template),
///   the first is the innermost, which is the one that the name stands for
///   there;
/// - only what starts with the word before the cursor, in any case, is
///   offered: a client need not filter (Neovim 0.11 does not filter an item
///   with an edit, and accepted the first of all the names);
/// - a name that is spelled like a keyword is inserted with the `$` that
///   makes it a name (`$time`), so what is inserted names the candidate;
/// - a definition is not offered inside itself where it may not be used
///   there ([`definitions_around`]).
pub fn handle_completion(
    state: &GlobalState,
    request: CompletionParams,
) -> Result<Option<CompletionResponse>> {
    Ok(completion_at(state, request)?.1)
}

/// The answer of [`handle_completion`], and the case that made it
pub(crate) fn completion_at(
    state: &GlobalState,
    request: CompletionParams,
) -> Result<(Arm, Option<CompletionResponse>)> {
    let position = request.text_document_position.position;
    let word = word_before(state, &request.text_document_position);
    let uri = request.text_document_position.text_document.uri.clone();
    let mut around = vec![];
    let (arm, answer) = candidates_at(state, request, &mut around)?;
    let Some(CompletionResponse::Array(mut items)) = answer else {
        return Ok((arm, None));
    };
    let Word { typed, escaped } = word.unwrap_or_default();
    let length = typed.len() as u32 + u32::from(escaped);
    items.retain(|item| {
        (item.label.as_bytes().get(..typed.len()))
            .is_some_and(|start| start.eq_ignore_ascii_case(typed.as_bytes()))
    });
    if escaped {
        // `$` makes what follows a name: no keyword and no type of the
        // language (which give their own text) is written after it
        items.retain(|item| {
            item.kind != Some(CompletionItemKind::KEYWORD) && item.insert_text.is_none()
        });
    }
    let mut offered = std::collections::HashSet::new();
    items.retain(|item| {
        offered.insert((
            item.kind == Some(CompletionItemKind::KEYWORD),
            item.label.clone(),
        ))
    });
    // After the names that they hide are gone: the name of a definition
    // names the definition inside it, not another one outside
    let around: Vec<_> = (around.iter())
        .map(|start| serde_json::json!([uri.as_str(), u32::from(*start)]))
        .collect();
    items.retain_mut(|item| {
        item.data
            .take()
            .is_none_or(|place| !around.contains(&place))
    });
    for item in &mut items {
        if item.kind != Some(CompletionItemKind::KEYWORD) && item.insert_text.is_none() {
            // The one escaping of a name that is written into the text
            let written = fpp_lexer::escaped_identifier(&item.label);
            if written != item.label {
                item.insert_text = Some(written);
            }
        }
        // What is replaced is said, and not left to what the client takes
        // for a word: one that does not count `$` to a word (Neovim, by
        // `iskeyword`) put `$module` after the `$` that was typed
        // (seventeenth review, finding 3). The client compares what is
        // written in the range with the filter text.
        let start = lsp_types::Position::new(position.line, position.character - length);
        item.text_edit = Some(lsp_types::CompletionTextEdit::Edit(lsp_types::TextEdit {
            range: lsp_types::Range::new(start, position),
            new_text: item.insert_text.clone().unwrap_or(item.label.clone()),
        }));
        // Not without `$`: the label is what a client then filters by, and
        // Neovim 0.13 inserts a filter text that starts with what is typed
        // when the new text (`$constant` for `c`) does not
        if escaped {
            item.filter_text = Some(format!("${}", item.label));
        }
    }
    Ok((arm, Some(CompletionResponse::Array(items))))
}

/// The word that ends at the cursor, as the language has it. All of it is
/// ASCII, so its length is the same in every position encoding.
#[derive(Default)]
struct Word {
    /// The letters, digits and `_` before the cursor
    typed: String,
    /// Whether the `$` that makes them a name is before them
    escaped: bool,
}

/// The [`Word`] before the cursor
fn word_before(state: &GlobalState, place: &lsp_types::TextDocumentPositionParams) -> Option<Word> {
    let text: String = state.vfs.read_sync(place.text_document.uri.as_str()).ok()?;
    let cursor = position_to_offset(state, &place.text_document.uri, &place.position)? as usize;
    let before = text.as_bytes().get(..cursor)?;
    let letters = (before.iter().rev())
        .take_while(|byte| byte.is_ascii_alphanumeric() || **byte == b'_')
        .count();
    let escaped = before.len() > letters && before[before.len() - letters - 1] == b'$';
    let typed = String::from_utf8_lossy(&before[before.len() - letters..]).into_owned();
    Some(Word { typed, escaped })
}

/// Where the names start of the definitions around the place that may not be
/// used in it: the use would be a cycle, which the reference refuses. The
/// others may: a module, a component or a state machine qualifies the names
/// in it, a state is entered from itself, and an enumeration qualifies its
/// constants (its representation type apart).
pub(crate) fn definitions_around(place: &SyntaxToken) -> Vec<fpp_lsp_parser::TextSize> {
    let in_type_name = |definition: &SyntaxNode| {
        (place.parent_ancestors())
            .take_while(|rule| rule != definition)
            .any(|rule| rule.kind() == SyntaxKind::TYPE_NAME)
    };
    (place.parent_ancestors())
        .filter(|rule| match rule.kind() {
            SyntaxKind::DEF_ALIAS_TYPE
            | SyntaxKind::DEF_ARRAY
            | SyntaxKind::DEF_CHOICE
            | SyntaxKind::DEF_CONSTANT
            | SyntaxKind::DEF_ENUM_CONSTANT
            | SyntaxKind::DEF_INTERFACE
            | SyntaxKind::DEF_MODULE_TEMPLATE
            | SyntaxKind::DEF_STRUCT
            | SyntaxKind::DEF_TOPOLOGY
            | SyntaxKind::DEF_VECTOR => true,
            SyntaxKind::DEF_ENUM => in_type_name(rule),
            _ => false,
        })
        .filter_map(|rule| {
            let name = (rule.children()).find(|child| child.kind() == SyntaxKind::NAME)?;
            Some(name.text_range().start())
        })
        .collect()
}

/// The candidates at a position, by the place of the cursor in the syntax,
/// and the names of the definitions `around` it ([`definitions_around`])
fn candidates_at(
    state: &GlobalState,
    request: CompletionParams,
    around: &mut Vec<fpp_lsp_parser::TextSize>,
) -> Result<(Arm, Option<CompletionResponse>)> {
    let uri = request.text_document_position.text_document.uri;

    let text: String = state.vfs.read_sync(uri.as_str())?;

    let Some(cursor_pos) =
        position_to_offset(state, &uri, &request.text_document_position.position)
    else {
        return Ok((Arm::Nowhere, None));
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

    let written = state.parses.of(&uri, &text, entry_kind);
    let Some((parse, cursor_pos)) = place_text(state, &uri, text, &written, entry_kind, cursor_pos)
    else {
        return Ok((Arm::Nowhere, None));
    };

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
        return Ok((Arm::Nowhere, None));
    }

    let expected_error_range = match &cursor_token {
        TokenAtOffset::None => return Ok((Arm::Nowhere, None)),
        TokenAtOffset::Single(tok) => non_white_space_left(&root, tok.clone())
            .text_range()
            .cover(non_white_space_right(tok.clone()).text_range()),
        TokenAtOffset::Between(l, r) => non_white_space_left(&root, l.clone())
            .text_range()
            .cover(non_white_space_right(r.clone()).text_range()),
    };

    let left_token = match &cursor_token {
        TokenAtOffset::None => return Ok((Arm::Nowhere, None)),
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
    around.extend(placeholder.iter().flat_map(definitions_around));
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
            .map(|t| crate::util::plain_name(&t))
            .collect();

        return tagged(
            Arm::TransitionTarget,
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
        if first && matches!(ng, NameGroup::Type) {
            let items = type_name_items(state, qual_ident.into(), cursor_pos, &uri);
            tagged(Arm::TypeName, Some(CompletionResponse::Array(items)))
        } else {
            tagged(
                Arm::QualifiedName,
                completion_items_for_qual_ident(state, qual_ident.into(), cursor_pos, ng, &uri)
                    .map(CompletionResponse::Array),
            )
        }
    } else if left_token.kind() == SyntaxKind::DOT
        && let Some(postfix_expr) = left_token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::EXPR_POSTFIX)
    {
        // Member selection on value expressions (e.g. `a.b.c.`)
        tagged(
            Arm::MemberOfExpression,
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
        tagged(
            Arm::Channel,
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

        tagged(
            Arm::PortInstance,
            completion_items_for_port_instance(
                state,
                &receiver_tokens,
                after_dot,
                cursor_pos,
                &uri,
            )
            .map(CompletionResponse::Array),
        )
    } else if left_token
        .parent_ancestors()
        .any(|s| s.kind() == SyntaxKind::MATCH_KW)
    {
        // A port of `match a with b`: either name is any port instance
        // of the component
        tagged(
            Arm::MatchPort,
            completion_items_for_port_match(state, &uri, cursor_pos.into())
                .map(CompletionResponse::Array),
        )
    } else if let Some(sm_kind) = state_machine_completion_kind(&left_token, cursor_pos) {
        // Completion for state machine definitions: actions in `do { }`, guards
        // after `if`, signals after `on`, and states/choices after `enter`.
        tagged(
            Arm::StateMachineMember,
            completion_items_for_sm(state, &uri, cursor_pos.into(), sm_kind)
                .map(CompletionResponse::Array),
        )
    } else if let Some(expr) = placeholder.as_ref().and_then(|token| {
        token
            .parent_ancestors()
            .find(|s| s.kind() == SyntaxKind::EXPR_IDENT)
    }) {
        // A name in an expression
        tagged(
            Arm::NameInExpression,
            completion_items_for_qual_ident(state, expr.into(), cursor_pos, NameGroup::Value, &uri)
                .map(CompletionResponse::Array),
        )
    } else {
        // What the parser expects at the place: the keywords, and the
        // names of the kind that it expects
        let element = root.covering_element(TextRange::new(cursor_pos, cursor_pos));
        let mut arm = Arm::Keyword;
        let mut items = vec![];
        for error in parse.errors() {
            if expected_error_range.intersect(error.range()).is_none() {
                continue;
            }
            match error.expected() {
                Some(keyword) if keyword.is_keyword() => {
                    // The debug name of a keyword kind is its text in upper case plus `_KW`
                    let keyword_dbg = format!("{:?}", keyword);
                    assert!(keyword_dbg.ends_with("_KW"));
                    items.push(CompletionItem {
                        label: keyword_dbg[..keyword_dbg.len() - 3].to_ascii_lowercase(),
                        kind: Some(CompletionItemKind::KEYWORD),
                        ..Default::default()
                    });
                }
                Some(SyntaxKind::QUAL_IDENT) => {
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
                    // An argument or parameter is nested inside the
                    // specifier or definition it belongs to, so it is
                    // found first and wins.
                    let in_member = |n: &SyntaxNode| n.kind() != SyntaxKind::MODULE_MEMBER_LIST;
                    let group = (element.ancestors().take_while(in_member))
                        .chain(left_token.parent_ancestors().take_while(in_member))
                        .find_map(|n| name_group_of(n.kind()));
                    if let Some(group) = group {
                        arm = Arm::ExpectedName;
                        items.extend(
                            completion_items_in_name_group(
                                state,
                                cursor_pos,
                                group,
                                &uri,
                                crate::util::in_template_param_list(&element),
                            )
                            .unwrap_or_default(),
                        );
                    }
                }
                Some(SyntaxKind::TYPE_NAME) => {
                    arm = Arm::ExpectedType;
                    items.extend(type_name_items(state, element.clone(), cursor_pos, &uri));
                }
                Some(SyntaxKind::EXPR) => {
                    arm = Arm::ExpectedExpression;
                    items.extend(
                        completion_items_for_qual_ident(
                            state,
                            element.clone(),
                            cursor_pos,
                            NameGroup::Value,
                            &uri,
                        )
                        .unwrap_or_default(),
                    );
                }
                _ => {}
            }
        }
        tagged(arm, Some(CompletionResponse::Array(items)))
    }
}
