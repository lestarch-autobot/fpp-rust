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
//!   a port in a connection): no references; a definition, if any, is a
//!   range whose text is the identifier; no hover without a definition;
//! - every other token (keyword, punctuation, literal): nothing at all.
//!
//! The models: every `.fpp` file of the tools of the reference, each alone,
//! and the model of the Ref deployment of F Prime as one workspace
//! (`FPP_NAVIGATION_FPRIME` names the checkout; CI sets it).
#![cfg(test)]

use crate::global_state::{GlobalState, Task};
use crate::handlers::{handle_goto_definition, handle_hover, handle_references};
use crate::lsp::utils::{client_lines, offset, range};
use fpp_analysis::semantics::SymbolInterface;
use fpp_ast::{AstNode, MoveWalkable, Node, Visitor};
use fpp_lsp_parser::{LexedStr, SyntaxKind};
use lsp_types::*;
use std::collections::{BTreeMap, BTreeSet, HashMap};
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
                            if references.is_some() {
                                fail(
                                    self,
                                    byte,
                                    format!(
                                        "references {} without a symbol",
                                        show_all(&references)
                                    ),
                                );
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
fn fpp_files(directory: &Path, into: &mut Vec<PathBuf>, included: bool) {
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
fn workspace(directory: &Path) -> GlobalState {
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
    let state = workspace(directory);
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
    fpp_core::run_ref(&state.context, || {
        let mut sweep = Sweep::new(&state, &uris);
        sweep.check();
        failures.append(&mut sweep.failures);
        sweep.counts
    })
}

fn scratch(name: &str) -> PathBuf {
    let directory = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../target/navigation-sweep")
        .join(name);
    let _ = std::fs::remove_dir_all(&directory);
    std::fs::create_dir_all(&directory).unwrap();
    directory.canonicalize().unwrap()
}

fn copy(from: &Path, to: &Path, skip: &dyn Fn(&Path) -> bool) {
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
fn report(failures: &[String], counts: &Counts) {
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
    report(&failures, &total);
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
}

/// The largest supplemental model that is swept: every request walks the
/// tree of its file, and the few larger models are generated repetitions
const SUPPLEMENTAL_BYTES: u64 = 20_000;

/// Every `.fpp` file of the supplemental tests, each alone
#[test]
#[ignore = "takes minutes in a debug build: the Developer tools workflow runs it"]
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
    let (total, failures) = sweep_each("supplemental", &models);
    report(&failures, &total);
    assert!(total.files > 10_000, "{total:?}");
    assert!(total.in_templates > 0, "{total:?}");
}

/// The directories of F Prime that hold the model of the Ref deployment
/// (`scripts/fprime_model.py`)
const FPRIME_MODEL: &[&str] = &[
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
    report(&failures, &counts);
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
    let directory = scratch("reviewed");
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
        // The names of port instances: the instance, which has no uses in
        // the maps of the analysis
        (&[(10, "p")], (10, "p"), None),
        (&[(13, "Log")], (13, "Log"), None),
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
