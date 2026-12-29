//! Completion items for symbols, template parameters and qualified names

use super::*;
use crate::global_state::GlobalState;
use fpp_analysis::semantics::{NameGroup, Scope, Symbol, SymbolInterface, Type};
use fpp_ast::{AstNode, Node, TemplateParam};
use fpp_core::BytePos;
use fpp_lsp_parser::{SyntaxElement, SyntaxKind, SyntaxNode, SyntaxToken, TextSize};
use lsp_types::{
    CompletionItem, CompletionItemKind, CompletionItemLabelDetails, Documentation, MarkupContent,
    MarkupKind, Uri,
};
use std::ops::Deref;

/// The name that an identifier token stands for: without the `$` that
/// escapes a keyword. The scopes and maps of the analysis hold names so.
pub(crate) fn plain_name(token: &SyntaxToken) -> String {
    let text = token.text();
    text.strip_prefix('$').unwrap_or(text).to_string()
}

/// Whether the name that these identifiers are the parts of starts with a
/// dot: `.A.b`
pub(crate) fn is_absolute(parts: &[SyntaxToken]) -> bool {
    (parts.first())
        .and_then(|first| first.prev_token())
        .is_some_and(|before| before.kind() == SyntaxKind::DOT)
}

/// The completion item of `symbol`: none for a symbol that the analysis
/// does not have, because it is inside a member that failed
/// (`Analysis::is_inside_what_is_left_out`), or has without the value or
/// the type that the item says ([`is_without_what_is_said`])
pub fn symbol_to_completion_item(state: &GlobalState, symbol: &Symbol) -> Option<CompletionItem> {
    (!state.analysis.is_inside_what_is_left_out(symbol) && !is_without_what_is_said(state, symbol))
        .then(|| completion_item_of(state, symbol))
}

/// Whether the analysis left `symbol` (or the definition that it is in)
/// out before it had the value (of a constant) or the type (of a type, of
/// a parameter of a port) that its hover and its completion item say:
/// there is neither then, rather than one that says less than that of
/// the valid definition. Not so in a file with a syntax error, a text
/// that is being written: its names are described and offered with what
/// is known of them.
pub fn is_without_what_is_said(state: &GlobalState, symbol: &Symbol) -> bool {
    let analysis = &state.analysis;
    let lacks = match symbol {
        Symbol::EnumConstant(_) | Symbol::Constant(_) | Symbol::TemplateConstantArg { .. } => {
            !analysis.value_map.contains_key(&symbol.node())
        }
        Symbol::StructType(_)
        | Symbol::AbsType(_)
        | Symbol::AliasType(_)
        | Symbol::ArrayType(_)
        | Symbol::EnumType(_)
        | Symbol::TemplateTypeArg { .. } => !analysis.type_map.contains_key(&symbol.node()),
        Symbol::Port(port) => (port.params.iter())
            .any(|param| !analysis.type_map.contains_key(&param.type_name.node_id)),
        _ => false,
    };
    if !lacks || !analysis.is_by_what_is_left_out(symbol) {
        return false;
    }
    // The analysis may be older than the texts (it is debounced): the
    // definition of the symbol may be of a text read again since
    let Some(span) = state.context.node_try_get_span(&symbol.node()) else {
        return true;
    };
    !(span.file.upgrade()).is_some_and(|file| state.diagnostics.has_a_syntax_error_in(&file.uri))
}

fn completion_item_of(state: &GlobalState, symbol: &Symbol) -> CompletionItem {
    let symbol_kind = symbol_kind_name(symbol);
    let description = {
        // The symbol may come from a stale analysis snapshot whose backing node
        // was garbage collected by an intervening `Task::Reprocess` (analysis is
        // debounced, so a completion request can race ahead of a fresh
        // snapshot). Degrade to no documentation rather than panicking on a
        // freed node handle.
        match state.context.node_try_get(&symbol.node()) {
            Some(node) if !node.pre_annotation.is_empty() => Some(node.pre_annotation.join(" ")),
            _ => None,
        }
    };

    let kind = match symbol {
        Symbol::AbsType(_) => CompletionItemKind::CLASS,
        Symbol::AliasType(_) => CompletionItemKind::CLASS,
        Symbol::ArrayType(_) => CompletionItemKind::CLASS,
        Symbol::Component(_) => CompletionItemKind::CLASS,
        Symbol::ComponentInstance(_) => CompletionItemKind::VARIABLE,
        Symbol::Constant(_) => CompletionItemKind::CONSTANT,
        Symbol::EnumType(_) => CompletionItemKind::ENUM,
        Symbol::EnumConstant(_) => CompletionItemKind::ENUM_MEMBER,
        Symbol::Interface(_) => CompletionItemKind::INTERFACE,
        Symbol::Module(_) => CompletionItemKind::MODULE,
        Symbol::Port(_) => CompletionItemKind::CLASS,
        Symbol::StateMachine(_) => CompletionItemKind::CLASS,
        Symbol::StructType(_) => CompletionItemKind::STRUCT,
        Symbol::System(_) => CompletionItemKind::CLASS,
        Symbol::Template(_) => CompletionItemKind::CLASS,
        Symbol::Topology(_) => CompletionItemKind::CLASS,
        Symbol::TemplateConstantArg { .. } => CompletionItemKind::CONSTANT,
        Symbol::TemplateTypeArg { .. } => CompletionItemKind::CLASS,
        Symbol::TemplateInterfaceArg { .. } => CompletionItemKind::VARIABLE,
    };

    let detail = match symbol {
        Symbol::StructType(_)
        | Symbol::AbsType(_)
        | Symbol::AliasType(_)
        | Symbol::ArrayType(_)
        | Symbol::EnumType(_) => state
            .analysis
            .type_map
            .get(&symbol.node())
            .map(Type::underlying_type)
            .map(|ty| format!(" = {ty}")),
        Symbol::Port(port) => {
            let arg_fmt: Vec<String> = port
                .params
                .iter()
                .map(|prm| formal_param_to_string(state, prm))
                .collect();

            Some(format!("({})", arg_fmt.join(", ")))
        }
        Symbol::EnumConstant(_) | Symbol::Constant(_) | Symbol::TemplateConstantArg { .. } => state
            .analysis
            .value_map
            .get(&symbol.node())
            .map(|value| format!(" = {}", super::hover::value_text(value))),
        Symbol::TemplateTypeArg { .. } => state
            .analysis
            .type_map
            .get(&symbol.node())
            .map(Type::underlying_type)
            .map(|ty| format!(" = {ty}")),

        // The hover of these symbols is their definition; there is no detail to add
        Symbol::ComponentInstance(_) => None,
        Symbol::Component(_) => None,
        Symbol::Interface(_) => None,
        Symbol::Module(_) => None,
        Symbol::StateMachine(_) => None,
        Symbol::System(_) => None,
        Symbol::Template(_) => None,
        Symbol::Topology(_) => None,
        Symbol::TemplateInterfaceArg { .. } => None,
    };

    CompletionItem {
        label: symbol.name().data.clone(),
        data: place_of_name(state, symbol.name()),
        kind: Some(kind),
        label_details: Some(CompletionItemLabelDetails {
            detail,
            description: None,
        }),
        detail: Some(symbol_kind.to_string()),
        documentation: description.map(|d| {
            Documentation::MarkupContent(MarkupContent {
                kind: MarkupKind::Markdown,
                value: d,
            })
        }),
        ..Default::default()
    }
}

/// Build a completion item for a template parameter *declaration*.
///
/// A declared parameter is not a [`Symbol`]: a parameter names something only
/// once an expansion binds an argument to it, and one template may be expanded
/// many times. So the item is described from the declaration alone — its kind,
/// and the type or port interface it declares.
pub(super) fn template_param_to_completion_item(
    state: &GlobalState,
    param: &TemplateParam,
) -> CompletionItem {
    let (kind, kind_name, detail) = match param {
        TemplateParam::Constant(p) => (
            CompletionItemKind::CONSTANT,
            CONSTANT_TEMPLATE_PARAM,
            state
                .analysis
                .type_map
                .get(&p.type_name.node_id)
                .map(|ty| format!(": {ty}")),
        ),
        TemplateParam::Type(_) => (CompletionItemKind::CLASS, TYPE_TEMPLATE_PARAM, None),
        TemplateParam::Interface(p) => (
            CompletionItemKind::VARIABLE,
            INSTANCE_TEMPLATE_PARAM,
            Some(format!(": {}", p.interface)),
        ),
    };

    let documentation = match state.context.node_try_get(&param.id()) {
        Some(node) if !node.pre_annotation.is_empty() => {
            Some(Documentation::MarkupContent(MarkupContent {
                kind: MarkupKind::Markdown,
                value: node.pre_annotation.join(" "),
            }))
        }
        _ => None,
    };

    CompletionItem {
        label: param.name().data.clone(),
        kind: Some(kind),
        label_details: Some(CompletionItemLabelDetails {
            detail,
            description: None,
        }),
        detail: Some(kind_name.to_string()),
        documentation,
        ..Default::default()
    }
}

/// Whether a lossless-parse element sits inside a template parameter list.
///
/// A template parameter is in scope in the body of the template that declares
/// it, and not in the parameter list itself: a parameter list is analyzed where
/// the template is defined, with no parameter in scope.
pub(crate) fn in_template_param_list(element: &SyntaxElement) -> bool {
    element
        .ancestors()
        .any(|n| n.kind() == SyntaxKind::TEMPLATE_PARAM_LIST)
}

/// Completion items for the template parameters visible at `offset` in name
/// group `ng`.
///
/// A template parameter is in scope lexically, in the body of the template that
/// declares it, and nowhere else: it has no entry in any of the enclosing scopes
/// because it binds a name only where the template is expanded.
pub(super) fn completion_items_for_template_params(
    state: &GlobalState,
    document: &Uri,
    offset: BytePos,
    ng: NameGroup,
) -> Vec<CompletionItem> {
    let Some(nodes) = nodes_at_offset(state, document, offset) else {
        return vec![];
    };

    nodes
        .iter()
        .filter_map(|node| match node {
            Node::DefModuleTemplate(def) => Some(*def),
            _ => None,
        })
        .flat_map(|def| def.params.iter())
        .filter(|param| template_param_in_name_group(param, ng))
        .map(|param| template_param_to_completion_item(state, param))
        .collect()
}

/// The scopes around `cursor_pos`, from the global scope to the innermost.
///
/// The body of a template is analyzed in its expansions only, so the names
/// that it defines have a scope there: the scopes inside a template are
/// those of its first expansion. A template that is not expanded has none,
/// and the scopes end where it starts.
pub(super) fn scopes_at<'a>(
    state: &'a GlobalState,
    uri: &Uri,
    cursor_pos: TextSize,
) -> Vec<&'a Scope> {
    let analysis = &state.analysis;
    let mut scopes: Vec<&Scope> = vec![&analysis.global_scope];
    let mut expansion: Option<&fpp_analysis::semantics::TemplateExpansion> = None;
    let enclosing = scope_at_offset(state, uri, cursor_pos.into()).unwrap_or_default();
    for node in enclosing.into_iter().rev() {
        let name = match node {
            Node::DefComponent(n) => &n.name.data,
            Node::DefEnum(n) => &n.name.data,
            Node::DefModule(n) => &n.name.data,
            Node::DefStateMachine(n) => &n.name.data,
            Node::DefModuleTemplate(template) => {
                expansion = (analysis.template_expansion_map.values())
                    .filter(|expansion| expansion.def_node.id() == template.id())
                    .min_by_key(|expansion| expansion.expansion.id());
                match expansion {
                    Some(expansion) => scopes.push(&expansion.scope),
                    None => break,
                }
                continue;
            }
            // An expansion that is written with its members (`expand T(...)
            // { ... }`): they see the arguments of the template and what
            // the expansion defines
            Node::SpecTemplateExpand(expand) => {
                expansion = analysis.template_expansion_map.get(&expand.node_id);
                match expansion {
                    Some(expansion) => scopes.extend([&expansion.param_scope, &expansion.scope]),
                    None => break,
                }
                continue;
            }
            _ => unreachable!(),
        };
        let inner = (scopes.last())
            .and_then(|scope| {
                [NameGroup::Value, NameGroup::Type, NameGroup::StateMachine]
                    .into_iter()
                    .find_map(|group| scope.get(group, name))
            })
            .and_then(|symbol| {
                expansion
                    .and_then(|expansion| expansion.local_scope_map.get(&symbol))
                    .or_else(|| analysis.symbol_scope_map.get(&symbol))
            });
        match inner {
            Some(scope) => scopes.push(scope),
            None => break,
        }
    }
    scopes
}

/// The items of the names of group `ng` in `scope`. A state machine without a
/// body is in the groups of the types and of the values and starts no name of
/// them: one with a body has the enumeration `State` of its states.
fn completion_items_of_scope(
    state: &GlobalState,
    scope: &Scope,
    ng: NameGroup,
) -> Vec<CompletionItem> {
    let starts_no_name = |symbol: &Symbol| {
        !matches!(ng, NameGroup::StateMachine)
            && matches!(symbol, Symbol::StateMachine(machine) if machine.members.is_none())
    };
    (scope.get_group(ng).iter())
        .filter(|(_, symbol)| !starts_no_name(symbol))
        .filter_map(|(_, symbol)| symbol_to_completion_item(state, symbol))
        .collect()
}

/// Where the name of a definition is written, as the `data` of its completion
/// item: `completion_at` takes it out before it answers
pub(crate) fn place_of_name(
    state: &GlobalState,
    name: &fpp_ast::Name,
) -> Option<serde_json::Value> {
    let span = state.context.node_try_get_span(&name.id())?;
    Some(serde_json::json!([span.file.upgrade()?.uri, span.start]))
}

/// The names visible at `cursor_pos` in name group `ng`, innermost scope first.
///
/// `in_template_param_list` reports whether the cursor is inside a template's
/// parameter list, which the callers know from the lossless parse (see
/// [`in_template_param_list`]) and the semantic AST cannot tell: a parameter
/// list that fails to parse leaves no node behind. It suppresses the template
/// parameters, which are in scope only in the template's body.
pub fn completion_items_in_name_group(
    state: &GlobalState,
    cursor_pos: TextSize,
    ng: NameGroup,
    uri: &Uri,
    in_template_param_list: bool,
) -> Option<Vec<CompletionItem>> {
    // If this is first token which means we need to list the first level of all valid
    // symbols. Query the analysis to extract the current scope of the cursor.

    let items: Vec<Vec<CompletionItem>> = scopes_at(state, uri, cursor_pos)
        .into_iter()
        .map(|scope| completion_items_of_scope(state, scope, ng))
        .collect();

    // The closest symbols should appear first
    // Flip the completion items and flatten everything.
    // A template parameter is nearer than any of those scopes: it is declared by
    // the template whose body encloses the cursor, and shadows everything
    // outside it.
    let mut out = if in_template_param_list {
        vec![]
    } else {
        completion_items_for_template_params(state, uri, cursor_pos.into(), ng)
    };
    out.extend(items.into_iter().rev().flatten());
    Some(out)
}

/// Complete member selection on a value expression such as `a.b.c.`.
///
/// The `postfix_expr` node covers the whole `EXPR_POSTFIX` up to (and
/// including) the trailing `.` at the cursor. The receiver — everything
/// before that dot — can resolve two different ways:
///
/// 1. A qualifier symbol (module / enum) reachable through the use-def map.
///    In that case we complete the symbols in its scope's [`NameGroup::Value`]
///    group (nested constants, enum constants, ...).
/// 2. A struct-typed value. In that case the expression has an entry in the
///    type map and we complete its struct member names.
pub fn completion_items_for_postfix_expr(
    state: &GlobalState,
    postfix_expr: &SyntaxNode,
    cursor_pos: TextSize,
    uri: &Uri,
) -> Option<Vec<CompletionItem>> {
    // Collect the identifier tokens making up the receiver expression
    // (everything before the trailing dot at the cursor).
    let tokens: Vec<SyntaxToken> = postfix_expr
        .descendants_with_tokens()
        .filter_map(|s| s.as_token().cloned())
        .filter(|t| t.kind() == SyntaxKind::IDENT && t.text_range().end() <= cursor_pos)
        .collect();

    // The receiver must end in an identifier for us to resolve it.
    let last_token_pos = tokens.last()?.text_range().start().into();

    // Case 1: the receiver resolves to a symbol that owns a scope
    // (e.g. `Svc.Fpy` -> a module, or an enum used as a qualifier).
    if let Some(items) = written_symbol(state, &tokens, NameGroup::Value, cursor_pos, uri)
        .or_else(|| symbol_at_position(state, uri, last_token_pos))
        .and_then(|symbol| state.analysis.symbol_scope_map.get(&symbol))
        .map(|scope| completion_items_of_scope(state, scope, NameGroup::Value))
    {
        return Some(items);
    }

    // Case 2: the receiver is a struct-typed value expression. Find the AST
    // expression node covering the receiver and complete its struct members.
    let nodes = nodes_at_offset(state, uri, last_token_pos)?;
    let receiver_ty = nodes
        .iter()
        .find_map(|node| state.analysis.type_map.get(&node.id()))?;

    let underlying = Type::underlying_type(receiver_ty);
    let members = match underlying.deref() {
        Type::Struct(struct_ty) => &struct_ty.anon_struct.members,
        Type::AnonStruct(anon_struct) => &anon_struct.members,
        _ => return None,
    };

    let mut items: Vec<CompletionItem> = members
        .iter()
        .map(|(name, member_ty)| CompletionItem {
            label: name.clone(),
            kind: Some(CompletionItemKind::FIELD),
            label_details: Some(CompletionItemLabelDetails {
                detail: Some(format!(": {}", member_ty)),
                description: None,
            }),
            ..Default::default()
        })
        .collect();
    items.sort_by(|a, b| a.label.cmp(&b.label));
    Some(items)
}

/// Resolve a dotted name (given as its segment strings) to a symbol by walking
/// the lexical scope chain at `cursor_pos`, in the given name group.
///
/// Unlike [`symbol_at_position`], this does not depend on `use_def_map`, so it
/// works even when the surrounding construct fails to parse in the semantic
/// parser (e.g. an incomplete `instance.` connection endpoint). It mirrors the
/// scope-chain construction in [`completion_items_in_name_group`].
pub(super) fn resolve_symbol_in_scope_chain(
    state: &GlobalState,
    segments: &[String],
    absolute: bool,
    ng: NameGroup,
    cursor_pos: TextSize,
    uri: &Uri,
) -> Option<Symbol> {
    let (first, rest) = segments.split_first()?;

    // A name that starts with a dot (`.A.b`) starts in the global scope
    let scopes = if absolute {
        vec![&state.analysis.global_scope]
    } else {
        scopes_at(state, uri, cursor_pos)
    };

    // Resolve the first segment by searching innermost scope outward.
    let mut symbol = scopes.iter().rev().find_map(|scope| scope.get(ng, first))?;

    // Descend into each subsequent qualifier segment.
    for seg in rest {
        let scope = state.analysis.symbol_scope_map.get(&symbol)?;
        symbol = scope.get(ng, seg)?;
    }

    Some(symbol)
}

/// The symbol that the written parts of a qualified name stand for, by the
/// scopes around the cursor. The analysis has no use for a name that was
/// written after it ran, or that is in a construct it could not read.
fn written_symbol(
    state: &GlobalState,
    parts: &[SyntaxToken],
    ng: NameGroup,
    cursor_pos: TextSize,
    uri: &Uri,
) -> Option<Symbol> {
    let names: Vec<String> = parts.iter().map(plain_name).collect();
    resolve_symbol_in_scope_chain(state, &names, is_absolute(parts), ng, cursor_pos, uri)
}

pub fn completion_items_for_qual_ident(
    state: &GlobalState,
    qual_ident: SyntaxElement,
    cursor_pos: TextSize,
    ng: NameGroup,
    uri: &Uri,
) -> Option<Vec<CompletionItem>> {
    let tokens: Vec<SyntaxToken> = qual_ident
        .as_node()
        .map(|node| {
            node.descendants_with_tokens()
                .filter_map(|s| s.as_token().cloned())
                .filter(|t| t.kind() == SyntaxKind::IDENT && t.text_range().end() <= cursor_pos)
                .collect()
        })
        .unwrap_or(vec![]);

    // The final token before the cursor names the scope to complete in
    let Some(last_token) = tokens.last() else {
        // `.a` names `a` of the global scope
        let absolute = qual_ident
            .as_node()
            .and_then(|node| node.first_token())
            .is_some_and(|token| {
                token.kind() == SyntaxKind::DOT && token.text_range().end() <= cursor_pos
            });
        if absolute {
            let global = &state.analysis.global_scope;
            return Some(completion_items_of_scope(state, global, ng));
        }
        let in_param_list = in_template_param_list(&qual_ident);
        return completion_items_in_name_group(state, cursor_pos, ng, uri, in_param_list);
    };
    let last_token_pos = last_token.text_range().start().into();

    // Look up the symbol before the cursor
    // by what is written, which holds while the analysis is of an older
    // text; then by the analysis
    written_symbol(state, &tokens, ng, cursor_pos, uri)
        .or_else(|| symbol_at_position(state, uri, last_token_pos))
        .and_then(|symbol| state.analysis.symbol_scope_map.get(&symbol))
        .map(|scope| completion_items_of_scope(state, scope, ng))
}
