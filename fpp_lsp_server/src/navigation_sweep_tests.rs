//! Go to definition, references and hover on every token of real models,
//! against the use-def maps of the analysis (findings 1 and 2 of the tenth
//! external review).
//!
//! The expected answers are built the other way round from the handlers: not
//! from a position to a node, but from every entry of the maps of the
//! analysis (`use_def_map`, `symbol_map`, the `use_def_map` of each state
//! machine) to the identifier token at which that entry is written. Then, on
//! the first and the last character of every identifier token:
//!
//! - a token that the maps give a symbol: the definition is the range of the
//!   name of that symbol and its text is the identifier; the references are
//!   exactly the tokens that the maps hold as uses of it; there is a hover;
//! - a token without a symbol (the name of a port instance, a command...,
//!   a port in a connection): a definition, if any, is a range whose text
//!   is the identifier; the references are exactly the identifiers that go
//!   to definition resolves to that definition from elsewhere (so the two
//!   requests are symmetric), and there are none where nothing is defined;
//!   a hover exactly where there is a definition;
//! - an identifier that names a definition written elsewhere (a use):
//!   completion offers that identifier at its start and after each of its
//!   characters but the last;
//! - every other token (keyword, punctuation, literal): nothing at all.
//!
//! The models: every `.fpp` file of the tools of the reference, each alone,
//! and the model of the Ref deployment of F Prime as one workspace
//! (`FPP_NAVIGATION_FPRIME` names the checkout; CI sets it).
#![cfg(test)]

use crate::global_state::{GlobalState, Task};
use crate::handlers::completion::{Arm, completion_at};
use crate::handlers::{handle_completion, handle_goto_definition, handle_hover, handle_references};
use crate::lsp::utils::{client_lines, offset, range};
use fpp_analysis::semantics::SymbolInterface;
use fpp_ast::{AstNode, MoveWalkable, Node, Visitor};
use fpp_lsp_parser::{LexedStr, SyntaxKind};
use lsp_types::*;
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::ops::ControlFlow;
use std::path::{Path, PathBuf};
use std::str::FromStr;

/// The nodes of a text: of the text as written, or of the copies of the
/// bodies of templates that the analysis holds for their expansions (a copy
/// is written where the body is)
#[derive(Default)]
struct Written {
    path: Vec<fpp_core::Node>,
    nodes: std::collections::HashSet<fpp_core::Node>,
    /// A definition to its name
    names: HashMap<fpp_core::Node, fpp_core::Node>,
    /// The members of the state machines, each with its state machine
    members: Vec<(fpp_core::Node, fpp_core::Node)>,
    machines: Vec<fpp_core::Node>,
    /// The parameters of the templates
    parameters: Vec<fpp_core::Node>,
}

struct WrittenNodes;

impl<'ast> Visitor<'ast> for WrittenNodes {
    type Break = ();
    type State = Written;

    fn super_visit(&self, written: &mut Written, node: Node<'ast>) -> ControlFlow<()> {
        written.nodes.insert(node.id());
        match node {
            Node::Name(name) => {
                if let Some(parent) = written.path.last() {
                    written.names.insert(*parent, name.id());
                }
            }
            Node::DefAction(_)
            | Node::DefGuard(_)
            | Node::DefSignal(_)
            | Node::DefState(_)
            | Node::DefChoice(_) => {
                if let Some(machine) = written.machines.last() {
                    written.members.push((node.id(), *machine));
                }
            }
            Node::TemplateParamConstant(_)
            | Node::TemplateParamType(_)
            | Node::TemplateParamInterface(_) => written.parameters.push(node.id()),
            _ => {}
        }
        let is_machine = matches!(node, Node::DefStateMachine(_));
        if is_machine {
            written.machines.push(node.id());
        }
        written.path.push(node.id());
        node.walk(written, self)?;
        written.path.pop();
        if is_machine {
            written.machines.pop();
        }
        ControlFlow::Continue(())
    }
}

/// A file of the workspace
struct File {
    text: String,
    lines: fpp_core::LineIndex,
    /// (start, end, is an identifier) of each token that is no blank or
    /// comment, in order
    tokens: Vec<(usize, usize, bool)>,
}

/// An identifier without the `$` that escapes a keyword
fn plain(identifier: &str) -> &str {
    identifier.strip_prefix('$').unwrap_or(identifier)
}

/// What was checked, to show that the sweep is not empty
#[derive(Default, Debug)]
struct Counts {
    files: usize,
    identifiers: usize,
    /// Identifier tokens that are the name of a symbol or a use of one
    symbols: usize,
    /// ... of them, by the kind of the symbol
    kinds: BTreeMap<&'static str, usize>,
    /// ... of them, of a member of a state machine
    members: usize,
    /// ... of them, of a symbol that is written nowhere
    unwritten_symbols: usize,
    /// ... of them, a qualifier: the next token is a dot
    qualifiers: usize,
    /// ... of them, in the body of a template: the copies of the identifier
    /// in the expansions name the symbol
    in_templates: usize,
    /// ... of them, naming one definition in one expansion and another
    /// definition in another
    several: usize,
    /// ... of them, the name of a parameter of a template
    parameters: usize,
    /// Identifier tokens without a symbol that have a definition
    other_definitions: usize,
    /// Identifier tokens that name nothing
    unnamed: usize,
    other_tokens: usize,
    /// Entries of the use-def maps that are written at no identifier
    unwritten_uses: usize,
    /// Hovers whose range was compared with the identifier
    hovers: usize,
    /// Uses listed by references that were asked for their definition
    symmetric: usize,
    /// Identifier tokens without a symbol whose references were compared
    /// with the identifiers that go to definition resolves to the same
    /// definition (port instances, channels, commands...)
    other_references: usize,
    /// ... the uses in those lists
    other_uses: usize,
    /// Uses (identifiers that name a definition written elsewhere) at which
    /// completion was asked, by what is used and where
    completed: BTreeMap<String, usize>,
    /// Candidates of completion that were written in place of the use and
    /// asked for their definition
    inserted: usize,
    /// Completion requests: one at the start of each such use and one after
    /// each of its characters but the last
    completions: usize,
    /// ... by the case of `handlers/completion.rs` that answered
    arms: BTreeMap<String, usize>,
    /// Uses that were taken out of the open document, as when the name is
    /// not written yet and the analysis is of the text before, and asked
    /// for completion in the place left empty: by the case that answered
    erased: BTreeMap<String, usize>,
    /// All of them (not before a dot) again, with the analysis of the text
    /// without the name: by the case that answered
    reanalyzed: BTreeMap<String, usize>,
    /// The names of definitions that were taken out, each with an analysis
    names_removed: usize,
    /// The answers of every request, asked after the analysis of the text
    /// without a name, that were looked at for the name read there
    answers_without_the_name: usize,
    /// ... those that do not offer the name: the definition around the
    /// place, or the next, is not read without it
    reanalyzed_without_the_name: usize,
    /// Places where the name is not offered and that is accepted
    /// (`docs/lsp-navigation.md`, "What is left"): the text has other
    /// syntax errors, as many as names are tried at
    after_other_errors: usize,
    /// ... the line of the place has a lexer error
    after_a_lexer_error: usize,
    /// The places where completion was asked in a line with a lexer
    /// error, whatever was offered
    asked_in_a_line_with_a_lexer_error: usize,
    /// The definitions whose name is next to a character of a lexer error
    beside_a_lexer_error: usize,
    /// ... the text as it is written has a syntax error before the place,
    /// in the definition of the file that the place is in
    after_a_syntax_error: usize,
    /// The uses of a definition inside itself in a model that is refused
    /// for them: completion does not offer the name there
    inside_itself: usize,
    /// The uses at which the model is refused (`struct S { x: SM }` of a
    /// state machine `SM`, "not a type symbol"): the name is of a
    /// definition and completion offers what may be written there
    refused_there: usize,
}

/// The errors of the texts as they are, before a name is taken out
#[derive(Default)]
struct OtherErrors {
    /// The syntax errors of each file
    syntax: HashMap<String, usize>,
    /// The lines with a lexer error
    lexer: HashSet<(String, u32)>,
    /// The lines where a syntax error starts
    syntax_lines: HashMap<String, Vec<u32>>,
    /// Whether there is an error of any kind
    refused: bool,
    /// Where the errors of the analysis are: the line, and the characters
    /// from and to
    refused_at: HashMap<String, Vec<(u32, u32, u32)>>,
}

impl OtherErrors {
    /// Whether the name at `start` is that of a definition around it whose
    /// use inside itself is an error, in a model that has an error
    fn inside_itself(&self, text: &str, start: usize) -> bool {
        let parse = fpp_lsp_parser::parse(text, fpp_lsp_parser::TopEntryPoint::Module);
        let token = parse
            .syntax_node()
            .token_at_offset((start as u32).into())
            .right_biased();
        self.refused
            && token.is_some_and(|token| {
                let name = plain(token.text());
                (crate::handlers::completion::definitions_around(&token).into_iter()).any(|at| {
                    let written = &text[usize::from(at)..];
                    let end = written[1..]
                        .find(|c: char| !c.is_ascii_alphanumeric() && c != '_')
                        .map_or(written.len(), |end| end + 1);
                    plain(&written[..end]) == name
                })
            })
    }

    fn of(state: &GlobalState) -> OtherErrors {
        let mut errors = OtherErrors {
            refused: !state.diagnostics.all().is_empty(),
            ..Default::default()
        };
        for (uri, diagnostics) in state.diagnostics.all() {
            for diagnostic in diagnostics {
                let message = &diagnostic.message;
                if message.starts_with("invalid token") {
                    errors
                        .lexer
                        .insert((uri.clone(), diagnostic.range.start.line));
                } else if message.ends_with("expected") || message == "unexpected token" {
                    *errors.syntax.entry(uri.clone()).or_default() += 1;
                    (errors.syntax_lines.entry(uri.clone()).or_default())
                        .push(diagnostic.range.start.line);
                } else {
                    let (from, to) = (diagnostic.range.start, diagnostic.range.end);
                    let to = match to.line == from.line {
                        true => to.character,
                        false => u32::MAX,
                    };
                    (errors.refused_at.entry(uri.clone()).or_default()).push((
                        from.line,
                        from.character,
                        to,
                    ));
                }
            }
        }
        errors
    }

    /// Whether the text of `uri` has as many syntax errors as names are
    /// tried at
    fn many(&self, uri: &str) -> bool {
        self.syntax
            .get(uri)
            .is_some_and(|errors| *errors >= fpp_parser::MISSING_NAMES_TRIED)
    }

    /// Whether `text` has a syntax error before the byte `at` in the
    /// definition of the file that the byte is in: from the last line that
    /// starts outside every enclosure to the line of the byte
    fn in_definition(&self, uri: &str, text: &str, at: usize) -> bool {
        let Some(errors) = self.syntax_lines.get(uri) else {
            return false;
        };
        let (mut depth, mut line, mut first) = (0usize, 0u32, 0u32);
        for byte in text[..at].bytes() {
            match byte {
                b'{' | b'(' | b'[' => depth += 1,
                b'}' | b')' | b']' => depth = depth.saturating_sub(1),
                b'\n' => {
                    line += 1;
                    if depth == 0 {
                        first = line;
                    }
                }
                _ => {}
            }
        }
        errors.iter().any(|error| (first..=line).contains(error))
    }

    /// Whether the model is refused at the name from `start` to `end` of
    /// `text`: an error of the analysis is at it or at the qualified name
    /// that it ends
    fn there(&self, uri: &str, text: &str, start: usize, end: usize) -> bool {
        let line = text[..start].matches('\n').count() as u32;
        let of_line = text[..start].rfind('\n').map_or(0, |at| at + 1);
        let (start, end) = ((start - of_line) as u32, (end - of_line) as u32);
        (self.refused_at.get(uri).into_iter().flatten())
            .any(|(at, from, to)| *at == line && *from < end && start < *to)
    }

    /// Whether the line of the byte `at` of `text` has a lexer error
    fn in_line(&self, uri: &str, text: &str, at: usize) -> bool {
        let line = text[..at].matches('\n').count() as u32;
        self.lexer.contains(&(uri.to_string(), line))
    }
}

/// A definition: where its name is written and that name. A definition in
/// the body of a template is one symbol of the analysis in each expansion,
/// and one definition here. A symbol that is written nowhere (the
/// enumeration of the states of a state machine) is at the name of the
/// symbol around it, under its own name.
type Key = (String, usize, usize, String);

/// The kind of a symbol
fn kind(symbol: &fpp_analysis::semantics::Symbol) -> &'static str {
    use fpp_analysis::semantics::Symbol::*;
    match symbol {
        AbsType(_) => "AbsType",
        AliasType(_) => "AliasType",
        ArrayType(_) => "ArrayType",
        VectorType(_) => "VectorType",
        Component(_) => "Component",
        ComponentInstance(_) => "ComponentInstance",
        Constant(_) => "Constant",
        EnumType(_) => "EnumType",
        EnumConstant(_) => "EnumConstant",
        Interface(_) => "Interface",
        Module(_) => "Module",
        Port(_) => "Port",
        StateMachine(_) => "StateMachine",
        StructType(_) => "StructType",
        System(_) => "System",
        Template(_) => "Template",
        Topology(_) => "Topology",
        TemplateConstantArg { .. } => "TemplateConstantArg",
        TemplateTypeArg { .. } => "TemplateTypeArg",
        TemplateInterfaceArg { .. } => "TemplateInterfaceArg",
    }
}

fn member_kind(
    member: &fpp_analysis::semantics::state_machine::StateMachineSymbol,
) -> &'static str {
    use fpp_analysis::semantics::state_machine::StateMachineSymbol::*;
    match member {
        Action(_) => "Action",
        Guard(_) => "Guard",
        Choice(_) => "Choice",
        Signal(_) => "Signal",
        State(_) => "State",
    }
}

struct Sweep<'a> {
    state: &'a GlobalState,
    /// The errors of the texts
    other_errors: OtherErrors,
    files: BTreeMap<String, File>,
    /// (file, end of the token) to the definitions named there
    named: HashMap<(String, usize), BTreeSet<Key>>,
    /// A definition to the location of its name
    name_of: HashMap<Key, Location>,
    /// A definition to its uses
    uses_of: HashMap<Key, BTreeSet<(String, usize, usize)>>,
    kind_of: HashMap<Key, &'static str>,
    members: std::collections::HashSet<Key>,
    /// The symbols that are written nowhere
    unwritten: std::collections::HashSet<Key>,
    parameters: std::collections::HashSet<Key>,
    /// (file, end) of the identifiers that a copy in an expansion names
    copied: std::collections::HashSet<(String, usize)>,
    /// (file, end) of the name of each definition
    own: std::collections::HashSet<(String, usize)>,
    /// The definitions whose references were asked back
    asked_back: std::collections::HashSet<Key>,
    /// (file, start, end, candidates) of the uses at which candidates of
    /// completion are to be written and resolved
    to_insert: Vec<(String, usize, usize, Vec<String>)>,
    /// (file, start, end) of every use at which completion is asked
    uses_asked: Vec<(String, usize, usize)>,
    /// The names of the definitions: (file, start, end)
    names_asked: Vec<(String, usize, usize)>,
    /// Completion requests by the case that answered
    arms: std::cell::RefCell<BTreeMap<String, usize>>,
    uses: usize,
    counts: Counts,
    failures: Vec<String>,
}

impl<'a> Sweep<'a> {
    fn new(state: &'a GlobalState, uris: &[Uri]) -> Sweep<'a> {
        let mut files = BTreeMap::new();
        for uri in uris {
            let text = std::fs::read_to_string(crate::uri::disk_path(uri)).unwrap();
            let lexed = LexedStr::new(&text);
            let tokens = (0..lexed.len())
                .filter(|i| {
                    !matches!(
                        lexed.kind(*i),
                        SyntaxKind::WHITESPACE | SyntaxKind::COMMENT | SyntaxKind::EOL
                    ) && !lexed.text(*i).trim().is_empty()
                })
                .map(|i| {
                    (
                        lexed.text_start(i),
                        lexed.text_start(i + 1),
                        lexed.kind(i) == SyntaxKind::IDENT,
                    )
                })
                .collect();
            let lines = client_lines(&text);
            files.insert(
                uri.as_str().to_string(),
                File {
                    text,
                    lines,
                    tokens,
                },
            );
        }
        let mut sweep = Sweep {
            state,
            other_errors: OtherErrors::of(state),
            files,
            named: HashMap::new(),
            name_of: HashMap::new(),
            uses_of: HashMap::new(),
            kind_of: HashMap::new(),
            members: Default::default(),
            unwritten: Default::default(),
            parameters: Default::default(),
            copied: Default::default(),
            own: Default::default(),
            asked_back: Default::default(),
            to_insert: vec![],
            uses_asked: vec![],
            names_asked: vec![],
            arms: Default::default(),
            uses: 0,
            counts: Counts::default(),
            failures: vec![],
        };
        sweep.expect();
        sweep
    }

    /// (file, start, end) of a node
    fn place(&self, node: fpp_core::Node) -> Option<(String, usize, usize)> {
        let context = &self.state.context;
        let span = context.span_get(&context.node_get_span(&node));
        let file = span.file.upgrade()?;
        let start = span.start as usize;
        Some((file.uri.clone(), start, start + span.length as usize))
    }

    /// The identifier token that ends where `node` ends, if its text is `name`
    fn token_ending(&self, node: fpp_core::Node, name: &str) -> Option<(String, usize, usize)> {
        let (uri, _, end) = self.place(node)?;
        let file = self.files.get(&uri)?;
        let at = file.tokens.binary_search_by_key(&end, |t| t.1).ok()?;
        let (start, _, is_identifier) = file.tokens[at];
        (is_identifier && plain(&file.text[start..end]) == name).then_some((uri, start, end))
    }

    /// The location of a name and its text, in a swept file or not (the
    /// name of a definition in an included file)
    fn name_location(&self, name: fpp_core::Node) -> Option<(Location, String, usize)> {
        let context = &self.state.context;
        let span = context.span_get(&context.node_get_span(&name));
        let file = span.file.upgrade()?;
        let (start, end) = (span.start, span.start + span.length);
        let location = Location {
            uri: Uri::from_str(&file.uri).ok()?,
            range: range(
                &crate::lsp::utils::file_lines(&file),
                self.state.capabilities.negotiated_encoding(),
                start.into(),
                end.into(),
            ),
        };
        let text = file.content.get(start as usize..end as usize)?.to_string();
        Some((location, text, end as usize))
    }

    /// The definition whose name is `at`, under the name `name`; `None`
    /// when the file of the name is gone
    fn key(&mut self, at: fpp_core::Node, name: &str, kind: &'static str) -> Option<Key> {
        let (location, _, end) = self.name_location(at)?;
        let start = self.place(at)?.1;
        let key = (
            location.uri.as_str().to_string(),
            start,
            end,
            name.to_string(),
        );
        self.name_of.entry(key.clone()).or_insert(location);
        self.uses_of.entry(key.clone()).or_default();
        self.kind_of.entry(key.clone()).or_insert(kind);
        Some(key)
    }

    /// The definition that a symbol is. A symbol that is written nowhere
    /// (the enumeration of the states of a state machine, its constants) is
    /// defined where the symbol around it is.
    fn symbol_key(&mut self, symbol: &fpp_analysis::semantics::Symbol) -> Option<Key> {
        let analysis = self.state.analysis.clone();
        let mut around = symbol;
        while self
            .name_location(around.name().id())
            .is_none_or(|(_, text, _)| text.is_empty())
            && let Some(parent) = analysis.parent_symbol_map.get(around)
        {
            around = parent;
        }
        let key = self.key(around.name().id(), &symbol.name().data, kind(symbol))?;
        if around != symbol {
            self.unwritten.insert(key.clone());
        }
        Some(key)
    }

    /// The identifier that is the written name `name` names the definition
    fn named_at(&mut self, name: fpp_core::Node, key: &Key, written: bool) {
        if let Some((location, text, end)) = self.name_location(name)
            && !text.is_empty()
            && self.files.contains_key(location.uri.as_str())
        {
            let at = (location.uri.as_str().to_string(), end);
            if !written {
                self.copied.insert(at.clone());
            }
            self.own.insert(at.clone());
            self.named.entry(at).or_default().insert(key.clone());
        }
    }

    fn used(&mut self, written: &Written, node: fpp_core::Node, key: Option<Key>, name: &str) {
        // `None`: the file of the definition is gone
        let token = key.as_ref().and_then(|_| self.token_ending(node, name));
        // A definition that implies a use (a special port instance, of its
        // port type) ends with its own name, which may be spelled like the
        // symbol used (`event port Log`, of `Fw.Log`): no use is written
        let token = token.filter(|(uri, _, end)| !self.own.contains(&(uri.clone(), *end)));
        match (token, key) {
            (Some((uri, start, end)), Some(key)) => {
                self.uses_of
                    .entry(key.clone())
                    .or_default()
                    .insert((uri.clone(), start, end));
                // A use in the body of a template is a use in each
                // expansion, and may be of another symbol in each
                if !written.nodes.contains(&node) {
                    self.copied.insert((uri.clone(), end));
                }
                self.named.entry((uri, end)).or_default().insert(key);
            }
            _ => self.counts.unwritten_uses += 1,
        }
    }

    /// The expected answers, from the maps of the analysis
    fn expect(&mut self) {
        let analysis = self.state.analysis.clone();
        let mut written = Written::default();
        for cache in self.state.cache.values() {
            let _ = WrittenNodes.visit_trans_unit(&mut written, &cache.ast);
        }
        let mut copies = Written::default();
        for expansion in analysis.template_expansion_map.values() {
            let node = Node::SpecTemplateExpand(&expansion.expansion);
            let _ = WrittenNodes.super_visit(&mut copies, node);
        }
        // The name of every definition, a symbol or not (a port instance)
        self.own = (written.names.values().chain(copies.names.values()))
            .filter_map(|name| self.place(*name))
            .map(|(uri, _, end)| (uri, end))
            .collect();
        for (definition, symbol) in &analysis.symbol_map {
            let Some(key) = self.symbol_key(symbol) else {
                continue;
            };
            // A module that is defined in several parts has several names
            if let Some(name) = written.names.get(definition) {
                self.named_at(*name, &key, true);
            } else if let Some(name) = copies.names.get(definition) {
                self.named_at(*name, &key, false);
            }
        }
        for (is_written, nodes) in [(true, &written), (false, &copies)] {
            for parameter in &nodes.parameters {
                let name = nodes.names[parameter];
                let Some((_, text, _)) = self.name_location(name) else {
                    continue;
                };
                if let Some(key) = self.key(name, plain(&text), "TemplateParameter") {
                    self.parameters.insert(key.clone());
                    self.named_at(name, &key, is_written);
                }
            }
            for (member, machine) in &nodes.members {
                // A state machine that was not analyzed has no members
                let analyzed = analysis
                    .symbol_map
                    .get(machine)
                    .is_some_and(|symbol| analysis.state_machine_map.contains_key(symbol));
                if !analyzed {
                    continue;
                }
                let name = nodes.names[member];
                let Some((_, text, _)) = self.name_location(name) else {
                    continue;
                };
                if let Some(key) = self.key(name, plain(&text), "member") {
                    self.members.insert(key.clone());
                    self.named_at(name, &key, is_written);
                }
            }
        }
        for (node, symbol) in &analysis.use_def_map {
            let key = self.symbol_key(symbol);
            self.used(&written, *node, key, &symbol.name().data);
        }
        for machine in analysis.state_machine_map.values() {
            for (node, member) in &machine.sma.use_def_map {
                let name = member.name();
                let key = self.key(name.id(), &name.data, member_kind(member));
                if let Some(key) = &key {
                    self.kind_of.insert(key.clone(), member_kind(member));
                    self.members.insert(key.clone());
                }
                self.used(&written, *node, key, &name.data);
            }
        }
    }

    fn at(&self, uri: &str, byte: usize) -> TextDocumentPositionParams {
        let file = &self.files[uri];
        let encoding = self.state.capabilities.negotiated_encoding();
        TextDocumentPositionParams {
            text_document: TextDocumentIdentifier {
                uri: Uri::from_str(uri).unwrap(),
            },
            position: crate::lsp::utils::position(&file.lines, encoding, (byte as u32).into()),
        }
    }

    fn definitions(&self, uri: &str, byte: usize) -> Vec<Location> {
        let answer = handle_goto_definition(
            self.state,
            GotoDefinitionParams {
                text_document_position_params: self.at(uri, byte),
                work_done_progress_params: Default::default(),
                partial_result_params: Default::default(),
            },
        )
        .unwrap();
        match answer {
            None => vec![],
            Some(GotoDefinitionResponse::Scalar(location)) => vec![location],
            Some(GotoDefinitionResponse::Array(locations)) => {
                // One definition is answered as one location
                assert!(locations.len() > 1, "{locations:?}");
                locations
            }
            Some(other) => panic!("{other:?}"),
        }
    }

    fn definition(&self, uri: &str, byte: usize) -> Option<Location> {
        let mut all = self.definitions(uri, byte);
        assert!(all.len() < 2, "{all:?}");
        all.pop()
    }

    fn references(&self, uri: &str, byte: usize) -> Option<Vec<Location>> {
        handle_references(
            self.state,
            ReferenceParams {
                text_document_position: self.at(uri, byte),
                work_done_progress_params: Default::default(),
                partial_result_params: Default::default(),
                context: ReferenceContext {
                    include_declaration: false,
                },
            },
        )
        .unwrap()
    }

    /// The range of the hover, if there is one
    fn hover_range(&self, uri: &str, byte: usize) -> Option<Range> {
        let hover = handle_hover(
            self.state,
            HoverParams {
                text_document_position_params: self.at(uri, byte),
                work_done_progress_params: Default::default(),
            },
        )
        .unwrap()?;
        Some(hover.range.expect("a hover without a range"))
    }

    /// The names that completion offers, without the `$` of a keyword
    fn completion(&self, uri: &str, byte: usize) -> Vec<String> {
        let (arm, names) = self.answer(uri, byte, false);
        *(self.arms.borrow_mut())
            .entry(format!("{arm:?}"))
            .or_default() += 1;
        names.iter().map(|name| plain(name).to_string()).collect()
    }

    /// What completion would insert, for each candidate
    /// `only_names`: without the modules, which are offered as the
    /// qualifier of a name in them and name nothing alone where the
    /// name of something else is written
    fn inserted(&self, uri: &str, byte: usize, only_names: bool) -> Vec<String> {
        self.answer(uri, byte, only_names).1
    }

    /// ... and the case of completion that answered
    fn answer(&self, uri: &str, byte: usize, only_names: bool) -> (Arm, Vec<String>) {
        let (arm, answer) = completion_at(
            self.state,
            CompletionParams {
                text_document_position: self.at(uri, byte),
                work_done_progress_params: Default::default(),
                partial_result_params: Default::default(),
                context: None,
            },
        )
        .unwrap();
        let names = match answer {
            None => vec![],
            Some(CompletionResponse::Array(items)) => {
                // A name is offered once (twelfth review, U2)
                let mut offered = std::collections::HashSet::new();
                for item in &items {
                    let keyword = item.kind == Some(CompletionItemKind::KEYWORD);
                    assert!(
                        offered.insert((keyword, &item.label)),
                        "{uri} at byte {byte}: `{}` is offered twice",
                        item.label
                    );
                }
                (items.iter())
                    .filter(|item| !only_names || item.kind != Some(CompletionItemKind::MODULE))
                    .map(|item| item.insert_text.as_ref().unwrap_or(&item.label).to_string())
                    .collect()
            }
            Some(other) => panic!("{other:?}"),
        };
        (arm, names)
    }

    /// What the use at a token is a use of, and where it is written: the
    /// kinds that a sweep must have
    fn use_kinds(&self, uri: &str, start: usize, named: &Option<Vec<Key>>) -> Vec<String> {
        let text = &self.files[uri].text;
        let line = text[..start].rfind('\n').map_or(0, |at| at + 1);
        let before = text[line..start].trim_start();
        let after = &text[start..];
        let rest = &after[..after.find('\n').unwrap_or(after.len())];
        let mut kinds = vec![];
        if let Some(keys) = named {
            kinds.push(self.kind_of[&keys[0]].to_string());
        } else if before.starts_with("match ") {
            kinds.push("port of a match".to_string());
        } else if before.contains("->") || rest.contains("->") {
            kinds.push("port of a connection".to_string());
        } else if before.starts_with("port ") {
            kinds.push("port of a topology port".to_string());
        } else {
            kinds.push("channel of a packet".to_string());
        }
        // `$a.b`: at `b`
        let receiver = before.strip_suffix('.').unwrap_or("");
        let receiver = receiver.rsplit([' ', '.']).next().unwrap_or("");
        if receiver.starts_with('$') {
            kinds.push("after an escaped name".to_string());
        }
        if !uri.ends_with(".fpp") {
            kinds.push("in an included file".to_string());
        }
        kinds
    }

    fn hover(&self, uri: &str, byte: usize) -> bool {
        self.hover_range(uri, byte).is_some()
    }

    fn text_at(&self, location: &Location) -> Option<String> {
        let encoding = self.state.capabilities.negotiated_encoding();
        let text = match self.files.get(location.uri.as_str()) {
            Some(file) => file.text.clone(),
            None => std::fs::read_to_string(crate::uri::disk_path(&location.uri)).ok()?,
        };
        let lines = client_lines(&text);
        let start: usize = offset(&lines, encoding, location.range.start).ok()?.into();
        let end: usize = offset(&lines, encoding, location.range.end).ok()?.into();
        text.get(start..end).map(str::to_string)
    }

    fn location(&self, (uri, start, end): &(String, usize, usize)) -> Location {
        Location {
            uri: Uri::from_str(uri).unwrap(),
            range: range(
                &self.files[uri].lines,
                self.state.capabilities.negotiated_encoding(),
                (*start as u32).into(),
                (*end as u32).into(),
            ),
        }
    }

    fn check(&mut self) {
        let encoding = self.state.capabilities.negotiated_encoding();
        let by_place = |l1: &Location, l2: &Location| {
            (l1.uri.as_str(), l1.range.start).cmp(&(l2.uri.as_str(), l2.range.start))
        };
        let uris: Vec<String> = self.files.keys().cloned().collect();
        // What names a definition that is no symbol: every identifier that
        // go to definition resolves to it from elsewhere
        let mut used_at: HashMap<(String, Position), Vec<Location>> = HashMap::new();
        for uri in &uris {
            for (start, end, is_identifier) in self.files[uri].tokens.clone() {
                if !is_identifier || self.named.contains_key(&(uri.clone(), end)) {
                    continue;
                }
                let here = self.location(&(uri.clone(), start, end));
                for definition in self.definitions(uri, start) {
                    if definition != here {
                        used_at
                            .entry((definition.uri.to_string(), definition.range.start))
                            .or_default()
                            .push(here.clone());
                    }
                }
            }
        }
        for uri in uris {
            self.counts.files += 1;
            let tokens = self.files[&uri].tokens.clone();
            for (index, (start, end, is_identifier)) in tokens.iter().copied().enumerate() {
                let text = self.files[&uri].text[start..end].to_string();
                let fail = |sweep: &mut Self, byte: usize, what: String| {
                    let position = crate::lsp::utils::position(
                        &sweep.files[&uri].lines,
                        encoding,
                        (byte as u32).into(),
                    );
                    sweep.failures.push(format!(
                        "{}:{} `{text}`: {what}",
                        position.line + 1,
                        position.character + 1
                    ));
                };
                if !is_identifier {
                    // The position after an identifier belongs to it
                    if index > 0 && tokens[index - 1].2 && tokens[index - 1].1 == start {
                        continue;
                    }
                    self.counts.other_tokens += 1;
                    // The keyword `phase` and the code of an init specifier
                    // describe where fpp-to-cpp puts the code (`phases.rs`):
                    // they may have a hover and a definition (the generated
                    // file), and have no references
                    if (text == "phase" || text.starts_with('"'))
                        && crate::phases::init_spec_at_offset(
                            self.state,
                            &Uri::from_str(&uri).unwrap(),
                            start as u32,
                        )
                        .is_some()
                    {
                        if self.references(&uri, start).is_some() {
                            fail(self, start, "an init specifier with references".into());
                        }
                        continue;
                    }
                    if !self.definitions(&uri, start).is_empty()
                        || self.references(&uri, start).is_some()
                        || self.hover(&uri, start)
                    {
                        fail(
                            self,
                            start,
                            "an answer on a token that is no identifier".into(),
                        );
                    }
                    continue;
                }
                self.counts.identifiers += 1;
                let here = self.location(&(uri.clone(), start, end));
                let at = (uri.clone(), end);
                let named: Option<Vec<Key>> =
                    (self.named.get(&at)).map(|keys| keys.iter().cloned().collect());
                if let Some(keys) = &named {
                    self.counts.symbols += 1;
                    for key in keys {
                        *self.counts.kinds.entry(self.kind_of[key]).or_default() += 1;
                    }
                    let any = |set: &std::collections::HashSet<Key>| {
                        usize::from(keys.iter().any(|key| set.contains(key)))
                    };
                    self.counts.members += any(&self.members);
                    self.counts.unwritten_symbols += any(&self.unwritten);
                    self.counts.parameters += any(&self.parameters);
                    self.counts.in_templates += usize::from(self.copied.contains(&at));
                    self.counts.several += usize::from(keys.len() > 1);
                    let next = tokens.get(index + 1);
                    self.counts.qualifiers +=
                        usize::from(next.is_some_and(|t| &self.files[&uri].text[t.0..t.1] == "."));
                }
                let first_char = text.chars().next().map_or(1, char::len_utf8);
                let last_char = text.chars().next_back().map_or(1, char::len_utf8);
                let bytes = BTreeSet::from([
                    start,
                    start + first_char.min(text.len()) - first_char,
                    end - last_char,
                ]);
                let mut had_definition = false;
                for byte in bytes {
                    let mut definitions = self.definitions(&uri, byte);
                    definitions.sort_by(by_place);
                    let references = self.references(&uri, byte);
                    let hover = self.hover_range(&uri, byte);
                    // Whatever the identifier names, the hover is on it
                    if let Some(range) = hover {
                        self.counts.hovers += 1;
                        if range != here.range {
                            fail(
                                self,
                                byte,
                                format!("the hover is at {range:?}, not at the identifier"),
                            );
                        }
                    }
                    match &named {
                        Some(keys) => {
                            let mut expected: Vec<Location> =
                                keys.iter().map(|key| self.name_of[key].clone()).collect();
                            expected.sort_by(by_place);
                            expected.dedup();
                            if definitions != expected {
                                fail(
                                    self,
                                    byte,
                                    format!(
                                        "definition {}, expected {}",
                                        show_all(&Some(definitions.clone())),
                                        show_all(&Some(expected))
                                    ),
                                );
                            }
                            for key in keys {
                                let written = self.text_at(&self.name_of[key]);
                                // An identifier next to a character of a
                                // lexer error is not the name as written:
                                // the parser reads the supplied name there
                                if key.3 == fpp_parser::MISSING_NAME
                                    && (self.other_errors).in_line(
                                        &uri,
                                        &self.files[&uri].text,
                                        start,
                                    )
                                {
                                    self.counts.beside_a_lexer_error += 1;
                                    continue;
                                }
                                if plain(&key.3) != plain(&text)
                                    || (!self.unwritten.contains(key)
                                        && written.as_deref().map(plain) != Some(plain(&text)))
                                {
                                    fail(
                                        self,
                                        byte,
                                        format!(
                                            "the definition {} does not name it",
                                            show(&self.name_of[key])
                                        ),
                                    );
                                }
                            }
                            let mut expected: Vec<Location> = keys
                                .iter()
                                .flat_map(|key| &self.uses_of[key])
                                .map(|place| self.location(place))
                                .collect();
                            expected.sort_by(by_place);
                            expected.dedup();
                            let mut found = references.clone().unwrap_or_default();
                            found.sort_by(by_place);
                            if references.is_none() || found != expected {
                                fail(
                                    self,
                                    byte,
                                    format!(
                                        "references {}, expected {}",
                                        show_all(&references),
                                        show_all(&Some(expected))
                                    ),
                                );
                            }
                            // (also of a definition that the analysis left
                            // out for an error: `crate::util::is_named`)
                            if hover.is_none() {
                                fail(self, byte, "no hover on a symbol".into());
                            }
                            // Every use that the references list names the
                            // definition again, once for each definition
                            let new: Vec<&Key> = (keys.iter())
                                .filter(|key| !self.asked_back.contains(*key))
                                .collect();
                            if !new.is_empty() {
                                let wanted: Vec<Location> =
                                    new.iter().map(|key| self.name_of[*key].clone()).collect();
                                let mut failed = vec![];
                                for used in &found {
                                    let Some(file) = self.files.get(used.uri.as_str()) else {
                                        continue;
                                    };
                                    let Ok(byte) = offset(&file.lines, encoding, used.range.start)
                                    else {
                                        continue;
                                    };
                                    self.counts.symmetric += 1;
                                    let back = self.definitions(used.uri.as_str(), byte.into());
                                    if !back.iter().any(|location| wanted.contains(location)) {
                                        failed.push(format!(
                                            "the use {} names {}, not this definition",
                                            show(used),
                                            show_all(&Some(back))
                                        ));
                                    }
                                }
                                for what in failed {
                                    fail(self, byte, what);
                                }
                                self.asked_back.extend(keys.iter().cloned());
                            }
                        }
                        None => {
                            // What has a definition has a hover
                            if !definitions.is_empty() && hover.is_none() {
                                fail(self, byte, "a definition and no hover".into());
                            }
                            // The references are the identifiers
                            // that name the same definition from
                            // elsewhere; none where nothing is named
                            let before = index.checked_sub(1).map(|i| tokens[i]);
                            let before = before.map_or("", |t| &self.files[&uri].text[t.0..t.1]);
                            let unanalyzed_member = definitions == [here.clone()]
                                && ["action", "guard", "signal", "state", "choice"]
                                    .contains(&before);
                            let mut expected: Vec<Location> = (definitions.iter())
                                .flat_map(|definition| {
                                    used_at
                                        .get(&(definition.uri.to_string(), definition.range.start))
                                        .cloned()
                                        .unwrap_or_default()
                                })
                                .collect();
                            expected.sort_by(by_place);
                            expected.dedup();
                            let expected = (!definitions.is_empty()).then_some(expected);
                            let mut found = references.clone();
                            if let Some(found) = &mut found {
                                found.sort_by(by_place);
                            }
                            if found.is_none() && unanalyzed_member {
                                // Its uses are not known
                            } else if found != expected {
                                fail(
                                    self,
                                    byte,
                                    format!(
                                        "references {}, expected {}",
                                        show_all(&found),
                                        show_all(&expected)
                                    ),
                                );
                            } else if let Some(found) = &found {
                                self.counts.other_references += 1;
                                self.counts.other_uses += found.len();
                            }
                            for location in &definitions {
                                had_definition = true;
                                if self.text_at(location).as_deref().map(plain)
                                    != Some(plain(&text))
                                {
                                    fail(
                                        self,
                                        byte,
                                        format!(
                                            "the definition {} does not name it",
                                            show(location)
                                        ),
                                    );
                                }
                            }
                            if definitions.is_empty() && hover.is_some() {
                                fail(self, byte, "a hover where nothing is named".into())
                            }
                        }
                    }
                }
                // A use is completed to itself, whatever is written of it
                let defined = self.definitions(&uri, start);
                // (not the name of a definition that is defined elsewhere
                // too: the second `module M`)
                let is_name = crate::util::target_at(
                    self.state,
                    &Uri::from_str(&uri).unwrap(),
                    start as fpp_core::BytePos,
                )
                .is_some_and(|target| matches!(target.at, Node::Name(_)));
                if is_name || defined.contains(&here) {
                    self.names_asked.push((uri.clone(), start, end));
                }
                if !defined.is_empty() && !defined.contains(&here) && !is_name {
                    for kind in self.use_kinds(&uri, start, &named) {
                        *self.counts.completed.entry(kind).or_default() += 1;
                    }
                    let boundaries: Vec<usize> =
                        (text.char_indices()).map(|(at, _)| start + at).collect();
                    self.uses_asked.push((uri.clone(), start, end));
                    // A sample: one use in five, four candidates of it
                    self.uses += 1;
                    if self.uses % 5 == 1 {
                        let all = self.inserted(&uri, start, true);
                        let step = all.len().div_ceil(4).max(1);
                        let some = all.into_iter().step_by(step).collect();
                        self.to_insert.push((uri.clone(), start, end, some));
                    }
                    for byte in boundaries {
                        self.counts.completions += 1;
                        let offered = self.completion(&uri, byte);
                        if self
                            .other_errors
                            .in_line(&uri, &self.files[&uri].text, start)
                        {
                            self.counts.asked_in_a_line_with_a_lexer_error += 1;
                        }
                        if !offered.iter().any(|name| name == plain(&text)) {
                            if (self.other_errors).inside_itself(&self.files[&uri].text, start) {
                                self.counts.inside_itself += 1;
                                break;
                            }
                            if (self.other_errors).there(&uri, &self.files[&uri].text, start, end) {
                                self.counts.refused_there += 1;
                                break;
                            }
                            if self
                                .other_errors
                                .in_line(&uri, &self.files[&uri].text, start)
                            {
                                self.counts.after_a_lexer_error += 1;
                                break;
                            }
                            if self
                                .other_errors
                                .in_definition(&uri, &self.files[&uri].text, start)
                            {
                                self.counts.after_a_syntax_error += 1;
                                break;
                            }
                            let mut offered = offered;
                            offered.truncate(8);
                            fail(
                                self,
                                byte,
                                format!(
                                    "completion after {} bytes does not offer it: {offered:?}",
                                    byte - start
                                ),
                            );
                            break;
                        }
                    }
                }
                if named.is_none() {
                    if had_definition {
                        self.counts.other_definitions += 1;
                    } else {
                        self.counts.unnamed += 1;
                    }
                }
            }
        }
    }
}

/// The models below a directory, with the files that models include or not
pub(crate) fn fpp_files(directory: &Path, into: &mut Vec<PathBuf>, included: bool) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            fpp_files(&path, into, included);
        } else if path
            .extension()
            .is_some_and(|e| e == "fpp" || (included && e == "fppi"))
        {
            into.push(path);
        }
    }
}

/// The analyzed workspace `directory`
pub(crate) fn workspace(directory: &Path) -> GlobalState {
    std::fs::write(directory.join(".fpp-lsp"), "scanWorkspace: true\n").unwrap();
    let folder = WorkspaceFolder {
        uri: Uri::from_str(&crate::uri::from_file_path(directory).unwrap()).unwrap(),
        name: "sweep".to_string(),
    };
    let (sender, _receiver) = crossbeam_channel::unbounded();
    let mut state = GlobalState::new(Some(vec![folder]), sender, Default::default());
    state.on_task(Task::ReloadWorkspace);
    state.on_task(Task::LoadFullWorkspace);
    state.on_task(Task::Analysis);
    state
}

/// Sweeps the `.fpp` files below `directory`; returns the counts and adds
/// the failures to `failures`
fn sweep(directory: &Path, failures: &mut Vec<String>) -> Counts {
    let mut state = workspace(directory);
    for said in crate::analysis::PANICKED.take() {
        failures.push(format!("the analysis panicked: {said}"));
    }
    let mut files = vec![];
    fpp_files(directory, &mut files, true);
    files.sort();
    let mut uris: BTreeSet<String> = files
        .iter()
        .map(|file| crate::uri::from_file_path(file).unwrap())
        .collect();
    // An included file has any name (`a.inc`)
    uris.extend(
        (state.context.files())
            .filter(|file| {
                Uri::from_str(&file.uri).is_ok_and(|uri| crate::uri::disk_path(&uri).is_file())
            })
            .map(|file| file.uri.clone()),
    );
    let uris: Vec<Uri> = (uris.iter())
        .map(|uri| Uri::from_str(uri).unwrap())
        .collect();
    let mut uses_asked = vec![];
    let mut names_asked = vec![];
    let other_errors = OtherErrors::of(&state);
    let (mut counts, mut to_insert) = fpp_core::run_ref(&state.context, || {
        let mut sweep = Sweep::new(&state, &uris);
        sweep.check();
        failures.append(&mut sweep.failures);
        sweep.counts.arms = sweep.arms.take();
        uses_asked = std::mem::take(&mut sweep.uses_asked);
        names_asked = std::mem::take(&mut sweep.names_asked);
        (sweep.counts, sweep.to_insert)
    });
    // A name that is not written yet is offered: the use is taken out of
    // the open document, and the analysis is still that of the text before
    // (as it is until the next one ends). Not before a dot: what is left
    // there is a name of the global scope.
    for (uri, start, end) in &uses_asked {
        let (start, end) = (*start, *end);
        let path = crate::uri::disk_path(&Uri::from_str(uri).unwrap());
        let text = std::fs::read_to_string(&path).unwrap();
        if text[end..].starts_with('.') {
            continue;
        }
        let document = Uri::from_str(uri).unwrap();
        let position = crate::lsp::utils::position(
            &client_lines(&text),
            state.capabilities.negotiated_encoding(),
            (start as u32).into(),
        );
        state.vfs.did_open(lsp_types::DidOpenTextDocumentParams {
            text_document: lsp_types::TextDocumentItem {
                uri: document.clone(),
                language_id: "fpp".to_string(),
                version: 1,
                text: format!("{}{}", &text[..start], &text[end..]),
            },
        });
        let (arm, offered) =
            fpp_core::run_ref(&state.context, || labels_at(&state, &document, position));
        state.vfs.did_close(lsp_types::DidCloseTextDocumentParams {
            text_document: TextDocumentIdentifier { uri: document },
        });
        *counts.erased.entry(format!("{arm:?}")).or_default() += 1;
        if other_errors.in_line(uri, &text, start) {
            counts.asked_in_a_line_with_a_lexer_error += 1;
        }
        if !offered.iter().any(|name| name == plain(&text[start..end])) {
            if other_errors.inside_itself(&text, start) {
                counts.inside_itself += 1;
                continue;
            }
            if other_errors.there(uri, &text, start, end) {
                counts.refused_there += 1;
                continue;
            }
            if other_errors.in_line(uri, &text, start) {
                counts.after_a_lexer_error += 1;
                continue;
            }
            if other_errors.in_definition(uri, &text, start) {
                counts.after_a_syntax_error += 1;
                continue;
            }
            failures.push(format!(
                "{}:{}: `{}` is not offered where it is not written yet ({arm:?})",
                path.file_name().unwrap().to_string_lossy(),
                text[..start].matches('\n').count() + 1,
                &text[start..end]
            ));
        }
    }
    // The same when the analysis is that of the text without the name, as
    // it is once the user stops typing: every use of every file, through
    // the tasks that an edit starts. The definition around the name is
    // read with a name there (`fpp_parser::parse_with_missing_name`).
    // The tasks that are queued here are those of the load of the
    // workspace, which `workspace` has done itself; run now they would
    // report progress to a client that is gone
    state.discard_pending_tasks();
    // And the name of a definition is taken out too (it is retyped): no
    // use is completed there, and every request is asked. In a workspace
    // of one model, a part of the names: each is an analysis.
    if uris.len() <= 50 {
        let step = names_asked.len().div_ceil(NAMES_REMOVED).max(1);
        names_asked = names_asked.into_iter().step_by(step).collect();
    }
    // The requests about the whole of a document (its links, the diagram
    // of every element of it) and at places far from the name are asked
    // for every name of a definition and for a part of the uses: asked for
    // every use, they are a product (uses by elements) that took most of
    // the time of the sweep. Next to the name, every request is asked for
    // every use.
    let whole_every = uses_asked.len().div_ceil(USES_WHOLE).max(1);
    let removed = (uses_asked.into_iter().enumerate())
        .map(|(index, at)| (at, true, index % whole_every == 0))
        .chain(names_asked.into_iter().map(|at| (at, false, true)));
    for ((uri, start, end), is_use, whole) in removed {
        let path = crate::uri::disk_path(&Uri::from_str(&uri).unwrap());
        let text = std::fs::read_to_string(&path).unwrap();
        if text[end..].starts_with('.') {
            continue;
        }
        let document = Uri::from_str(&uri).unwrap();
        let changed = format!("{}{}", &text[..start], &text[end..]);
        let position = crate::lsp::utils::position(
            &client_lines(&changed),
            state.capabilities.negotiated_encoding(),
            (start as u32).into(),
        );
        state.vfs.did_open(lsp_types::DidOpenTextDocumentParams {
            text_document: lsp_types::TextDocumentItem {
                uri: document.clone(),
                language_id: "fpp".to_string(),
                version: 1,
                text: changed.clone(),
            },
        });
        state.on_task(Task::Update(document.clone()));
        state.run_pending_tasks_except_analysis();
        state.on_task(Task::Analysis);
        let (arm, offered) =
            fpp_core::run_ref(&state.context, || labels_at(&state, &document, position));
        // And no request is answered with the name that is read there
        // (`crate::missing`), nor is a diagnostic published with it
        let offsets = offsets_around(&changed, start, whole);
        let answers = fpp_core::run_ref(&state.context, || {
            // Completion where the name was, not at the other places:
            // it is the one request that reads the text again for each
            // place it is asked at, which was three quarters of the time
            // of these answers. There it reads the text that it has just
            // read for the labels (`handlers::Parses`)
            let completed = [start];
            every_request(
                &state,
                &document,
                &changed,
                &offsets,
                whole,
                true,
                Some(&completed),
            )
        });
        counts.answers_without_the_name += answers.len();
        let published = state
            .diagnostics
            .all()
            .into_values()
            .flatten()
            .map(|diagnostic| ("diagnostic", serde_json::to_string(&diagnostic).unwrap()));
        for (request, answer) in answers.into_iter().chain(published) {
            if crate::missing::names_it(&answer) {
                let at = answer.find(fpp_parser::MISSING_NAME).unwrap_or(0);
                let from = (0..=at.saturating_sub(80))
                    .rev()
                    .find(|at| answer.is_char_boundary(*at))
                    .unwrap_or(0);
                let to = (answer.len().min(at + 80)..=answer.len())
                    .find(|at| answer.is_char_boundary(*at))
                    .unwrap_or(answer.len());
                failures.push(format!(
                    "{}:{}: without `{}`, {request} names what is not written: {}",
                    path.file_name().unwrap().to_string_lossy(),
                    text[..start].matches('\n').count() + 1,
                    &text[start..end],
                    &answer[from..to]
                ));
            }
        }
        state.vfs.did_close(lsp_types::DidCloseTextDocumentParams {
            text_document: TextDocumentIdentifier {
                uri: document.clone(),
            },
        });
        state.on_task(Task::Update(document));
        state.run_pending_tasks_except_analysis();
        if !is_use {
            counts.names_removed += 1;
            continue;
        }
        *counts.reanalyzed.entry(format!("{arm:?}")).or_default() += 1;
        if other_errors.in_line(&uri, &text, start) {
            counts.asked_in_a_line_with_a_lexer_error += 1;
        }
        if !offered.iter().any(|name| name == plain(&text[start..end])) {
            if other_errors.inside_itself(&text, start) {
                counts.inside_itself += 1;
                continue;
            }
            if other_errors.there(&uri, &text, start, end) {
                counts.refused_there += 1;
                continue;
            }
            if other_errors.in_line(&uri, &text, start) {
                counts.after_a_lexer_error += 1;
                continue;
            }
            if other_errors.many(&uri) {
                counts.after_other_errors += 1;
                continue;
            }
            if other_errors.in_definition(&uri, &text, start) {
                counts.after_a_syntax_error += 1;
                continue;
            }
            counts.reanalyzed_without_the_name += 1;
            let line = text[..start].rfind('\n').map_or(0, |at| at + 1);
            let line_end = text[start..].find('\n').map_or(text.len(), |at| start + at);
            failures.push(format!(
                "{}:{}: `{}` is not offered where it is not written, after the analysis of \
                 the text without it ({arm:?}): {}<>{}",
                path.file_name().unwrap().to_string_lossy(),
                text[..start].matches('\n').count() + 1,
                &text[start..end],
                &text[line..start],
                &text[end..line_end],
            ));
        }
    }
    // Every candidate that completion offers names something where it is
    // offered: written in place of the use, it has a definition. In a
    // large workspace a few uses are asked (each is an analysis of all).
    if uris.len() > 50 {
        let step = to_insert.len().div_ceil(12).max(1);
        to_insert = to_insert.into_iter().step_by(step).collect();
    }
    drop(state);
    for (uri, start, end, candidates) in to_insert {
        let path = crate::uri::disk_path(&Uri::from_str(&uri).unwrap());
        let text = std::fs::read_to_string(&path).unwrap();
        for candidate in candidates {
            let changed = format!("{}{candidate}{}", &text[..start], &text[end..]);
            std::fs::write(&path, &changed).unwrap();
            let state = workspace(directory);
            let position = crate::lsp::utils::position(
                &client_lines(&changed),
                state.capabilities.negotiated_encoding(),
                ((start + candidate.len()) as u32).into(),
            );
            let defined = fpp_core::run_ref(&state.context, || {
                handle_goto_definition(
                    &state,
                    GotoDefinitionParams {
                        text_document_position_params: TextDocumentPositionParams {
                            text_document: TextDocumentIdentifier {
                                uri: Uri::from_str(&uri).unwrap(),
                            },
                            position,
                        },
                        work_done_progress_params: Default::default(),
                        partial_result_params: Default::default(),
                    },
                )
                .unwrap()
                .is_some()
            });
            counts.inserted += 1;
            // A name of the language (`U32`, a keyword) has no definition
            let of_language = LexedStr::new(&candidate).kind(0) != SyntaxKind::IDENT;
            if !defined && !of_language {
                failures.push(format!(
                    "{}:{}: the candidate `{candidate}` in place of `{}` has no definition",
                    path.file_name().unwrap().to_string_lossy(),
                    text[..start].matches('\n').count() + 1,
                    &text[start..end]
                ));
            }
        }
        std::fs::write(&path, &text).unwrap();
    }
    for said in crate::analysis::PANICKED.take() {
        failures.push(format!("the analysis of an edit panicked: {said}"));
    }
    counts
}

/// The case of completion that answers at a position, and the labels of
/// its candidates
fn labels_at(state: &GlobalState, uri: &Uri, position: Position) -> (Arm, Vec<String>) {
    let (arm, answer) = completion_at(
        state,
        CompletionParams {
            text_document_position: TextDocumentPositionParams {
                text_document: TextDocumentIdentifier { uri: uri.clone() },
                position,
            },
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
            context: None,
        },
    )
    .unwrap();
    // As the client is answered (`crate::dispatcher::answer`)
    let sent = crate::dispatcher::answer::<lsp_types::request::Completion>(&answer).unwrap();
    let labels = (sent.as_array().into_iter().flatten())
        .filter_map(|item| item["label"].as_str().map(str::to_string))
        .collect();
    (arm, labels)
}

/// The most names of definitions that are taken out of a workspace of one
/// model
const NAMES_REMOVED: usize = 12;

/// The most uses of a workspace after whose removal the requests about a
/// whole document are asked too
const USES_WHOLE: usize = 24;

/// The places of a text where every request is asked after the name at
/// `removed` is taken out: the identifiers next to it (one on each side,
/// with `far` six), and with `far` some of the rest
fn offsets_around(text: &str, removed: usize, far: bool) -> Vec<usize> {
    let lexed = LexedStr::new(text);
    let identifiers: Vec<usize> = (0..lexed.len())
        .filter(|token| lexed.kind(*token) == SyntaxKind::IDENT)
        .map(|token| lexed.text_start(token))
        .collect();
    let next = identifiers.partition_point(|at| *at < removed);
    let around = if far { 6 } else { 1 };
    let near = next.saturating_sub(around)..(next + around).min(identifiers.len());
    let step = identifiers.len().div_ceil(12).max(1);
    let mut offsets: BTreeSet<usize> = identifiers[near].iter().copied().collect();
    if far {
        offsets.extend(identifiers.iter().step_by(step));
    }
    offsets.insert(removed);
    offsets.into_iter().collect()
}

/// What the client is answered by every request that names something of
/// the model, at `offsets` of the document `uri` and with `whole` for the
/// whole of it:
/// (request, answer as it is sent). Through `crate::dispatcher::answer`,
/// the only way from the result of a handler to a response.
pub(crate) fn every_answer(
    state: &GlobalState,
    uri: &Uri,
    text: &str,
    offsets: &[usize],
    whole: bool,
) -> Vec<(&'static str, String)> {
    every_request(state, uri, text, offsets, whole, true, None)
}

/// The results of the handlers of the same requests, before they are made
/// answers: what `crate::missing` is given
fn every_result(
    state: &GlobalState,
    uri: &Uri,
    text: &str,
    offsets: &[usize],
) -> Vec<(&'static str, String)> {
    every_request(state, uri, text, offsets, true, false, None)
}

fn every_request(
    state: &GlobalState,
    uri: &Uri,
    text: &str,
    offsets: &[usize],
    whole: bool,
    as_sent: bool,
    completed: Option<&[usize]>,
) -> Vec<(&'static str, String)> {
    use crate::dispatcher::answer;
    use crate::handlers;
    use lsp_types::request as lsp;
    // As it is sent, or as the handler made it: one of the two is written
    fn sent<T: serde::Serialize>(
        as_sent: bool,
        request: &'static str,
        result: anyhow::Result<T>,
        answer: impl Fn(&T) -> Result<serde_json::Value, &'static str>,
    ) -> (&'static str, String) {
        let text = match result {
            Ok(result) if as_sent => match answer(&result) {
                Ok(value) => value.to_string(),
                Err(refused) => refused.to_string(),
            },
            Ok(result) => serde_json::to_string(&result).unwrap(),
            Err(error) if as_sent => crate::dispatcher::refusal(&error).1,
            Err(error) => error.to_string(),
        };
        (request, text)
    }
    let lines = client_lines(text);
    let document = TextDocumentIdentifier { uri: uri.clone() };
    let mut answers = vec![];
    for at in offsets {
        let position = crate::lsp::utils::position(
            &lines,
            state.capabilities.negotiated_encoding(),
            (*at as u32).into(),
        );
        let place = TextDocumentPositionParams {
            text_document: document.clone(),
            position,
        };
        answers.push(sent(
            as_sent,
            "definition",
            handle_goto_definition(
                state,
                GotoDefinitionParams {
                    text_document_position_params: place.clone(),
                    work_done_progress_params: Default::default(),
                    partial_result_params: Default::default(),
                },
            ),
            answer::<lsp::GotoDefinition>,
        ));
        answers.push(sent(
            as_sent,
            "hover",
            handle_hover(
                state,
                HoverParams {
                    text_document_position_params: place.clone(),
                    work_done_progress_params: Default::default(),
                },
            ),
            answer::<lsp::HoverRequest>,
        ));
        answers.push(sent(
            as_sent,
            "references",
            handle_references(
                state,
                ReferenceParams {
                    text_document_position: place.clone(),
                    work_done_progress_params: Default::default(),
                    partial_result_params: Default::default(),
                    context: ReferenceContext {
                        include_declaration: true,
                    },
                },
            ),
            answer::<lsp::References>,
        ));
        // Completion reads the text again for each place: one read each
        if completed.is_none_or(|asked| asked.contains(at)) {
            answers.push(sent(
                as_sent,
                "completion",
                handle_completion(
                    state,
                    CompletionParams {
                        text_document_position: place,
                        work_done_progress_params: Default::default(),
                        partial_result_params: Default::default(),
                        context: None,
                    },
                ),
                answer::<lsp::Completion>,
            ));
        }
        answers.push(sent(
            as_sent,
            "code action",
            handlers::handle_code_action(
                state,
                CodeActionParams {
                    text_document: document.clone(),
                    range: Range::new(position, position),
                    context: Default::default(),
                    work_done_progress_params: Default::default(),
                    partial_result_params: Default::default(),
                },
            ),
            answer::<lsp::CodeActionRequest>,
        ));
    }
    if !whole {
        return answers;
    }
    answers.push(sent(
        as_sent,
        "document links",
        handlers::handle_document_link_request(
            state,
            DocumentLinkParams {
                text_document: document.clone(),
                work_done_progress_params: Default::default(),
                partial_result_params: Default::default(),
            },
        ),
        answer::<lsp::DocumentLinkRequest>,
    ));
    let elements =
        handlers::handle_diagram_elements(state, crate::lsp_ext::UriRequest { uri: uri.clone() });
    // The diagram of every element, of those too that the client is not
    // told (it may have been told them before the name was taken out)
    for element in elements.iter().flatten() {
        answers.push(sent(
            as_sent,
            "diagram",
            handlers::handle_diagram(
                state,
                crate::lsp_ext::DiagramParams {
                    kind: element.kind,
                    name: element.name.clone(),
                    hide_unused_ports: false,
                    transition_action_mode: Default::default(),
                    topology_view: Default::default(),
                    bundle_edges: false,
                },
            ),
            answer::<crate::lsp_ext::Diagram>,
        ));
    }
    answers.push(sent(
        as_sent,
        "diagram elements",
        elements,
        answer::<crate::lsp_ext::DiagramElements>,
    ));
    answers
}

/// An empty directory for the test `name` of this process. Two runs of one
/// test in one checkout (two `cargo test`, a test under a tool that runs it
/// again) each have their own: the name ends with the number of the process.
pub(crate) fn scratch(name: &str) -> PathBuf {
    let directory = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../target/navigation-sweep")
        .join(format!("{name}.{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&directory);
    std::fs::create_dir_all(&directory).unwrap();
    directory.canonicalize().unwrap()
}

/// What another process of the same test has written stays (review of area
/// 6, finding H1: the directory was one per test, emptied at each start)
#[test]
fn the_scratch_directory_is_of_this_process() {
    let name = "the_scratch_directory_is_of_this_process";
    let mine = scratch(name);
    let own = format!("{name}.{}", std::process::id());
    assert_eq!(mine.file_name().unwrap().to_str(), Some(own.as_str()));
    // The directory of a process with another number, as that process made it
    let other = mine.with_file_name(format!("{name}.0"));
    std::fs::create_dir_all(&other).unwrap();
    std::fs::write(other.join("model.fpp"), "").unwrap();
    std::fs::write(mine.join("model.fpp"), "").unwrap();
    let again = scratch(name);
    assert_eq!(again, mine);
    assert!(!mine.join("model.fpp").exists(), "{mine:?} is not emptied");
    assert!(other.join("model.fpp").exists(), "{other:?} was emptied");
    let _ = std::fs::remove_dir_all(&other);
    let _ = std::fs::remove_dir_all(&mine);
}

pub(crate) fn copy(from: &Path, to: &Path, skip: &dyn Fn(&Path) -> bool) {
    std::fs::create_dir_all(to).unwrap();
    for entry in std::fs::read_dir(from).unwrap().flatten() {
        let path = entry.path();
        if skip(&path) {
            continue;
        }
        let target = to.join(entry.file_name());
        if path.is_dir() {
            copy(&path, &target, skip);
        } else {
            // A test of the compiler tools may hold a file that cannot be
            // read (a link to itself): the model then does not include it
            let _ = std::fs::copy(&path, &target);
        }
    }
}

fn add(total: &mut Counts, counts: Counts) {
    total.files += counts.files;
    total.identifiers += counts.identifiers;
    total.symbols += counts.symbols;
    total.members += counts.members;
    total.unwritten_symbols += counts.unwritten_symbols;
    total.qualifiers += counts.qualifiers;
    total.other_definitions += counts.other_definitions;
    total.unnamed += counts.unnamed;
    total.other_tokens += counts.other_tokens;
    total.unwritten_uses += counts.unwritten_uses;
    total.in_templates += counts.in_templates;
    total.several += counts.several;
    total.parameters += counts.parameters;
    total.hovers += counts.hovers;
    total.symmetric += counts.symmetric;
    total.completions += counts.completions;
    total.inserted += counts.inserted;
    total.other_references += counts.other_references;
    total.other_uses += counts.other_uses;
    for (arm, count) in counts.arms {
        *total.arms.entry(arm).or_default() += count;
    }
    for (arm, count) in counts.erased {
        *total.erased.entry(arm).or_default() += count;
    }
    for (arm, count) in counts.reanalyzed {
        *total.reanalyzed.entry(arm).or_default() += count;
    }
    total.reanalyzed_without_the_name += counts.reanalyzed_without_the_name;
    total.after_other_errors += counts.after_other_errors;
    total.answers_without_the_name += counts.answers_without_the_name;
    total.names_removed += counts.names_removed;
    total.after_a_lexer_error += counts.after_a_lexer_error;
    total.asked_in_a_line_with_a_lexer_error += counts.asked_in_a_line_with_a_lexer_error;
    total.beside_a_lexer_error += counts.beside_a_lexer_error;
    total.after_a_syntax_error += counts.after_a_syntax_error;
    total.inside_itself += counts.inside_itself;
    total.refused_there += counts.refused_there;
    for (kind, count) in counts.completed {
        *total.completed.entry(kind).or_default() += count;
    }
    for (kind, count) in counts.kinds {
        *total.kinds.entry(kind).or_default() += count;
    }
}

/// A location in few words
fn show(location: &Location) -> String {
    let name = location
        .uri
        .path()
        .as_str()
        .rsplit('/')
        .next()
        .unwrap_or_default();
    let (start, end) = (location.range.start, location.range.end);
    format!(
        "{name}:{}:{}-{}",
        start.line + 1,
        start.character + 1,
        end.character + 1
    )
}

fn show_all(locations: &Option<Vec<Location>>) -> String {
    match locations {
        None => "none".to_string(),
        Some(locations) => format!(
            "[{}]",
            locations.iter().map(show).collect::<Vec<_>>().join(", ")
        ),
    }
}

/// Fails with the first failures; `FPP_NAVIGATION_FAILURES` names a file
/// to write all of them to
fn report(failures: &[String], counts: &Counts, left: (usize, usize)) {
    let (left_after_a_lexer_error, left_after_a_syntax_error) = left;
    println!("{counts:?}");
    if let Ok(file) = std::env::var("FPP_NAVIGATION_FAILURES") {
        std::fs::write(file, failures.join("\n")).unwrap();
    }
    assert!(
        failures.is_empty(),
        "{} failures, the first of them:\n{}",
        failures.len(),
        failures[..failures.len().min(40)].join("\n")
    );
    assert!(
        counts.reanalyzed.is_empty()
            || (counts.answers_without_the_name > 0 && counts.names_removed > 0),
        "no request was asked after the analysis without a name"
    );
    // What is left is what `docs/lsp-navigation.md` lists ("What is left")
    assert_eq!(
        (
            counts.after_other_errors,
            counts.after_a_lexer_error,
            counts.after_a_syntax_error
        ),
        (0, left_after_a_lexer_error, left_after_a_syntax_error),
        "the places that are left"
    );
}

/// Sweeps each model alone, with the files of its directory that are no
/// model (the files it includes)
fn sweep_each(name: &str, models: &[PathBuf]) -> (Counts, Vec<String>) {
    let threads = std::thread::available_parallelism().map_or(4, |n| n.get());
    let chunks: Vec<Vec<(usize, PathBuf)>> = (0..threads)
        .map(|t| {
            models
                .iter()
                .cloned()
                .enumerate()
                .filter(|(i, _)| i % threads == t)
                .collect()
        })
        .collect();
    let mut total = Counts::default();
    let mut failures = vec![];
    let results: Vec<(Counts, Vec<String>)> = std::thread::scope(|scope| {
        let handles: Vec<_> = chunks
            .iter()
            .map(|chunk| {
                // The stack of the server (`fpp_core::stack`): some models
                // nest thousands of levels
                let thread = std::thread::Builder::new().stack_size(1 << 30);
                let spawned = thread.spawn_scoped(scope, move || {
                    let mut total = Counts::default();
                    let mut failures = vec![];
                    for (index, model) in chunk {
                        let started = std::time::Instant::now();
                        let directory = scratch(&format!("{name}/{index}"));
                        let from = model.parent().unwrap();
                        copy(from, &directory, &|path| {
                            path.is_dir()
                                || (path.extension().is_some_and(|e| e == "fpp") && path != model)
                        });
                        let before = failures.len();
                        add(&mut total, sweep(&directory, &mut failures));
                        for failure in &mut failures[before..] {
                            *failure = format!("{}: {failure}", model.display());
                        }
                        let _ = std::fs::remove_dir_all(&directory);
                        if started.elapsed().as_secs() >= 5 {
                            println!("{} s: {}", started.elapsed().as_secs(), model.display());
                        }
                    }
                    (total, failures)
                });
                spawned.unwrap()
            })
            .collect();
        handles.into_iter().map(|h| h.join().unwrap()).collect()
    });
    for (counts, mut failed) in results {
        add(&mut total, counts);
        failures.append(&mut failed);
    }
    failures.sort();
    (total, failures)
}

/// The kinds of symbols and of members of state machines: the sweep of the
/// models of the reference names each of them
const KINDS: &[&str] = &[
    "AbsType",
    "AliasType",
    "ArrayType",
    "Component",
    "ComponentInstance",
    "Constant",
    "EnumType",
    "EnumConstant",
    "Interface",
    "Module",
    "Port",
    "StateMachine",
    "StructType",
    "Template",
    "Topology",
    "TemplateParameter",
    "Action",
    "Guard",
    "Choice",
    "Signal",
    "State",
];

/// Every `.fpp` file of the tools of the reference, each alone
#[test]
fn the_reference_models() {
    let tools = Path::new(env!("CARGO_MANIFEST_DIR")).join("../reference/fpp/compiler/tools");
    let mut models = vec![];
    fpp_files(&tools, &mut models, false);
    models.sort();
    assert!(
        models.len() > 1000,
        "the reference submodule is not checked out"
    );
    let (total, failures) = sweep_each("reference", &models);
    report(&failures, &total, (0, 0));
    // The sweep is not empty: it has every kind of symbol and every
    // construct that a review found wrong
    for kind in KINDS {
        assert!(
            total.kinds.get(kind).is_some_and(|n| *n > 20),
            "{kind}: {total:?}"
        );
    }
    assert!(total.symbols > 8_000, "{total:?}");
    assert!(total.members > 700, "{total:?}");
    assert!(total.unwritten_symbols > 0, "{total:?}");
    assert!(total.qualifiers > 800, "{total:?}");
    assert!(total.in_templates > 400, "{total:?}");
    assert!(total.parameters > 300, "{total:?}");
    assert!(total.other_definitions > 2_500, "{total:?}");
    assert!(total.other_tokens > 25_000, "{total:?}");
    assert!(total.hovers > 15_000, "{total:?}");
    assert!(total.symmetric > 3_000, "{total:?}");
    // The cases of completion that the written names of this corpus reach
    // (the others are reached only where no name is written; see
    // `every_case_of_completion_has_a_model`)
    for arm in [
        Arm::TransitionTarget,
        Arm::TypeName,
        Arm::QualifiedName,
        Arm::MemberOfExpression,
        Arm::Channel,
        Arm::PortInstance,
        Arm::MatchPort,
        Arm::StateMachineMember,
        Arm::NameInExpression,
    ] {
        let reached = total.arms.get(&format!("{arm:?}")).copied().unwrap_or(0);
        assert!(reached >= 10, "{arm:?}: {total:?}");
    }
    let erased: usize = total.erased.values().sum();
    assert!(erased > 3_000, "{total:?}");
    // The cycles and the hidden names of the reference tests, which `fpp-check`
    // refuses: each use is asked where it is written and without it. (4 of
    // them where a definition outside has the same name: the one inside is
    // named, `crate::util::is_named`, and hides it.)
    assert_eq!(total.inside_itself, 23, "{total:?}");
}

/// The models of the twelfth external review (`tests/models/reviewed`),
/// each directory one workspace: ports of `match`, of connections and of
/// topology ports, channels of packets, members after an escaped name, a
/// file included in the body of a template
#[test]
fn the_reviewed_models() {
    let models = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/reviewed");
    let mut total = Counts::default();
    let mut failures = vec![];
    let mut directories: Vec<PathBuf> = (std::fs::read_dir(&models).unwrap().flatten())
        .map(|entry| entry.path())
        .collect();
    directories.sort();
    assert!(directories.len() >= 10, "{directories:?}");
    for model in directories {
        let name = model.file_name().unwrap().to_string_lossy().to_string();
        let directory = scratch(&format!("reviewed/{name}"));
        copy(&model, &directory, &|_| false);
        let before = failures.len();
        add(&mut total, sweep(&directory, &mut failures));
        for failure in &mut failures[before..] {
            *failure = format!("{name}: {failure}");
        }
    }
    report(&failures, &total, (0, 0));
    for kind in [
        "port of a match",
        "port of a connection",
        "port of a topology port",
        "channel of a packet",
        "after an escaped name",
        "in an included file",
        "TemplateParameter",
    ] {
        assert!(
            total.completed.get(kind).is_some_and(|n| *n >= 3),
            "{kind}: {total:?}"
        );
    }
    assert!(total.other_uses > 40 && total.inserted > 40, "{total:?}");
}

/// The largest supplemental model that is swept: every request walks the
/// tree of its file, and the few larger models are generated repetitions
pub(crate) const SUPPLEMENTAL_BYTES: u64 = 20_000;

/// Every `.fpp` file of the supplemental tests, each alone.
///
/// Run time in a release build: 30 minutes measured on 8 cores; bound 45
/// minutes, the timeout of the step of `devtools.yml` that runs it
#[test]
#[ignore = "takes half an hour in a release build: devtools.yml runs it"]
fn the_supplemental_models() {
    let tests = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/supplemental");
    let mut models = vec![];
    fpp_files(&tests, &mut models, false);
    models.retain(|model| {
        // A model that is not UTF-8 is a test of the compiler tools: a
        // client cannot send it
        std::fs::metadata(model).is_ok_and(|data| data.len() <= SUPPLEMENTAL_BYTES)
            && std::fs::read_to_string(model).is_ok()
    });
    models.sort();
    // A part of the corpus, to look at a failure (the run then fails)
    let only = std::env::var("FPP_NAVIGATION_ONLY").ok();
    if let Some(only) = &only {
        models.retain(|model| model.to_string_lossy().contains(only.as_str()));
    }
    let (total, failures) = sweep_each("supplemental", &models);
    // Five places after a syntax error of the text as written. None is
    // left after a lexer error: of the two models with one, `constant é =
    // "é" + c` has it in the name of the definition, which is left out
    // with its uses since the seventeenth review (finding 4), so the place
    // is no use of the analysis and is not asked; and
    // `review18_lexer_error_in_expression` and
    // `review18_lexer_error_before_a_use` have it in an expression, after
    // and before a use (`constant second = first + é`, `é + first`), where
    // the name is asked, 14 times, and offered each time (eighteenth
    // review, finding 9)
    if only.is_none() {
        assert!(
            total.asked_in_a_line_with_a_lexer_error >= 14,
            "nothing is asked in a line with a lexer error: {total:?}"
        );
    }
    let left = match &only {
        None => (0, 0),
        Some(_) => (total.after_a_lexer_error, total.after_a_syntax_error),
    };
    report(&failures, &total, left);
    assert!(only.is_none(), "a part of the corpus: {total:?}");
    assert!(total.files > 10_000, "{total:?}");
    assert!(total.in_templates > 0, "{total:?}");
    // A state machine where a type is expected, in three models
    // (`fpp-check/advb_sm_external_not_a_type`): "not a type symbol"
    assert_eq!(total.refused_there, 9, "{total:?}");
}

/// Models on which a pass that the compiler tools never reach after the
/// error relied on what the failed pass left out, and panicked: the server
/// then kept only what was analyzed before (found by the sweeps)
const GOES_ON: [(&str, &str); 33] = [
    (
        "a topology given to a template, of an expansion in error",
        "port P\ninterface I {\n  sync input port i: P\n  output port o: P\n}\npassive component D {}\ninstance c: D base id 1\nmodule template T(instance x: I) {\n  topology Top implements I {\n    instance x\n    port o = x.o\n    port i = x.i\n  }\n}\nmodule O { expand T(instance c) }\nmodule O2 { expand T(instance O.Top) }\n",
    ),
    (
        "a signal of an undefined type",
        "state machine M {\n  signal s: nosuch\n  initial enter A\n\
         state A { on s enter B }\n  state B\n}\n",
    ),
    (
        "t_signal",
        "type T = T\nstate machine M {\n  signal s: T\n  initial enter A\n  state A { on s enter B }\n  state B\n}\n",
    ),
    (
        "t_action",
        "type T = T\nstate machine M {\n  action a: T\n guard g: T\n signal s: T\n  initial enter A\n  state A { on s if g do { a } enter B }\n  state B\n}\n",
    ),
    (
        "t_choice",
        "type T = T\nstate machine M {\n  action a: T\n guard g: T\n signal s: T\n  initial enter A\n  state A { on s enter J }\n choice J { if g do { a } enter A else enter B }\n state B\n}\n",
    ),
    (
        "t_struct",
        "type T = T\nstruct S { x: T }\nconstant v = { x = 1 }\narray A = [2] S\n",
    ),
    (
        "t_array",
        "type T = T\narray A = [2] T default [1, 2]\ntype U = A\n",
    ),
    ("t_port", "type T = T\nport P(a: T) -> T\n"),
    (
        "t_tlm",
        "type T = T\npassive component C {\ntime get port t\n telemetry port tl\n telemetry c: T\n}\n",
    ),
    (
        "t_param",
        "type T = T\npassive component C {\nparam get port g\n param set port s\n command recv port cr\n command reg port rg\n command resp port rs\n param p: T default 1\n}\n",
    ),
    (
        "t_event",
        "type T = T\npassive component C {\ntime get port t\n event port e\n text event port te\n event E(a: T) severity activity low format \"{}\"\n}\n",
    ),
    (
        "t_cmd",
        "type T = T\npassive component C {\ncommand recv port cr\n command reg port rg\n command resp port rs\n sync command K(a: T)\n}\n",
    ),
    (
        "t_record",
        "type T = T\npassive component C {\ntime get port t\n product get port pg\n product send port ps\n product record R: T id 1\n product container Q\n}\n",
    ),
    (
        "t_internal",
        "type T = T\nactive component C {\n internal port i(a: T)\n}\n",
    ),
    ("t_const", "type T = T\nconstant c = 1 : T\n"),
    ("t_enum", "type T = T\nenum E: T { A }\n"),
    (
        "t_fw",
        "type FwOpcodeType = FwOpcodeType\ntype FwSizeType = FwSizeType\nconstant FW_FIXED_LENGTH_STRING_SIZE = FW_FIXED_LENGTH_STRING_SIZE\npassive component C {\ncommand recv port cr\n command reg port rg\n command resp port rs\n sync command K(a: string)\n}\n",
    ),
    (
        "t_sminst",
        "type T = T\nstate machine M {\n  signal s: T\n  initial enter A\n  state A { on s enter A }\n}\nactive component C {\n state machine instance m: M\n}\n",
    ),
    ("c_array", "constant k = k\narray A = [k] U8\n"),
    (
        "c_string",
        "constant k = k\ntype S = string size k\nstruct Z { s: string size k }\n",
    ),
    (
        "c_id",
        "constant k = k\npassive component C {\ntime get port t\n telemetry port tl\n telemetry c: U8 id k\n\n}\ninstance c: C base id k\ntopology Tp { instance c }\n",
    ),
    (
        "c_port",
        "constant k = k\nport P\npassive component C {\noutput port o: [k] P\n sync input port i: [k] P priority k\n}\ninstance c: C base id 1\ntopology Tp { instance c\n connections X { c.o[k] -> c.i[k] } }\n",
    ),
    (
        "c_enum",
        "constant k = k\nenum E { A = k, B = 2 } default A\narray R = [3] E default [E.A, E.B, E.A]\n",
    ),
    (
        "c_default",
        "constant k = k\narray A = [2] U8 default [k, 1]\nstruct S { x: U8 } default { x = k }\n",
    ),
    (
        "c_inst",
        "constant k = k\nactive component C {\n async input port i: P priority k\n}\nport P\ninstance c: C base id k queue size k stack size k priority k cpu k\ntopology Tp { instance c }\n",
    ),
    (
        "c_limits",
        "constant k = k\npassive component C {\ntime get port t\n telemetry port tl\n event port e\n text event port te\n telemetry c: U8 low { red k } high { red k } update on change\n event E severity activity low id k format \"x\" throttle k\n}\n",
    ),
    (
        "c_tlmpkt",
        "constant k = k\npassive component C {\ntime get port t\n telemetry port tl\n telemetry ch: U8\n}\ninstance c: C base id 1\ntopology Tp { instance c\n telemetry packets P { packet A id k group k { c.ch } } }\n",
    ),
    (
        "c_dp",
        "constant k = k\npassive component C {\ntime get port t\n product get port pg\n product send port ps\n product record R: U8 id k\n product container Q id k default priority k\n}\n",
    ),
    (
        "cmp_cycle",
        "module M { constant a = M.a }\nenum E { X = E.X }\nstruct S { s: S }\narray A = [2] A\n",
    ),
    (
        "top_cycle",
        "topology A { import A }\ntopology B { import C }\ntopology C { import B }\n",
    ),
    (
        "if_cycle",
        "interface I { import I }\npassive component C { import I }\n",
    ),
    // A topology of an expansion whose argument is a topology in error
    // (supplemental `fpp-check/r5b_b8_u17`, after an edit)
    (
        "top_of_a_top_in_error",
        "port P\ninterface I { sync input port i: P\n output port o: P }\npassive component C { import I }\ninstance c: C base id 1\ninstance d: C base id 0x100\nmodule template T(instance x: I) { topology Top implements I { instance x\n port o = Z.o\n port i = x.i } }\nmodule O { expand T(instance c) }\nmodule O2 { expand T(instance O.Top) }\nmodule O3 { expand T(instance O2.Top) }\ntopology Z { instance O3.Top\n instance d\n connections K { O3.Top.o -> d.i\n d.o -> O3.Top.i } }\n",
    ),
    (
        "sm_cycle",
        "state machine M {\n initial enter A\n choice A { if g enter A else enter A }\n guard g\n}\n",
    ),
];

#[test]
fn the_analysis_goes_on_without_a_panic() {
    for (index, (name, text)) in GOES_ON.iter().enumerate() {
        let directory = scratch(&format!("goes_on/{index}"));
        std::fs::write(directory.join("a.fpp"), text).unwrap();
        drop(workspace(&directory));
        let panicked = crate::analysis::PANICKED.take();
        assert!(panicked.is_empty(), "{name}: {panicked:?}");
        let _ = std::fs::remove_dir_all(&directory);
    }
}

/// A template with a member that the analysis left out is not expanded
/// (the body is copied as a whole): what the member defines is in no
/// expansion, and is not offered there (supplemental `fpp-check/r5b_b7_t22`)
#[test]
fn a_template_with_a_member_left_out_is_not_expanded() {
    let text = "module template T(constant a: U32) { constant k = a\n \
                module template U(constant b: U32) { constant c = b } }\n\
                module M { expand T(constant 1) }\nmodule N { constant n = M.k }\n\
                module template V() { constant v = 1 }\nmodule O { expand V() }\n\
                module Q { constant q = O.v }\n";
    let directory = scratch("template_left_out");
    std::fs::write(directory.join("m.fpp"), text).unwrap();
    let state = workspace(&directory);
    let document = Uri::from_str(&crate::uri::from_file_path(directory.join("m.fpp")).unwrap());
    let document = document.unwrap();
    let offered_at = |written: &str| {
        let cursor = text.find(written).unwrap() + written.len();
        let position = crate::lsp::utils::position(
            &client_lines(text),
            state.capabilities.negotiated_encoding(),
            (cursor as u32).into(),
        );
        fpp_core::run_ref(&state.context, || labels_at(&state, &document, position)).1
    };
    let templates = offered_at("module M { expand ");
    assert!(templates.contains(&"T".to_string()), "{templates:?}");
    assert!(!templates.contains(&"U".to_string()), "{templates:?}");
    // Nothing of the template is in `M`; the other template is expanded
    let in_m = offered_at("constant n = M.");
    assert!(in_m.is_empty(), "{in_m:?}");
    let in_o = offered_at("constant q = O.");
    assert!(in_o.contains(&"v".to_string()), "{in_o:?}");
    let _ = std::fs::remove_dir_all(&directory);
}

/// The analysis of the editor goes on past its errors, into passes that
/// the compiler tools never reach on such a model: none of them panics on
/// what an earlier pass left out. Every `.fpp` file of the supplemental
/// tests, of any size, each alone, as it is and with words of it changed,
/// analyzed and asked nothing (where the sweep of the requests takes hours).
/// The changed copies of each model that are analyzed
const MUTATIONS: usize = 8;

/// The words of a text (names and keywords), as byte ranges
fn words(text: &str) -> Vec<(usize, usize)> {
    let word = |c: char| c.is_ascii_alphanumeric() || c == '_';
    let mut words = vec![];
    let mut start = None;
    for (at, c) in text.char_indices().chain([(text.len(), ' ')]) {
        match (start, word(c)) {
            (None, true) if !c.is_ascii_digit() => start = Some(at),
            (Some(from), false) => {
                words.push((from, at));
                start = None;
            }
            _ => {}
        }
    }
    words
}

/// The analysis alone on every supplemental model, as written and with
/// words changed: it ends, with or without errors.
///
/// Run time in a release build: 2 minutes measured on 8 cores; bound 45
/// minutes, the timeout of the step of `devtools.yml` that runs it
#[test]
#[ignore = "takes minutes in a release build: devtools.yml runs it"]
fn no_supplemental_model_makes_the_analysis_panic() {
    let tests = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/supplemental");
    let mut models = vec![];
    fpp_files(&tests, &mut models, false);
    models.retain(|model| std::fs::read_to_string(model).is_ok());
    models.sort();
    // A part of the corpus, to look at a failure (the run then fails)
    let only = std::env::var("FPP_NAVIGATION_ONLY").ok();
    if let Some(only) = &only {
        models.retain(|model| model.to_string_lossy().contains(only.as_str()));
    }
    // More of them, to look further (the time grows with them)
    let mutations = std::env::var("FPP_NAVIGATION_MUTATIONS")
        .map_or(MUTATIONS, |count| count.parse().expect("a count"));
    let threads = std::thread::available_parallelism().map_or(4, |n| n.get());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let failures: Vec<String> = std::thread::scope(|scope| {
        let handles: Vec<_> = (0..threads)
            .map(|_| {
                let thread = std::thread::Builder::new().stack_size(1 << 30);
                let spawned = thread.spawn_scoped(scope, || {
                    let mut failures = vec![];
                    loop {
                        let index = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                        let Some(model) = models.get(index) else {
                            return failures;
                        };
                        let directory = scratch(&format!("panics/{index}"));
                        let from = model.parent().unwrap();
                        copy(from, &directory, &|path| {
                            path.is_dir()
                                || (path.extension().is_some_and(|e| e == "fpp") && path != model)
                        });
                        drop(workspace(&directory));
                        for said in crate::analysis::PANICKED.take() {
                            failures.push(format!("{}: {said}", model.display()));
                        }
                        // And with a word of it taken out, or written where
                        // another is: names that are missing, undefined,
                        // of another kind, or their own definition
                        let text = std::fs::read_to_string(model).unwrap();
                        let words = words(&text);
                        let file = directory.join(model.file_name().unwrap());
                        let mut seed = index as u64;
                        for _ in 0..mutations.min(words.len()) {
                            let mut next = || {
                                seed = seed
                                    .wrapping_mul(6364136223846793005)
                                    .wrapping_add(1442695040888963407);
                                (seed >> 33) as usize
                            };
                            let (start, end) = words[next() % words.len()];
                            let (from, to) = words[next() % words.len()];
                            let written = if next() % 3 == 0 { "" } else { &text[from..to] };
                            let changed = format!("{}{written}{}", &text[..start], &text[end..]);
                            std::fs::write(&file, &changed).unwrap();
                            drop(workspace(&directory));
                            for said in crate::analysis::PANICKED.take() {
                                failures.push(format!(
                                    "{}: {said}, with `{written}` at byte {start} for `{}`",
                                    model.display(),
                                    &text[start..end]
                                ));
                            }
                        }
                        let _ = std::fs::remove_dir_all(&directory);
                    }
                });
                spawned.unwrap()
            })
            .collect();
        handles
            .into_iter()
            .flat_map(|h| h.join().unwrap())
            .collect()
    });
    assert!(
        failures.is_empty(),
        "{}:\n{}",
        failures.len(),
        failures.join("\n")
    );
    assert!(only.is_none(), "a part of the corpus: {}", models.len());
    assert!(models.len() > 14_000, "{}", models.len());
}

/// The directories of F Prime that hold the model of the Ref deployment
/// (`scripts/fprime_model.py`)
pub(crate) const FPRIME_MODEL: &[&str] = &[
    "CFDP",
    "Drv",
    "Fpp",
    "Fw",
    "Os",
    "Svc",
    "Utils",
    "cmake",
    "default",
    "TestDeploymentsProject/Ref",
];

/// The model of the Ref deployment of F Prime, as one workspace
#[test]
#[ignore = "needs a checkout of nasa/fprime: FPP_NAVIGATION_FPRIME"]
fn the_ref_deployment_of_f_prime() {
    let fprime = PathBuf::from(
        std::env::var_os("FPP_NAVIGATION_FPRIME").expect("FPP_NAVIGATION_FPRIME is not set"),
    );
    let directory = scratch("fprime");
    for model in FPRIME_MODEL {
        copy(&fprime.join(model), &directory.join(model), &|path| {
            path.file_name().is_some_and(|name| name == "test")
        });
    }
    let mut failures = vec![];
    let counts = sweep(&directory, &mut failures);
    report(&failures, &counts, (0, 0));
    assert!(counts.files > 250, "{counts:?}");
    assert!(counts.symbols > 6_000, "{counts:?}");
    assert!(counts.members > 50, "{counts:?}");
    // In a valid model every identifier names something
    assert_eq!(counts.unnamed, 0, "{counts:?}");
    assert!(counts.qualifiers > 2_000, "{counts:?}");
    assert!(counts.other_definitions > 2_000, "{counts:?}");
}

/// The shapes that the tenth review found wrong, with the answers written out
const REVIEWED: &str = "\
module A {
  module B {
    module C { port R }
    port P
    type T
  }
  port Q
}
passive component K {
  output port p: A.B.P
  output port q: A.Q
  sync input port r: A.B.C.R
  event port Log
}
array X = [2] A.B.T
module M {
  state machine S {
    signal go
    action act
    guard ok
    initial enter A
    state A {
      on go if ok do { act } enter B
    }
    state B {
      on go enter J
    }
    choice J { if ok enter A else enter B }
  }
}
module Fw { port Log }
";

/// (line from 1, word): the word is once on the line
type Place = (usize, &'static str);

/// The byte range of a place of [`REVIEWED`]
fn reviewed(place: Place) -> (usize, usize) {
    let (number, word) = place;
    let line = REVIEWED.lines().nth(number - 1).unwrap();
    let before: usize = REVIEWED.lines().take(number - 1).map(|l| l.len() + 1).sum();
    let is_word = |c: Option<char>| c.is_some_and(|c| c.is_alphanumeric() || c == '_');
    let found: Vec<usize> = line
        .match_indices(word)
        .map(|(at, _)| at)
        .filter(|at| {
            !is_word(line[..*at].chars().next_back())
                && !is_word(line[at + word.len()..].chars().next())
        })
        .collect();
    assert_eq!(found.len(), 1, "{place:?}");
    (before + found[0], before + found[0] + word.len())
}

/// Each part of a qualified name of two, three and four parts names its own
/// symbol; a member of a state machine names itself at its definition and at
/// its uses, and its references are its uses and not the state machine; a
/// keyword names nothing; the name of a special port instance is the
/// instance and not the port type that it implies (`docs/lsp-navigation.md`)
#[test]
fn the_shapes_of_the_tenth_review() {
    let directory = scratch("tenth-review");
    std::fs::write(directory.join("m.fpp"), REVIEWED).unwrap();
    let state = workspace(&directory);
    let uri = Uri::from_str(&crate::uri::from_file_path(directory.join("m.fpp")).unwrap()).unwrap();
    // (the places asked, the definition, the uses; `None`: no references)
    type Case = (&'static [Place], Place, Option<&'static [Place]>);
    let cases: &[Case] = &[
        (
            &[(1, "A"), (10, "A"), (11, "A"), (12, "A"), (15, "A")],
            (1, "A"),
            Some(&[(10, "A"), (11, "A"), (12, "A"), (15, "A")]),
        ),
        (
            &[(2, "B"), (10, "B"), (12, "B"), (15, "B")],
            (2, "B"),
            Some(&[(10, "B"), (12, "B"), (15, "B")]),
        ),
        (&[(3, "C"), (12, "C")], (3, "C"), Some(&[(12, "C")])),
        (&[(3, "R"), (12, "R")], (3, "R"), Some(&[(12, "R")])),
        (&[(4, "P"), (10, "P")], (4, "P"), Some(&[(10, "P")])),
        (&[(7, "Q"), (11, "Q")], (7, "Q"), Some(&[(11, "Q")])),
        (&[(5, "T"), (15, "T")], (5, "T"), Some(&[(15, "T")])),
        (&[(17, "S")], (17, "S"), Some(&[])),
        (
            &[(18, "go"), (23, "go"), (26, "go")],
            (18, "go"),
            Some(&[(23, "go"), (26, "go")]),
        ),
        (
            &[(19, "act"), (23, "act")],
            (19, "act"),
            Some(&[(23, "act")]),
        ),
        (
            &[(20, "ok"), (23, "ok"), (28, "ok")],
            (20, "ok"),
            Some(&[(23, "ok"), (28, "ok")]),
        ),
        (
            &[(22, "A"), (21, "A"), (28, "A")],
            (22, "A"),
            Some(&[(21, "A"), (28, "A")]),
        ),
        (
            &[(25, "B"), (23, "B"), (28, "B")],
            (25, "B"),
            Some(&[(23, "B"), (28, "B")]),
        ),
        (&[(28, "J"), (26, "J")], (28, "J"), Some(&[(26, "J")])),
        // The names of port instances: the instance. Its uses are the
        // ports of connections, topology ports and matches, and this model
        // has none
        (&[(10, "p")], (10, "p"), Some(&[])),
        (&[(13, "Log")], (13, "Log"), Some(&[])),
        (&[(31, "Log")], (31, "Log"), Some(&[])),
    ];
    let nothing: &[Place] = &[
        (1, "module"),
        (10, "output"),
        (10, "port"),
        (13, "event"),
        (15, "array"),
        (17, "state"),
        (17, "machine"),
        (18, "signal"),
        (21, "initial"),
        (21, "enter"),
        (23, "on"),
        (23, "if"),
        (23, "do"),
        (23, "enter"),
        (28, "choice"),
        (28, "else"),
    ];
    fpp_core::run_ref(&state.context, || {
        let sweep = Sweep::new(&state, std::slice::from_ref(&uri));
        let file = &sweep.files[uri.as_str()];
        let encoding = state.capabilities.negotiated_encoding();
        let location = |place: Place| {
            let (start, end) = reviewed(place);
            Location {
                uri: uri.clone(),
                range: range(
                    &file.lines,
                    encoding,
                    (start as u32).into(),
                    (end as u32).into(),
                ),
            }
        };
        for (asked, definition, uses) in cases {
            let uses: Option<Vec<Location>> =
                uses.map(|uses| uses.iter().map(|u| location(*u)).collect());
            for place in *asked {
                let (start, end) = reviewed(*place);
                for byte in [start, end - 1] {
                    assert_eq!(
                        sweep.definition(uri.as_str(), byte),
                        Some(location(*definition)),
                        "definition at {place:?}"
                    );
                    assert_eq!(
                        sweep.references(uri.as_str(), byte),
                        uses,
                        "references at {place:?}"
                    );
                    assert!(sweep.hover(uri.as_str(), byte), "hover at {place:?}");
                }
            }
        }
        for place in nothing {
            let (start, end) = reviewed(*place);
            for byte in [start, end - 1] {
                assert_eq!(
                    sweep.definition(uri.as_str(), byte),
                    None,
                    "definition at {place:?}"
                );
                assert_eq!(
                    sweep.references(uri.as_str(), byte),
                    None,
                    "references at {place:?}"
                );
                assert!(!sweep.hover(uri.as_str(), byte), "hover at {place:?}");
            }
        }
    });
}

/// The detail of a candidate shows the value of a constant as the hover
/// does: not the digits of an integer of 2^17 bits (one of 2^30 bits took
/// the time limit of the request)
#[test]
fn a_candidate_shows_no_huge_value() {
    let directory = scratch("huge");
    let mut model = "constant a = 2\nconstant p0 = a * a\n".to_string();
    for n in 1..=16 {
        model += &format!("constant p{n} = p{} * p{}\n", n - 1, n - 1);
    }
    model += "constant q = p16\n";
    std::fs::write(directory.join("m.fpp"), &model).unwrap();
    let state = workspace(&directory);
    let uri = Uri::from_str(&crate::uri::from_file_path(directory.join("m.fpp")).unwrap()).unwrap();
    let answer = handle_completion(
        &state,
        CompletionParams {
            text_document_position: TextDocumentPositionParams {
                text_document: TextDocumentIdentifier { uri },
                position: Position::new(18, 13),
            },
            work_done_progress_params: Default::default(),
            partial_result_params: Default::default(),
            context: None,
        },
    )
    .unwrap();
    let Some(CompletionResponse::Array(items)) = answer else {
        panic!("{answer:?}")
    };
    let detail = |label: &str| {
        let item = items.iter().find(|item| item.label == label).unwrap();
        item.label_details.clone().unwrap().detail.unwrap()
    };
    assert_eq!(detail("p3"), " = 65536");
    assert_eq!(detail("p16"), " = (value too large to show)");
}

/// The definitions that the models of completion use
const MODEL_BASE: &str = "\
module Fw { port Tlm\n port Time }
module M {
  constant k = 1
  type T
  struct S { x: U32 }
  constant s = { x = 1 }
  port P
  interface I { sync input port pin: P }
  passive component C {
    sync input port pin: P
    output port pout: P
    telemetry port tlmOut
    time get port timeGetOut
    telemetry chan: U32
  }
  instance c: C base id 0x100
  instance d: C base id 0x200
  state machine SM {
    action act
    guard grd
    signal sig
    initial enter ST
    state ST { initial enter INNER
 state INNER }
  }
}
";
/// Every case of `handlers/completion.rs` in which candidates are answered
/// has a model here: the text with `|` where the cursor is, the case that
/// answers and a name that it must offer. The sweeps count the cases that
/// the corpora reach (`arms`, `erased`); this holds for all of them
/// whatever the corpora hold.
#[test]
fn every_case_of_completion_has_a_model() {
    const BASE: &str = MODEL_BASE;
    // The six after `ExpectedExpression` are places where nothing is
    // written yet, each of which had a case of its own until the name
    // that stands for the cursor was read by the grammar
    let models: [(Arm, &str, &str); 25] = [
        (
            Arm::TransitionTarget,
            "module M { state machine N { state ST2 { initial enter IN2\n state IN2 } \n initial enter ST2.|IN2 } }",
            "IN2",
        ),
        (
            Arm::TypeName,
            "module M { constant a = 1\n array A = [3] |T }",
            "T",
        ),
        (Arm::QualifiedName, "array A = [3] M.|T", "T"),
        (Arm::MemberOfExpression, "constant a = M.s.|", "x"),
        (
            Arm::Channel,
            "module M { topology Top { instance c\n telemetry packets Pk { packet A id 0 group 0 { c.|chan } } } }",
            "chan",
        ),
        (
            Arm::PortInstance,
            "module M { topology Top { instance c\n instance d\n connections X { c.|pout -> d.pin } } }",
            "pout",
        ),
        (
            Arm::PortInstance,
            "module M { topology Top { instance c\n instance d\n connections X { c.pout -> | } } }",
            "d",
        ),
        (
            Arm::PortInstance,
            "module M { topology Top { instance c\n instance d\n connections X { c.pout -> d.pin\n | } } }",
            "c",
        ),
        (
            Arm::MatchPort,
            "module M { passive component D { sync input port pin: [2] P\n output port pout: [2] P\n match pout with |pin } }",
            "pin",
        ),
        (
            Arm::StateMachineMember,
            "module M { state machine N { action a2\n initial do { | } enter ST2\n state ST2 } }",
            "a2",
        ),
        (
            Arm::NameInExpression,
            "module M { constant a = |k + 1 }",
            "k",
        ),
        (Arm::TypeName, "module M { type A = | }", "T"),
        (
            Arm::NameInExpression,
            "module M { array A = [3] U32 default | }",
            "k",
        ),
        (
            Arm::PortInstance,
            "module M { topology Top { instance c\n port p = | } }",
            "c",
        ),
        (
            Arm::QualifiedName,
            "module M { topology Top implements | { } }",
            "I",
        ),
        (Arm::Keyword, "module M { instance e: C base | }", "id"),
        (
            Arm::ExpectedName,
            "module M { topology Top { instance\n| } }",
            "c",
        ),
        (Arm::ExpectedType, "module M { array A = [3]\n| }", "T"),
        (
            Arm::ExpectedExpression,
            "module M { array A = [3] U32 default\n| }",
            "k",
        ),
        (
            Arm::QualifiedName,
            "module M { topology Top { instance | } }",
            "c",
        ),
        (Arm::TypeName, "module M { array A = [3] | }", "T"),
        (Arm::NameInExpression, "module M { constant a = | }", "k"),
        (Arm::Keyword, "module M { active | }", "component"),
        (
            Arm::StateMachineMember,
            "module M { state machine N { guard g2\n signal sg\n state ST2\n initial enter ST2\n state ST3 { on sg if | } } }",
            "g2",
        ),
        (
            Arm::StateMachineMember,
            "module M { state machine N { signal sg\n state ST2\n initial enter ST2\n state ST3 { on | } } }",
            "sg",
        ),
    ];
    let mut modeled = BTreeSet::new();
    let mut failures = vec![];
    for (n, (arm, model, name)) in models.into_iter().enumerate() {
        let directory = scratch(&format!("case-{n}"));
        let cursor = model.find('|').unwrap();
        let text = format!("{}{}", &model[..cursor], &model[cursor + 1..]);
        std::fs::write(directory.join("base.fpp"), BASE).unwrap();
        std::fs::write(directory.join("m.fpp"), &text).unwrap();
        let state = workspace(&directory);
        let uri = crate::uri::from_file_path(directory.join("m.fpp")).unwrap();
        let position = crate::lsp::utils::position(
            &client_lines(&text),
            state.capabilities.negotiated_encoding(),
            (cursor as u32).into(),
        );
        let document = Uri::from_str(&uri).unwrap();
        let (answered, offered) =
            fpp_core::run_ref(&state.context, || labels_at(&state, &document, position));
        if answered != arm || !offered.iter().any(|label| label == name) {
            failures.push(format!(
                "{arm:?}: answered by {answered:?}, `{name}` in {offered:?}"
            ));
        }
        modeled.insert(answered);
    }
    assert!(failures.is_empty(), "{}", failures.join("\n"));
    assert_eq!(modeled, BTreeSet::from(Arm::ALL));
}

/// A definition is read when one name in it is not written yet
/// (`fpp_parser::parse_with_missing_name`): what it defines and its scope
/// are offered at the place of the name, the one error of the file is the
/// syntax error, and the name read there is offered nowhere. The models
/// are the places of the corpora at which the definition was skipped
/// before: `|` is the cursor, in `m.fpp` or in the file it includes.
#[test]
fn a_definition_with_a_missing_name_is_read() {
    // `!`: the name is that of the definition around the place, so it is read
    // and not offered
    let models = [
        (
            "module M { enum E { X, Y } default |\n constant z = 1 }",
            "",
            "X",
        ),
        ("module M { enum E { X, Y } default | }", "", "X"),
        ("module M { type A = |\n constant z = 1 }", "", "T"),
        // At the end of the text
        ("type A = M.T\nconstant a = |", "", "M"),
        ("module M { constant a = |\n constant z = 1 }", "", "k"),
        ("module M { constant a = k + |\n constant z = 1 }", "", "k"),
        ("module M { array A = [2] |\n constant z = 1 }", "", "T"),
        ("module M { constant a = sizeof(|) }", "", "T"),
        (
            "module M { topology Top { instance c\n instance d\n connections X { c.| -> d.pin } } }",
            "",
            "pout",
        ),
        (
            "module M { topology Top { instance c\n instance d\n connections X {\n c.pout -> d.|\n } } }",
            "",
            "pin",
        ),
        (
            "module M { state machine N { guard g\n state S2\n initial enter S2\n choice ch { if g enter |else enter S2 } } }",
            "",
            "S2",
        ),
        (
            "module M { passive component D {\n telemetry port tlmOut\n time get port timeGetOut\n include \"d.fppi\"\n} }",
            "telemetry ch2: |\n telemetry ch3: U32",
            "T",
        ),
        // A bracket that is not closed yet (finding 8 of the thirteenth
        // external review): at the end of the text, before another
        // definition, with the start of the name
        ("module M { struct S9 { z: |", "", "T"),
        ("module M { struct S9 { z: |\n constant z = 1 }", "", "T"),
        ("module M { struct S9 { z: T|\n constant z = 1 }", "", "T"),
        ("module M { struct S9 { y: U32, z: |", "", "T"),
        ("module M { port Q(b: |", "", "T"),
        ("module M { port Q(b: |\n constant z = 1 }", "", "T"),
        ("module M { port Q(a: U32, b: |\n port R }", "", "T"),
        ("module M { port Q(b: T) -> |\n", "", "T"),
        ("module M { array A9 = [|\n constant z = 1 }", "", "k"),
        ("module M { enum E9 { X = |\n constant z = 1 }", "", "k"),
        (
            "module M { constant a9 = [ 1, |\n constant z = 1 }",
            "",
            "k",
        ),
        (
            "module M { constant a9 = { x = |\n constant z = 1 }",
            "",
            "k",
        ),
        ("module M { constant a9 = (|\n constant z = 1 }", "", "k"),
        ("module M { type Z = U8 in [|\n constant z = 1 }", "", "k"),
        ("module M { type Z = U8 in (|\n constant z = 1 }", "", "z"),
        (
            "module M { passive component D { sync input port pin: [|\n} }",
            "",
            "k",
        ),
        (
            "module M { passive component D { sync command c(a: |\n} }",
            "",
            "T",
        ),
        // The definition without its own name
        ("module M { constant = 1 }\nconstant y = M.|k", "", "k"),
        // Another name is missing before
        (
            "module N { constant q = }\nmodule M { enum E { X, Y } default |\n constant z = 1 }",
            "",
            "X",
        ),
        // The members of a definition after `implements` are read
        (
            "interface I2 { }\ntopology A2 implements I2 { }\ntopology B2 {\n instance |\n }",
            "",
            "A2",
        ),
        // The only definition of the text, without a line end
        ("constant a = |", "", "!a"),
        // The next line starts with a keyword
        ("type A = |\ndictionary type B = U32", "", "B"),
        ("module M { constant a = |\n constant z = 1 }", "", "!a"),
        ("module M { constant a = |\n constant z = 1 }", "", "z"),
        ("constant b = 1\nconstant a = b + |", "", "!a"),
        ("constant b = 1\nconstant a = b + |", "", "b"),
        ("constant a = |\nconstant b = 1", "", "b"),
        ("constant a = |\n", "", "!a"),
        (
            "constant e3 = 1 / 0\nconstant e2 = 1 + \"a\"\nconstant e1 = |\n",
            "",
            "!e1",
        ),
        // A lexer error elsewhere
        (
            "module \u{c9}t\u{e9} { }\nmodule M { enum E { X, Y } default |\n constant z = 1 }",
            "",
            "X",
        ),
    ];
    let mut failures = vec![];
    for (n, (model, included, name)) in models.into_iter().enumerate() {
        let directory = scratch(&format!("missing-{n}"));
        let (file, written) = match included {
            "" => ("m.fpp", model),
            _ => ("d.fppi", included),
        };
        let cursor = written.find('|').unwrap();
        let text = format!("{}{}", &written[..cursor], &written[cursor + 1..]);
        std::fs::write(directory.join("base.fpp"), MODEL_BASE).unwrap();
        std::fs::write(directory.join("m.fpp"), model).unwrap();
        std::fs::write(directory.join(file), &text).unwrap();
        let state = workspace(&directory);
        let uri = crate::uri::from_file_path(directory.join(file)).unwrap();
        let position = crate::lsp::utils::position(
            &client_lines(&text),
            state.capabilities.negotiated_encoding(),
            (cursor as u32).into(),
        );
        let document = Uri::from_str(&uri).unwrap();
        let (arm, offered) =
            fpp_core::run_ref(&state.context, || labels_at(&state, &document, position));
        let (name, own) = match name.strip_prefix('!') {
            Some(name) => (name, true),
            None => (name, false),
        };
        let read = |name: &str| {
            use fpp_analysis::semantics::SymbolInterface;
            (state.analysis.symbol_map.values()).any(|symbol| symbol.name().data == name)
        };
        if own && !read(name) {
            failures.push(format!("{written:?}: `{name}` is not read"));
        }
        if offered.iter().any(|label| label == name) == own {
            failures.push(format!(
                "{written:?}: `{name}` is wrong in {offered:?} ({arm:?})"
            ));
        }
        if offered
            .iter()
            .any(|label| label == fpp_parser::MISSING_NAME)
        {
            failures.push(format!("{written:?}: the missing name is offered"));
        }
        let errors: Vec<String> = (state.diagnostics.all().into_values().flatten())
            .map(|diagnostic| diagnostic.message)
            .collect();
        // As `fpp-check`, the first syntax error of the file and nothing
        // after it (every invalid token, when those are its errors); what
        // the analysis reports before it is shown
        let tokens = model.matches(['\u{c9}', '\u{e9}']).count();
        let first_is_before = tokens > 0 || model.contains("constant q =");
        let expected =
            tokens.max(1) + usize::from(!first_is_before && model.contains("constant e2 ="));
        let is_of_syntax =
            |error: &String| error.contains("expected") || error.contains("invalid token");
        if errors.len() != expected || !errors.iter().any(is_of_syntax) {
            failures.push(format!("{written:?}: the errors are {errors:?}"));
        }
    }
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}

/// The models of `tests/models/missing`, in which names are not written:
/// no request is answered with the name that the parser reads there, and
/// no diagnostic is published with it. The handlers do produce it (hover
/// of a member of a module without a name, the diagram of a component
/// with a port without a name...): it is taken out in one place,
/// `crate::missing`, and this fails without it.
#[test]
fn no_answer_names_what_is_not_written() {
    let models = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/models/missing");
    let mut directories: Vec<PathBuf> = (std::fs::read_dir(&models).unwrap().flatten())
        .map(|entry| entry.path())
        .filter(|path| path.is_dir())
        .collect();
    directories.sort();
    assert!(directories.len() >= 6, "{directories:?}");
    let mut failures = vec![];
    // By request: the answers, and those of them that held the name before
    // it was taken out
    let mut asked: BTreeMap<&str, (usize, usize)> = BTreeMap::new();
    let mut diagnostics = 0;
    let mut elements_after_an_error = BTreeSet::new();
    for model in directories {
        let name = model.file_name().unwrap().to_string_lossy().to_string();
        let directory = scratch(&format!("missing-names-{name}"));
        copy(&model, &directory, &|_| false);
        let state = workspace(&directory);
        let file = directory.join(format!("{name}.fpp"));
        let text = std::fs::read_to_string(&file).unwrap();
        let uri = Uri::from_str(&crate::uri::from_file_path(&file).unwrap()).unwrap();
        let lexed = LexedStr::new(&text);
        let mut offsets: Vec<usize> = (0..lexed.len())
            .filter(|token| lexed.kind(*token) == SyntaxKind::IDENT)
            .map(|token| lexed.text_start(token))
            .collect();
        // And where the names are missing: the end of every line
        offsets.extend(text.match_indices('\n').map(|(at, _)| at));
        let (sent, raw) = fpp_core::run_ref(&state.context, || {
            (
                every_answer(&state, &uri, &text, &offsets, true),
                every_result(&state, &uri, &text, &offsets),
            )
        });
        assert_eq!(sent.len(), raw.len());
        for ((request, answer), (_, result)) in sent.iter().zip(&raw) {
            let count = asked.entry(request).or_default();
            count.0 += 1;
            count.1 += usize::from(crate::missing::names_it(result));
            if crate::missing::names_it(answer) {
                failures.push(format!("{name}: {request} answers {answer}"));
            }
            // The elements of a diagram after a syntax error: those whose
            // names are written are still listed (eighteenth review,
            // finding 9)
            if *request == "diagram elements" {
                let listed: Vec<serde_json::Value> = serde_json::from_str(answer).unwrap();
                elements_after_an_error
                    .extend((listed.iter()).map(|element| format!("{name}: {}", element["name"])));
            }
        }
        for (uri, published) in state.diagnostics.all() {
            for diagnostic in published {
                diagnostics += 1;
                let sent = serde_json::to_string(&diagnostic).unwrap();
                if crate::missing::names_it(&sent) {
                    failures.push(format!("{name}: {uri} has the diagnostic {sent}"));
                }
            }
        }
    }
    println!("{asked:?}, {diagnostics} diagnostics");
    assert!(failures.is_empty(), "{}", failures.join("\n"));
    // (One for each model: after the first syntax error of a file nothing
    // is published for it, as `fpp-check` reports nothing more)
    assert!(diagnostics >= 5, "{diagnostics}");
    // The requests whose handlers name it: without them the test says
    // nothing about the place that takes it out
    // (not the elements of a diagram: a definition that is read without
    // its name is left out of the analysis, seventeenth review, finding
    // 4, so no element has that name; what is required of them is below)
    for request in ["hover", "diagram"] {
        assert!(asked[request].1 > 0, "{request}: {asked:?}");
    }
    // `m6` has its syntax errors in a port without a name and in a
    // connection: its component and its topology are still listed
    for element in ["m6: \"C\"", "m6: \"T\""] {
        assert!(
            elements_after_an_error.contains(element),
            "{element}: {elements_after_an_error:?}"
        );
    }
}
